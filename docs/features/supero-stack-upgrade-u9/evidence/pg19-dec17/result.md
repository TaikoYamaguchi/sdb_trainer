# Keep the PostgreSQL 19.0 pin pending full rehearsal

The official rebuild contains Debian security updates worth testing. **Keep the existing index** in Compose and U6 until a fresh isolated runner can complete the affected regression and rollback plan. This comparison establishes ARM64 logical restore and backout on generated records. It leaves overall U9 qualification blocked.

## Which image changed

At 2026-12-16 15:55 UTC the public [19.0 tag](metadata/tag.json) matched the [rebuild](metadata/ffa9a6909478743bc0d0ad74a0540bba05b2986730665aa4ad8b092ec0422553) byte for byte. The [control](metadata/4ea94de574c17f0372722806c949757050fbb1cd7648410fe45d6bba275cc00e) matches the existing [freeze](../freeze-platforms.json). Both indexes list Linux amd64, arm/v5, arm/v7, arm64/v8, 386, ppc64le, riscv64 and s390x. Only riscv64 retained its child. Architecture listing establishes availability only. Index annotations attribute the same Debian trixie-slim base per platform to both builds.

| Linux | Child manifest, old → new | Config, old → new | Final entries each | Changed |
| --- | --- | --- | ---: | ---: |
| arm64/v8 | 7a2d71c0 → 753a971d | 0b9282c2 → 9dbfaba3 | 10,472 | 58 |
| amd64 | 3fb624f6 → daf0de86 | d4bc8477 → a74a5e6d | 10,470 | 58 |

[Exact descriptors and hashes](metadata/) · [Layer sizes](collection.txt) · [Installed inventories, changed files and group digests](out/report.json) · [Complete normalized paths](out/)

On each architecture, 11 of 12 compressed layer digests changed. The first layer matched. All 48 descriptors, 46 unique blobs (635,323,984 bytes), configurations and ordered uncompressed layer identities verified. The runtime config objects matched, including command, entrypoint name, PGDATA, volume, port and environment. The entrypoint **contents** changed. No path additions or removals, file type, mode or UID/GID changes were observed in the normalized comparison. It excludes timestamps and extended attributes. The overlay handled two whiteouts per image. No image code ran during file inspection.

The annotated upstream [old revision](https://github.com/docker-library/postgres/tree/431640c75318610961eabb6417cd3ea8140c643f/19/trixie) and [new revision](https://github.com/docker-library/postgres/tree/5f4fd2610c1a678ef1bc7ec2962e39f32d895387/19/trixie) have the same Dockerfile and docker-ensure-initdb.sh. All six [source blobs](source/inputs.sha256) matched GitHub object IDs. Both image pairs' entrypoint hashes match their respective source. The [five added lines](source/entrypoint.diff) set archive_mode=off on the temporary server during new cluster initialization. Compose calls scripts/postgres-drain.sh then postgres/start-verified.sh, which requires an admitted volume with PG_VERSION 19. The upstream entrypoint detects that file and bypasses initialization. No tracked service setting enables archiving. The probes measured final archive_mode off and did not instrument the temporary process. These are registry and source checks without a signed build attestation or an independent image rebuild.

## Installed packages and advisories

Each inventory contains 148 installed packages. Nine versions changed. PostgreSQL server, client, JIT and libpq5 remain 19.0-2.pgdg13+1. Within each architecture the PG19 bin, lib, share, extension and system locale directory inventories match, including 47 extension controls. The system library inventory differs, including the loader, libc, libcrypto, libssl and libzstd. Equal PG files alone cannot prove binary or locale compatibility.

| Debian source | Affected packages | Version change | High rows absent on rebuild |
| --- | --- | --- | ---: |
| glibc | libc-bin, libc-l10n, libc6, locales | 2.41-12+deb13u5 → 2.41-12+deb13u6 | 4 for [CVE-2026-136270](https://security-tracker.debian.org/tracker/CVE-2026-136270) |
| openssl | libssl3t64, openssl, openssl-provider-legacy | 3.5.9-1~deb13u1 → 3.5.10-1~deb13u1 | 6 for [CVE-2026-107494](https://security-tracker.debian.org/tracker/CVE-2026-107494) and [CVE-2026-124709](https://security-tracker.debian.org/tracker/CVE-2026-124709) |
| libzstd | libzstd1, zstd | 1.5.7+dfsg-1 → 1.5.7+dfsg-1+deb13u1 | 2 for [CVE-2026-124851](https://security-tracker.debian.org/tracker/CVE-2026-124851) |

The [historical ARM64 scan](../image-advisories.json) had 100 rows. Rechecking the **same control** with the December 16 Trivy database retained those 100 and added four glibc rows plus one each for libsqlite3-0 and dpkg. Compare only the two [new scans](scan/bindings.json) to attribute change to the image.

| ARM64, identical offline DB | Critical | High | Unique IDs | Debian rows | Go rows |
| --- | ---: | ---: | ---: | ---: | ---: |
| [Pinned](scan/old.json.gz) | 2 | 104 | 51 | 80 | 26 |
| [Rebuild](scan/new.json.gz) | 2 | 92 | 47 | 68 | 26 |

Zero additions. Each of the [12 removed rows](scan/removed.jsonl) matches an installed replacement version and a trixie-security fixed version in the [Debian captures](scan/debian.sha256). Both Critical rows remain, CVE-2026-6653 in libxml2 and CVE-2025-68121 in the Go standard library in gosu. The scanner used other vendors' severity for some findings. This measures package exposure only. Reachability, other severities, AMD64 scanner results and G7 remain open. No scanner exception or release clearance.

## ARM64 write and backout

Each leg passed G0, endpoint, identity, capacity and ownership checks before exercising a fresh isolated cluster. Every server used the verified twelve layers, one internal network member, no published port and a unique labelled volume at /var/lib/postgresql. The existing control index was local. The untagged rebuild manifest was loaded from verified blobs and left cached. No shared cleanup. The receipts show absence of each owned container, network and volume after removal.

| Leg | Checked outcome |
| --- | --- |
| [Control](db/control.json) | Generated three rows, identity 3, ICU order 1,3,2. Created a custom zstd logical dump. |
| [Rebuild](db/rebuild.json) | Restored the complete observation. Insert returned ID 4. Read back four committed values and dumped again. |
| [Fresh old image](db/backout.json) | Restored all four values, identity 4, ICU order 4,1,3,2 and the same [post-write SHA-256](db/run.txt). |

All legs reported server 190000, C collation and ctype, UTF8, ICU version 153.128, pgcrypto 1.4, hstore 1.8, pg_trgm 1.6 and plpgsql 1.0. The probe exercised digest, key lookup, similarity and reader SELECT with no INSERT privilege. Those fields also matched after the new write. Generated data only. No coverage of arbitrary extensions, TLS clients, representative data, power loss, write fencing or service timing.

## Re-entry

The previous private joined profile occupied 27,488,760 KiB. The host had 26,960,400 KiB free before the private scanner copy and 24,648,248 KiB at backout. This host lacks room to reproduce the observed footprint with headroom. The old footprint is a sizing observation. The 85 GiB virtual disk in [recovery](../../recovery.md) is a separate allocation. No prior profile was started, deleted or credited as disposed.

Provide space for a new isolated profile, images, working copies and load samples. Obtain a separate exact PlaySpec change plan before editing docker-compose.yml:74 and scripts/u6_rehearsal.py:21 together. The latter selects the mount by exact image equality. Rebind current freeze, platform and fingerprint evidence and keep prior receipts. Recheck U6 admission and U7 drain guards, both PG suites, clean and restored migrations, grants, extensions, locale, sequences, data reconciliation and PG12 rollback. Repeat client and worker contracts, dev/prod, nine-service startup and recovery, matched load and advisory checks. Record the actual journal read exit and verified post-deletion socket and profile state in a new owned run. The [three absent historical observations](../isolated-receipts-dec16/result.md) stay missing.

[Commands, limits and inverse](commands.md) · [Independent reviews](reviews.md) · [Unchanged gate failure](gate.txt). Keep Firebase Admin 7.8.0 with HTTPX 0.28.1 for engineering only. Strict G1, 194 G3 infos, all 13 blocked groups, five withheld native verdicts, U3 refusal, unknown prior simulator disposal, stale matrix and pending independent qualification remain. No approval, deployment, waiver or PR.
