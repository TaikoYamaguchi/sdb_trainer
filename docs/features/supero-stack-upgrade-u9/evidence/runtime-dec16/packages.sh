set -eu
test "$(docker context inspect colima --format '{{.Endpoints.docker.Host}}')" = unix:///Users/chanwook.lee/.colima/default/docker.sock
test "$(docker --context colima info --format '{{.Name}} {{.Architecture}} {{.OSType}}')" = 'colima aarch64 linux'
image=python:3.15.3-slim-trixie@sha256:b70a7fb3e60ceaf202ec9643be7d05cfddd334840ec58c54cda64242d743e41d
docker --context colima pull --platform linux/arm64 "$image"
docker --context colima run --rm --pull=never --platform linux/arm64 --label supero.u9=runtime-6ff6b2 --security-opt no-new-privileges -i --entrypoint sh "$image" -se -- $(cat pins) <<'INNER'
dpkg --add-architecture amd64
apt-get update -o APT::Update::Error-Mode=any
sha256sum /var/lib/apt/lists/*InRelease
cd /tmp
for arg; do
 pkg=${arg%=*}
 version=${arg#*=}
 for arch in arm64 amd64; do
  case $pkg in sensible-utils|perl-modules-5.40|postgresql-client|postgresql-client-common) test $arch = arm64 || continue; dist=$arg;; *) dist=$pkg:$arch=$version;; esac
  apt-cache show "$dist" | grep -E '^(Package|Architecture|Version|Source|Filename|SHA256):'
  apt-get download "$dist"
 done
done
sha256sum *.deb
INNER
