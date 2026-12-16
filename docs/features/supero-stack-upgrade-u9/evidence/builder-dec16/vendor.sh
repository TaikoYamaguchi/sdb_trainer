set -eu
test "$(docker context inspect colima --format '{{.Endpoints.docker.Host}}')" = unix:///Users/chanwook.lee/.colima/default/docker.sock
test "$(docker --context colima info --format '{{.Name}} {{.Architecture}} {{.OSType}}')" = 'colima aarch64 linux'
case $1 in
slim) image=$(awk '/^FROM /&&!/ AS /{print $2}' control/backend/Dockerfile); set -- gcc libc6-dev libpq-dev ;;
full) image=$(awk '/^FROM /&&/ AS /{print $2}' control/backend/Dockerfile); set -- linux-libc-dev=6.12.121-1 libunbound8=1.26.3-0+deb13u1 libc6=2.41-12+deb13u6 libc-bin=2.41-12+deb13u6 libc-dev-bin=2.41-12+deb13u6 libc6-dev=2.41-12+deb13u6 ;;
*) exit 1 ;;
esac
echo "$image"
docker --context colima run --rm --pull=never --platform linux/arm64 --label supero.u9=builder-0251b0 --security-opt no-new-privileges -i --entrypoint sh "$image" -se -- "$@" <<'INNER'
dpkg --add-architecture amd64
apt-get update -o APT::Update::Error-Mode=any
sha256sum /var/lib/apt/lists/*InRelease
cd /tmp
apt-get -s --no-install-recommends --no-remove install "$@" > sim
cat sim
sed -nE 's/^Inst ([^ ]+) (\[[^]]+\] )?\(([^ ]+) .*\[([^]]+)\]\).*/\1 \3 \4/p' sim > list
test "$(grep -c '^Inst ' sim)" = "$(wc -l < list)"
while read -r pkg v arch; do
 case "$arch" in
 all) echo "$pkg=$v";;
 arm64)
  echo "$pkg:arm64=$v"
  case "$pkg" in
   libhwasan0) echo "libhwasan0:amd64=$v libquadmath0:amd64=$v" ;;
   rpcsvc-proto) apt-cache policy rpcsvc-proto:amd64 >&2; echo "rpcsvc-proto:amd64=$(apt-cache policy rpcsvc-proto:amd64 | awk '/Candidate:/{print $2}')" ;;
   *aarch64-linux-gnu) echo "${pkg%aarch64-linux-gnu}x86-64-linux-gnu:amd64=$v" ;;
   *) echo "$pkg:amd64=$v" ;;
  esac ;;
 *) exit 1;; esac
done <list > selection
cat selection
apt-cache show $(cat selection) > metadata
grep -E '^(Package|Architecture|Version|Source|Filename|SHA256|Depends):' metadata
apt-get download $(cat selection)
sha256sum *.deb
INNER
