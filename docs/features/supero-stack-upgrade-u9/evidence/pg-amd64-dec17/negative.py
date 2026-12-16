"""Exercise the AMD64 identity check offline without daemon access."""
import json
from runtime import BINDINGS, CHILD, check, checksum, Path, sys, verify_image

path = Path(sys.argv[1])
check(checksum(path) == BINDINGS, 'unreviewed fixture')
binding = json.loads(path.read_bytes())['old']
expected = 'sha256:'+CHILD[0]
good = dict(Id=expected, Architecture='amd64', Os='linux', RepoTags=[],
            RootFS=dict(Layers=binding['diff_ids']))
verify_image(good, expected, binding)
for case, patch in {
    'index': dict(Id='sha256:'+binding['index']),
    'sibling': dict(Id='sha256:'+CHILD[1]),
    'config': dict(Id='sha256:'+binding['config']),
    'architecture': dict(Architecture='arm64'),
    'os': dict(Os='windows'),
    'tag': dict(RepoTags=['example:test']),
    'order': dict(RootFS=dict(Layers=binding['diff_ids'][::-1])),
    'missing': dict(RootFS=dict(Layers=binding['diff_ids'][:-1])),
}.items():
    try:
        verify_image(good | patch, expected, binding)
    except ValueError:
        print('refused', case)
    else:
        raise RuntimeError(case)
