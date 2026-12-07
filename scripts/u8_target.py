"""Reconcile new writes, rehearse rollback and admit the proven ES store."""
import json
import re
from u8_fixture import require
from u8_stack import OLD, FINAL, DATA, WRITER, wait, sha
from u8_rehearsal import STAMP_A, STAMP_B, line, original_fields, projection
from u8_recovery import events, restore


def helper(s, store, command, *, data=None, write=False, controls=False):
    mounts=[(store,"/store",not write)]
    if controls:
        mounts.append(("control","/control",not write))
    s.start("maintenance",s.images["elasticsearch",FINAL],mounts=mounts,user="0",offline=True,
            entry="/bin/sh",args=["-c","exec sleep infinity"])
    try:
        return s.execute("maintenance","/bin/sh","-eu","-c",command,data=data).stdout
    finally:
        s.stop("maintenance")


def issue(s, cluster, snapshot, cut):
    require(all(re.fullmatch("[A-Za-z0-9_-]{22}",x) for x in (cluster,snapshot)),"invalid ES identity")
    identity=helper(s,"working","stat -c '%d:%i' /store").decode().strip()
    metadata=[ "supero-elk-restore-v1",FINAL+"@"+s.images["elasticsearch",FINAL].split("@")[1],
               s.volume("working"), identity, cluster,snapshot,sha(json.dumps(cut,sort_keys=True).encode()) ]
    receipt=("\n".join(metadata)+"\n").encode()
    helper(s,"working",'''test -d /store/_state
test ! -e /store/.supero-u8
cat > /store/.supero-u8
chmod 0444 /store/.supero-u8
sha256sum /store/.supero-u8 | cut -d' ' -f1 > /control/sha256
chmod 0444 /control/sha256''',data=receipt,write=True,controls=True)
    s.report["admission"]={"receipt_sha256":sha(receipt),"cluster":cluster,"snapshot":snapshot}
    return receipt


def guard_refusal(s,store):
    def digest():
        return helper(s,store,"cd /store && find . -type f -exec sha256sum {} + | LC_ALL=C sort | sha256sum")
    before=digest()
    s.start("maintenance",s.images["elasticsearch",FINAL],entry="/bin/sh",args=["/run/start","eswrapper"],
            mounts=[(store,DATA,False),("control","/run/supero-es-admission",True)],offline=True,
            configs=[("product-start-verified.sh","/run/start")],env={"SUPERO_ES_VOLUME":s.volume(store)})
    name=s.name("maintenance")
    result=s.docker("wait",s.ids[name])
    require(result.stdout.strip()==b"1","wrong store was not refused")
    msg=s.docker("logs",s.ids[name]).stderr
    require(b"restore admission mismatch" in msg,"unexpected refusal reason")
    s.stop("maintenance")
    require(digest()==before,"refusal changed storage")


def target_events(s):
    s.start_ls()
    s.nginx_writer(False)
    require(s.http("nginx","/fixture/new?hidden=1",checked=False)[0]==404,"target Nginx request")
    s.stop("nginx")
    eq=line(STAMP_A)
    id_a,id_b,id_c="2"*32,"3"*32,"4"*32
    batch=(f"{eq} {id_a}\n{eq} {id_b}\n{eq} {id_a}\n").encode()
    s.append("access-u8.log",batch+b"invalid synthetic access record\n")
    s.append("access-u8.log",(line("01/Jan/2001:00:00:00 +0000","/fixture/mapping")+" "+"5"*32+"\n").encode())
    wait(lambda:len(s.hits())==8,"valid target events and idempotent repeated event")
    wait(lambda:s.execute("logstash","test","-s","/usr/share/logstash/data/nginx-rejects.log",check=False).returncode==0,"parse rejects")
    wait(lambda:bool(s.execute("logstash","find","/usr/share/logstash/data/dead_letter_queue/main","-name","*.log",
                               "-size","+0c","-print","-quit",check=False).stdout.strip()),"per-document mapping error in DLQ")
    require(s.es("/",user=WRITER,password="incorrect-synthetic",checked=False)[0]==401,"bad credentials accepted")
    require(s.es("/",trust=False,checked=False)[0]==0,"untrusted CA accepted")
    deny=s.es("/u8-forbidden/_doc/1",{"v":1},user=WRITER,method="PUT",checked=False)
    require(deny[0]==403,"writer escaped the log namespace")
    require(s.es("/u8-forbidden",method="HEAD",checked=False)[0]==404,"forbidden index created")
    s.stop("elasticsearch")
    deferred=(line(STAMP_B,"/fixture/during-outage")+" "+id_c+"\n").encode()
    s.append("access-u8.log",deferred)
    def queued():
        stats=s.execute("logstash","curl","-fsS","http://127.0.0.1:9600/_node/stats/pipelines/main")
        return json.loads(stats.stdout)["pipelines"]["main"]["queue"]["events_count"]>0
    wait(queued,"persistent queue during outage")
    name=s.name("logstash")
    s.verify("container",name)
    s.docker("kill",s.ids[name])
    s.stop("logstash")
    s.start_es(FINAL,"working")
    s.start_ls()
    wait(lambda:len(s.hits())==9,"pending event after killed Logstash")
    s.append("access-u8.log",batch+deferred)
    # An explicit final distinct event fences the earlier reread in this single-worker fixture.
    fence=(line(STAMP_B,"/fixture/fence")+" "+"6"*32+"\n").encode()
    s.append("access-u8.log",fence)
    wait(lambda:"6"*32 in {h["_id"] for h in s.hits()},"post-replay fence")
    s.stop("logstash")
    hits=s.hits()
    require(len(hits)==10 and events(s.search())==events(hits),"target Kibana/ES discrepancy")
    by_id={h["_id"]:h for h in hits}
    require(all(projection(by_id[i])==original_fields(eq) for i in (id_a,id_b)), "equal-looking events changed")
    require(projection(by_id[id_c])==original_fields(line(STAMP_B,"/fixture/during-outage")),"outage event changed")
    require(len(s.search("2025-12-31T23:59:59Z","2026-01-01T00:00:00Z"))==4,"UTC boundary mismatch")
    require(len([h for h in hits if h["_source"]["url"]["original"]=="/fixture/new"])==1,"live request lost")
    s.report["target"]={"count":len(hits),"utc_window":4,"bad_password":401,"untrusted_ca":"refused",
                        "forbidden_write":403,"parse_reject":True,"mapping_dlq":True,"queued_at_kill":True,
                        "equal_request_ids":[id_a,id_b],"pending_id":id_c}
    s.stop("kibana")
    s.stop("elasticsearch")
    return hits


def qualify(s,cut,baseline,original,bridge,cluster):
    print("Target ingestion, failures and restart",flush=True)
    expected=target_events(s)
    s.start_es(OLD,"rollback")
    restore(s,False,baseline,original)
    s.start_kb()
    s.start_ls(queue="replayqueue")
    wait(lambda:len(s.hits())==len(expected),"rollback replay")
    raw=s.execute("client","cat","/u8/logs/access-u8.log").stdout
    s.append("access-u8.log",raw)
    def caught_up():
        stat=s.execute("client","stat","-c","%s","/u8/logs/access-u8.log").stdout.decode().strip()
        pos=s.execute("logstash","cat","/usr/share/logstash/data/nginx.sincedb",check=False)
        return any(len(row.split())>=4 and row.split()[3]==stat for row in pos.stdout.decode().splitlines())
    wait(caught_up,"rollback replay file offset")
    s.stop("logstash")
    require(events(s.search())==events(expected),"rollback changed IDs, fields or time")
    s.report["rollback"]={"version":OLD,"count":len(expected),"raw_bytes":len(raw),"segment_sha256":sha(raw),
                          "repeat_replay":True,"snapshot":original}
    s.stop("kibana")
    s.stop("elasticsearch")
    guard_refusal(s,"working")  # restored but not admitted
    receipt=issue(s,cluster,bridge,cut)
    guard_refusal(s,"original")
    guard_refusal(s,"empty")
    helper(s,"wrong","mkdir /store/_state; touch /store/_state/segments_1; cat > /store/.supero-u8",data=receipt,write=True)
    guard_refusal(s,"wrong")
    from u8_compose import normal_entry
    normal_entry(s,expected)
