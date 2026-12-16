"""Emulated AMD64 PG19 comparison. Run only against the reviewed scratch capture."""
from measure import CHILD, PREV, checksum, guard
from collect import check, INDEX
import json
from pathlib import Path
import sys
import time

if not __debug__:
    sys.exit('Assertions required')

sys.path.insert(0, str(Path('scripts').resolve()))
import u6_rehearsal as u6

BINDINGS = '85ae1a75f562665e1734d2f50b24a20f0c83683ea8f288c9e1af6d61408a044f'
INIT = """
CREATE EXTENSION pgcrypto;
CREATE EXTENSION hstore;
CREATE EXTENSION pg_trgm;
CREATE COLLATION probe_sort (provider = icu, locale = 'en-US');
CREATE TABLE probe(id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, value text UNIQUE NOT NULL);
GRANT SELECT ON probe TO probe_reader;
INSERT INTO probe(value) VALUES ('alpha'), ('서울'), ('café');
"""
OBSERVE = """
SELECT json_build_object(
 'server',current_setting('server_version_num'), 'archive',current_setting('archive_mode'),
 'encoding',current_setting('server_encoding'), 'collation',(SELECT datcollate FROM pg_database WHERE datname=current_database()),
 'ctype',(SELECT datctype FROM pg_database WHERE datname=current_database()), 'icu_version',pg_collation_actual_version('probe_sort'::regcollation),
 'extensions',(SELECT json_object_agg(extname,extversion) FROM pg_extension),
 'trigram',similarity('test','test'), 'hstore',('k=>v'::hstore -> 'k'),
 'read',has_table_privilege('probe_reader','probe','SELECT'),
 'write',has_table_privilege('probe_reader','probe','INSERT'),
 'seq',(SELECT last_value FROM probe_id_seq),
 'ordered',array_agg(id ORDER BY value COLLATE probe_sort),
 'values',array_agg(value ORDER BY id),
 'row_sha256',encode(digest(string_agg(id::text||':'||value,',' ORDER BY id),'sha256'),'hex')
) FROM probe;
"""


def verify_image(info, image, b):
    check(info['Id'] == image and info['Architecture'] == 'amd64' and info['Os'] == 'linux'
          and not info['RepoTags'] and info['RootFS']['Layers'] == b['diff_ids'], 'image identity')


def leg(root, label, backup, expected):
    record = {'preflight': guard(root), 'leg': label, 'cleanup': 'unconfirmed'}
    receipt = root/(label+'.json')
    check(not receipt.exists(), 'previous receipt')

    def save():
        receipt.write_text(json.dumps(record, sort_keys=True, indent=2)+'\n')

    save()
    u6.baseline.endpoint()
    path = root/'bindings.json'
    check(checksum(path) == BINDINGS, 'unreviewed binding')
    side = 'new' if label == 'rebuild' else 'old'
    b = json.loads(path.read_bytes())[side]
    check(b['index'] == INDEX[int(side == 'new')], 'wrong leg')
    check(b['manifest'] == CHILD[int(side == 'new')], 'wrong child')
    image = 'sha256:' + b['manifest']
    archive = root/(side+'.tar')
    check(archive.is_file() and not archive.is_symlink() and checksum(archive) == b['archive'], 'archive')
    inspect = ('image', 'inspect', '--platform', 'linux/amd64', image)
    if label != 'backout':
        missing = u6.docker(*inspect, check=False)
        check(missing.returncode == 1 and missing.stderr.decode().strip() ==
              'Error response from daemon: No such image: '+image, 'preserve existing image')
        loaded = u6.docker('image','load','--platform','linux/amd64','-i',str(archive)).stdout.decode().strip()
        check(loaded == 'Loaded image ID: '+image, 'unexpected load')
    info, = json.loads(u6.docker(*inspect).stdout)
    verify_image(info, image, b)
    record.update(archive=b['archive'], platform='linux/amd64', imported=label != 'backout')
    c = u6.Cluster(image, None)
    c.mount = '/var/lib/postgresql'
    u6.target(c.token, c.host, c.db)
    record.update(image=image, layers=len(b['diff_ids']), owner=c.token, mount=c.mount)
    save()
    resources = [('network', c.network), ('volume', c.volume), ('container', c.server), ('container', c.runner)]
    for kind, name in resources:
        check(u6.baseline.inspect(kind, name) is None, 'collision')
    created = []
    cid = None
    try:
        net = u6.docker('network','create','--internal','--label',c.label,c.network).stdout.decode().strip()
        created.append(resources[0])
        check(u6.docker('volume','create','--label',c.label,c.volume).stdout.decode().strip() == c.volume,
              'volume identity')
        created.append(resources[1])
        c.verify(False)
        check(u6.baseline.inspect('network', c.network)['Id'] == net, 'network')
        cid = u6.docker('create','--platform','linux/amd64','--pull=never','--name',c.server,'--label',c.label,
                        '--network',c.network,'--network-alias',c.host,
                        '--mount',f'type=volume,source={c.volume},target={c.mount}',
                        '-e','POSTGRES_USER='+u6.APP,'-e','POSTGRES_PASSWORD='+u6.PASSWORD,
                        '-e','POSTGRES_DB='+c.db,'-e','POSTGRES_INITDB_ARGS=--locale=C --encoding=UTF8',
                        image).stdout.decode().strip()
        created.append(resources[2])
        record.update(container=cid, network=net)
        save()

        def verify():
            c.verify()
            obj = u6.baseline.inspect('container', c.server)
            check(obj['Id'] == cid and obj['Image'] == image and not obj['HostConfig']['Privileged']
                  and not obj['HostConfig']['PublishAllPorts'] and not obj['HostConfig']['Binds']
                  and obj['Mounts'][0]['Type'] == 'volume' and obj['Mounts'][0]['RW']
                  and u6.baseline.inspect('network', c.network)['Id'] == net, 'unexpected container')

        verify()
        started = time.monotonic()
        u6.docker('start',cid)
        for _ in range(90):
            if not u6.docker('exec',cid,'pg_isready','-h','127.0.0.1','-U',u6.APP,'-d',c.db,check=False).returncode:
                break
            time.sleep(.3)
        else:
            raise RuntimeError('readiness timeout')
        verify()
        check(set(u6.baseline.inspect('network',c.network)['Containers']) == {cid}, 'membership')
        duration = time.monotonic() - started
        record.update(ready=True, ready_seconds=round(duration, 3), published_ports=0, network_members=1)
        save()
        check(duration < 120, 'startup bound')
        for key, cmd in [('machine', ['uname', '-m']), ('debian', ['dpkg','--print-architecture']),
                         ('executable', ['postgres','--version'])]:
            record[key] = u6.docker('exec',cid,*cmd).stdout.decode().strip()
            save()
        check(record['machine'] == 'x86_64' and record['debian'] == 'amd64'
              and record['executable'].split()[:3] == ['postgres','(PostgreSQL)','19.0'], 'executable')
        save()

        def sql(statement):
            return u6.docker('exec','-i',cid,'psql','-XqAt','-v','ON_ERROR_STOP=1',
                             '-U',u6.APP,'-d',c.db,data=statement.encode()).stdout.decode().strip()

        check(sql('SELECT current_database()') == c.db, 'wrong database')
        record['server_build'] = sql('SELECT version()')
        save()
        check('x86_64' in record['server_build'], 'server architecture')
        sql('CREATE ROLE probe_reader NOLOGIN')
        if backup is None:
            sql(INIT)
        else:
            u6.docker('exec','-i',cid,'pg_restore','--exit-on-error','-U',u6.APP,'-d',c.db,data=backup)
        observed = json.loads(sql(OBSERVE))
        record['initial'] = observed
        save()
        reference = json.loads((PREV/'db'/(label+'.json')).read_bytes())
        check(observed == reference['initial'], 'initial state drift')
        if expected is None:
            check(observed['values'] == ['alpha','서울','café'] and observed['seq'] == 3
                  and observed['server'] == '190000' and observed['encoding'] == 'UTF8'
                  and observed['collation'] == observed['ctype'] == 'C' and observed['archive'] == 'off'
                  and observed['icu_version'] and observed['read'] and not observed['write']
                  and observed['trigram'] == 1 and observed['hstore'] == 'v', 'initial oracle')
        else:
            check(observed == expected, 'restore drift')
        check(sql('SET ROLE probe_reader; SELECT count(*) FROM probe') == str(observed['seq']), 'grant')
        if label == 'rebuild':
            check(sql("INSERT INTO probe(value) VALUES ('after-cut') RETURNING id") == '4', 'sequence')
            updated = json.loads(sql(OBSERVE))
            check(updated['values'] == observed['values']+['after-cut'] and updated['seq'] == 4, 'write')
            record['committed'] = updated
            save()
            check(updated == reference['committed'], 'committed state drift')
            observed = updated
        if label != 'backout':
            backup = u6.docker('exec',cid,'pg_dump','-Fc','-Z','zstd:3','-U',u6.APP,'-d',c.db).stdout
            check(backup.startswith(b'PGDMP'), 'empty backup')
            record['backup'] = [len(backup), hashlib.sha256(backup).hexdigest()]
        verify()
        record['checks'] = 'passed'
        save()
        return backup, observed
    finally:
        for kind, name in reversed(created):
            obj = u6.baseline.inspect(kind, name)
            u6.ownership(obj, c.token)
            if kind == 'container':
                check(obj['Id'] == cid, 'foreign container')
                u6.docker('rm','-f',cid)
            elif kind == 'volume':
                check(obj['Name'] == c.volume, 'foreign volume')
                u6.docker('volume','rm',name)
            else:
                check(obj['Id'] == net and not obj['Containers'], 'foreign network')
                u6.docker('network','rm',net)
        for kind, name in resources:
            check(u6.baseline.inspect(kind,name) is None, 'unconfirmed teardown')
        record['cleanup'] = 'absent by owned resource names'
        save()


if __name__ == '__main__':
    import hashlib
    root = Path(sys.argv[1]).resolve()
    backup = expected = None
    for name in ('control', 'rebuild', 'backout'):
        backup, expected = leg(root, name, backup, expected)
        print(name, expected['seq'], expected['row_sha256'], flush=True)
