set -eu
test "$(docker context inspect colima --format '{{.Endpoints.docker.Host}}')" = unix:///Users/chanwook.lee/.colima/default/docker.sock
test "$(docker --context colima info --format '{{.Name}} {{.Architecture}} {{.OSType}}')" = 'colima aarch64 linux'
image=python:3.15.3-slim-trixie@sha256:b70a7fb3e60ceaf202ec9643be7d05cfddd334840ec58c54cda64242d743e41d
docker --context colima pull --platform linux/arm64 "$image"
docker --context colima run --rm --pull=never --platform linux/arm64 --label supero.u9=runtime-6ff6b2 --security-opt no-new-privileges -i --entrypoint sh "$image" -se <<'INNER'
python -VV
dpkg-query -W
apt-get update -o APT::Update::Error-Mode=any
apt-get -s --no-install-recommends --no-remove install procps libtk8.6 libfribidi0 libharfbuzz0b
dpkg --add-architecture amd64
apt-get update -o APT::Update::Error-Mode=any
sha256sum /var/lib/apt/lists/*InRelease
cd /tmp
apt-get -s --no-install-recommends --no-remove install procps libtk8.6 libfribidi0 libharfbuzz0b | sed -nE "s/^Inst ([^ ]+) \(([^ ]+) .*\[([^]]+)\]\)/\1 \2 \3/p" > list
while read -r pkg v arch; do case "$arch" in all) echo "$pkg=$v";; arm64) echo "$pkg:arm64=$v $pkg:amd64=$v";; *) exit 1;; esac; done <list > selection
cat selection
apt-cache show $(cat selection) |grep -E "^(Package|Version|Source|Filename|Architecture|SHA256):"
apt-get download $(cat selection)
sha256sum *.deb
INNER
