"""Check both APT selections against the downloaded binaries and the full image."""
import json
from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parent
control = {f"{n}={v}" for n, v, *_ in json.loads(Path(sys.argv[1]).read_bytes())["dpkg"]}
for name, selection, count in [("packages", "pins", 32), ("closure", "runtime-additions", 50)]:
    log = (root / (name + ".log")).read_text()
    pins = set((root / selection).read_text().splitlines())
    assert pins <= control
    hashes = set(re.findall(r"^SHA256: (.*)$", log, re.M))
    downloads = set(re.findall(r"^([a-f0-9]{64})  .*deb$", log, re.M))
    assert hashes == downloads and len(hashes) == count
    for arch in ["arm64", "amd64"]:
        packages = set()
        for block in log.split("\nPackage: ")[1:]:
            fields = dict(re.findall(r"^(Architecture|Version): (.*)$", block, re.M))
            if fields["Architecture"] in ("all", arch):
                packages.add(block.splitlines()[0] + "=" + fields["Version"])
        assert packages == pins
    print(name, len(pins), count)
