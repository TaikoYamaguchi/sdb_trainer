"""Check both APT selections against the downloaded binaries and the full image."""
import json
from pathlib import Path
import re
import sys
from urllib.parse import unquote

root = Path(__file__).resolve().parent
control = {f"{n}={v}" for n, v, *_ in json.loads(Path(sys.argv[1]).read_bytes())["dpkg"]}
for name, selection, count in [("packages", "pins", 32), ("closure", "runtime-additions", 50)]:
    log = (root / (name + ".log")).read_text()
    pins = set((root / selection).read_text().splitlines())
    assert pins <= control
    hashes = set(re.findall(r"^SHA256: (.*)$", log, re.M))
    downloads = set(re.findall(r"^([a-f0-9]{64})  .*deb$", log, re.M))
    assert hashes == downloads and len(hashes) == count
    by_filename = {unquote(filename): digest for digest, filename in
                   re.findall(r"^([a-f0-9]{64})  (\S+\.deb)$", log, re.M)}
    assert len(by_filename) == count
    for arch in ["arm64", "amd64"]:
        packages = set()
        for block in log.split("\nPackage: ")[1:]:
            fields = dict(re.findall(r"^(Architecture|Version|SHA256|Filename): (.*)$", block, re.M))
            package = block.splitlines()[0]
            filename = f"{package}_{fields['Version']}_{fields['Architecture']}.deb"
            assert by_filename[filename] == fields["SHA256"]
            assert Path(fields["Filename"]).name == filename.replace(fields["Version"], fields["Version"].split(":")[-1])
            if fields["Architecture"] in ("all", arch):
                packages.add(block.splitlines()[0] + "=" + fields["Version"])
        assert packages == pins
    print(name, len(pins), count)
