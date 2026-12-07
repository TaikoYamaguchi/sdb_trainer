# Independent joined runtime commands

The reviewer executed the commands below from each candidate’s detached allowlisted checkout. The private root was `/Users/chanwook.lee/PJ/.u8-6f098a4f12`. Each checkout was a direct sibling of the original repository. The final checkout ended in `-final`. All Docker commands used the socket and CLI configuration shown below. Git commands used `--no-checkout` followed by an explicit path list.

```sh
git worktree add --detach --no-checkout "$CHECKOUT" "$REV"
git -C "$CHECKOUT" restore --source="$REV" --staged --worktree -- "$ALLOWED_PATH_1" "$ALLOWED_PATH_2" ...
git -C "$CHECKOUT" restore --source="$REV" --staged -- backend/app/core/security.py
python3 -B scripts/u6_rehearsal.py negative
python3 -B scripts/u8_rehearsal.py negative
```

The 122 ordinary paths and resulting bytes are listed in `source.json`. The pre-sanitized JWT assignment has its own hash, and the baseline stage independently sanitizes it again. The projection excluded local dotenv files, production credentials, the real SMS adapter, signing material and user data. The checkout supplied the historical U8 allowlisted config files from Git objects. The parent worktree and profile were separate.

The reviewer created the private root with mode 0700 and provisioned an empty private CLI directory, a read-through copy of the cached public Colima VM base, and a verified ARM64 Compose plugin before starting the VM. The selected Compose binary digest and exact public image digest list appear in `preflight.json`.

```sh
cd "$VM/share"
env -i PATH="$PATH" HOME="$HOME" LANG=C TMPDIR="$VM/tmp" COLIMA_HOME="$VM/c" LIMA_HOME="$VM/l" DOCKER_CONFIG="$VM/cli" XDG_CACHE_HOME="$VM/cache" colima start u8 --activate=false --cpus 4 --memory 9 --disk 85 --mount "$VM/share:w" --ssh-agent=false --ssh-config=false
docker --config "$VM/cli" --host "unix://$VM/c/u8/docker.sock" info --format '{{.Name}} {{.OSType}} {{.Architecture}} {{.NCPU}} {{.MemTotal}}'
docker --config "$VM/cli" --host "unix://$VM/c/u8/docker.sock" ps -aq
docker --config "$VM/cli" --host "unix://$VM/c/u8/docker.sock" volume ls -q
docker --config "$VM/cli" --host "unix://$VM/c/u8/docker.sock" network ls --format '{{.Name}}'
cd "$CHECKOUT"
env -i PATH="$PATH" HOME="$HOME" LANG=C TMPDIR="$VM/tmp" python3 -B "$VM/fetch_images.py" "$VM"
env -i PATH="$PATH" HOME="$HOME" LANG=C TMPDIR="$VM/tmp" python3 -B scripts/u9_stack.py "$VM"
```

The public-image fetcher used `docker pull --platform linux/arm64 <digest-pinned-reference>` for each of the 15 entries, through that same checked endpoint. Cert verification used `openssl verify -x509_strict -verify_hostname <service-or-negative-host> -CAfile <generated-public-CA-file> <generated-public-leaf-file>`. The six cases for each run are in `certificate-verification.json`.

The independent observer polled `docker ps -aq --no-trunc --filter label=supero.u7.run --filter label=com.docker.compose.service` and restricted `docker inspect --type container --format ...` to IDs returned by that poll. It retained only IDs, image digests, ownership labels, health, port bindings, network memberships and mount descriptors. It also used `docker network inspect --format ...` to match the internal network to the nine running container IDs. A read-only worker-side probe ran `docker exec <checked-worker-id> python -I -S -B -c ...` to observe the first three accepts appended to the test receiver journal, independently of the harness’s final total count.

The final harness loaded the three probe bodies with `git show <start-commit>:scripts/<probe>` and verified the staged Docker build context. After the joined run, the reviewer used the immutable inspected backend image in fresh U6 PG12 and PG19 projects and ran `python -m pytest -q app/api/api_v1/routers/tests/test_comments.py::test_per_history_comments_group_replies_and_exclude_other_histories`. The focused-test runner repeated the U6 and U8 negatives before starting either database. The final independent cleanup check repeated the container, volume and network commands above.

```sh
cd "$VM/share"
env -i PATH="$PATH" HOME="$HOME" LANG=C TMPDIR="$VM/tmp" COLIMA_HOME="$VM/c" LIMA_HOME="$VM/l" DOCKER_CONFIG="$VM/cli" XDG_CACHE_HOME="$VM/cache" colima delete u8 --force --data
env -i PATH="$PATH" HOME="$HOME" LANG=C TMPDIR="$VM/tmp" COLIMA_HOME="$VM/c" LIMA_HOME="$VM/l" DOCKER_CONFIG="$VM/cli" XDG_CACHE_HOME="$VM/cache" colima list --json
```
