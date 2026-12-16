# U9 Python builder comparison

**Release qualification remains blocked.** The slim build stage reduces the ARM64 builder inventory to 135 Debian packages. Two Critical and 86 High rows remain. The runtime retains the same 61 High findings. These counts use one frozen database and say nothing about exposure on a live host.

[Independent control](control-review.md) · [Plan](plan.md) · [Step 5](plan-review.json) · [Installed inventory](python-freeze.json) · [Raw results](graph.tar.gz) · [96 member hashes](graph-members.json)

## Selection

Compare 74ab01fdb2d30dd737eb2e22d6125f9155b0eef6 with product ad1c20579772b15b1830334ee8832552a624a09d and freeze 13a9cc81b45411d12b58b2e7cc293e1b79a0b81d together. The product uses the [existing official slim index](../runtime-dec16/python-index.json) in both stages. Only the builder gained the pinned gcc, libc6-dev and libpq-dev dependency closure. The final stage, application and build locks, direct pins and context exclusions are unchanged. The separate full trial installed the six [vendor versions](full3-arm64.pins) on the full Python base. Its additional packages offered no measured benefit for the application installation.

| Linux ARM64 image | Saved bytes | Debian packages | Critical | High | IDs |
| --- | ---: | ---: | ---: | ---: | ---: |
| Published builder | 497445376 | 468 | 6 | 486 | 270 |
| Fresh full control | 497446912 | 468 | 6 | 486 | 270 |
| Full with six updates | 511398400 | 468 | 5 | 319 | 105 |
| Slim builder | 211432448 | 135 | 2 | 86 | 52 |
| Published runtime | 159360000 | 133 | 0 | 61 | 21 |
| Fresh runtime control | 159360000 | 133 | 0 | 61 | 21 |
| Runtime from slim builder | 159359488 | 133 | 0 | 61 | 21 |

The clean builds used --no-cache. Separate target exports reused the corresponding build layers. The full update trial compiled its own prefix. In graph.tar.gz, metrics.py verifies every saved descriptor, config, compressed layer, expanded DiffID and Debian version. scan-bindings.json connects the local image IDs to the exported manifests. The two original scans match their fresh counterparts as multisets. Trivy and database hashes are in the control report. Scan scope is High and Critical. See row-delta.json for multiplicity, source versions and package differences.

- In the updated full builder, 168 rows reach the named Debian versions. Another 38 header findings persist at the newer version. This accounts for 206 old tuples removed, 38 added and 286 retained.
- In the slim builder, 167 rows reach the named versions via Linux headers 6.12.121-1 and four glibc binaries 2.41-12+deb13u6. The 237 rows for absent binaries include libunbound8. Another 38 header findings change version and persist. This accounts for 442 old tuples removed, 38 added and 50 retained. Compared directly with the updated full builder, 333 binaries and 236 rows are absent, 88 rows remain and none were added. No upstream fix credit for absence.
- CVE-2026-143060 and CVE-2026-145924 remain Critical against linux-libc-dev. The header inventory cannot establish a running kernel version or applicability. The scanner names no fix for either row. The setuptools 70.3.0 declaration in pip 26.3 and its ensurepip wheel remains separate from build.lock's 84.2.1. The scanner reports CVE-2025-47273 with 78.1.1 as the fix. No matching setuptools files were observed inside those pip copies. Retain the finding. No reachability decision or exclusion was made.
- All 133 runtime Debian versions and 61 scanner tuples match across both new images. Preserve the [mobile nanopb assessment](../g7-dec16/result.md) for the unchanged Pod lock. The Python scans cannot close those two notices.

## Package and runtime evidence

Authenticated Debian indexes and per-file SHA-256 checks cover [94 slim downloads](slim4.log) and [11 full downloads](full3.log), counting each shared architecture-independent package once. Fresh scratch pins matched all four reviewed lists byte for byte. Slim selected 47 ARM64 packages and identified 48 AMD64 artifacts. Only ARM64 ran. The initial comparison could not use identical compiler names across architectures. A full-image parser missed trailing brackets and a revised shell generator failed before downloads. The next AMD64 attempt failed because rpcsvc-proto 1.4.3-1+b1 is ARM64-specific here. AMD64 used 1.4.3-1 and also needs libquadmath0. Earlier trial logs remain in the archive.

The version-specific PyPI recheck matched 123 files. A clean dry run resolved the same 103 distributions. The strict solve failed because Firebase Admin 7.8.0 requires HTTPX 0.28.1 and the latest target is 0.29.0. The engineering pair remains pinned. Public refresh compared 91 direct entries and made 340 OSV queries with zero matches. That result does not supersede image findings or the strict solve.

For each of the three builders and both fresh runtimes, prefix.py verified 11946 RECORD-listed application files. Each copied prefix matches its exporting stage. Only psycopg2's binary and corresponding RECORD changed between control and slim. The ELF changes are confined to .debug_info, .debug_line, .debug_line_str and .note.gnu.build-id. The full trial changed only .debug_line_str and the build ID. Both clean runtimes loaded 138 native libraries. Each retained pip plus the 103 distributions, CPython 3.15 ABI, Tcl, Pillow features and codecs, TLS roots, zones, libpq and process tools including external kill.

Six freeze tests passed, including independent builder and final substitutions despite identical image references. Six malformed or missing receipt trials failed before network lookup. The scratch inverse restored all original inputs and passed the original six tests. Preserve the previous worker failure, prior load slowdowns and pending SMS 500. The allowlisted fixtures establish no operational or provider results.
