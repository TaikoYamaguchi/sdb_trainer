# Backend runtime packaging on December 16

**G7 remains blocked.** The corrected ARM64 fixture runs Python 3.15.3 on slim trixie. It has the same 103 application distributions and pip 26.3. The runtime scan has 61 High rows and no Critical rows at this cutoff. The full builder has six Critical findings. No upstream fix or release waiver follows from separating stages.

[Control](control-review.md) · [Rejected trial](rejected-review.md) · [Corrected plan](plan.md) · [Installed Python](python-freeze.json) · [Graph and scans](graph.tar.gz) · [Member hashes](graph-members.json)

## Inputs and decisions

The control is 4fa31a824d049307d304b7ce2183d8f7a8145516. Runtime dadd1fd78577f9d4e2e015b1a7797dc67cf52181 and freeze 90758fa8fca0e43c7005947bedbdf5e7249134d1 must be evaluated together. The [official Python](https://hub.docker.com/_/python) builder index remains d7b6a37a. The [slim-trixie index](python-index.json) has SHA-256 b70a7fb3e60ceaf202ec9643be7d05cfddd334840ec58c54cda64242d743e41d. [ARM64](python-arm64.json) ran on local Colima. [AMD64](python-amd64.json) has manifest and archive availability evidence only. The first mixed-architecture simulation failed because libc-bin packages conflict. The separate availability checks use authenticated indexes and downloaded bytes.

- [18 client dependencies](pins) and [27 runtime additions](runtime-additions) match full-image versions. [Client downloads](packages.log) and [runtime downloads](closure.log) contain InRelease digests and 82 deb digests covering both architectures. The package checker binds each filename, architecture, version and hash. APT must authenticate the indexes. Missing pins or changed hashes require a fresh review.
- The [PyPI selection](metadata.json) binds exact CPython wheels and the psycopg2 2.9.13 sdist. The initial collector needed canonical package names and queried the two build tools without versions. The version-specific recheck in graph.tar.gz downloaded and hashed all 123 selected files. The builder uses hash-checked setuptools 84.2.1, wheel 0.48.0 and packaging 26.4. Only the application installation prefix crosses into the runtime. The 26 direct pins and service and mobile graphs are unchanged.
- A clean pip dry run matched all 103 application versions. The separate HTTPX 0.29.0 trial exited 1 with ResolutionImpossible because firebase-admin 7.8.0 requires HTTPX 0.28.1. The engineering pair remains in use. The projected public freeze compared 91 direct entries. The 340 OSV queries returned no matches in their scope. That result leaves the image findings and two prior [nanopb notices](../g7-dec16/result.md) open.
- Six inventory tests passed. Stale, missing, substituted, duplicate, changed-transitive and inconsistent receipts all exited 1 before remote lookup. U0 staging checks the full recipe, both lockfiles, requirements and .dockerignore. Substituting either base or appending a stage failed both staging and freeze checks. The inverse patch restored the four original tracked inputs and removed the three new backend files. The old five freeze tests passed.

## Same-database comparison

| ARM64 archive | Bytes | Debian packages | Critical | High | IDs |
| --- | ---: | ---: | ---: | ---: | ---: |
| Published full | 514199552 | 471 | 5 | 319 | 105 |
| Fresh full | 514200064 | 471 | 5 | 319 | 105 |
| Rejected slim | 149460480 | 106 | 0 | 53 | 14 |
| Corrected slim | 159360000 | 133 | 0 | 61 | 21 |
| Separate builder | 497445376 | 468 | 6 | 486 | 270 |

The scanner and DB hashes are in the [control review](control-review.md). The archived and fresh full reports match as multisets. The comparison verifies each saved manifest, config, compressed layer and decompressed DiffID, then joins Debian rows to the installed source and binary inventory. See metrics.json, scan-bindings.json and row-delta.json in the graph archive. The corrected manifest is 2cd78a22bf7af62df06a6abfe53d106ccf35fe909ed80f3fa0ce7df535afaa46. The archive SHA-256 is 442855fd875fbbc008c7ab7d453f558f75a964e18756d4560eb49877aac0d522.

All 133 runtime Debian versions are unchanged from the control. The 338 absent packages account for all 263 removed rows, including all 116 development-package rows and all five Critical rows. Zero rows were added. The 60 retained Debian rows and one bundled Python row remain open. pip and ensurepip still declare setuptools 70.3.0 in their vendor inventories. The scan lists 78.1.1 as fixed for CVE-2025-47273. Neither inspected vendor copy contains the setuptools tree or package_index.py. This is insufficient for closure. Installing a different standalone setuptools in the builder does not repair the declaration.

The builder is a separate exposure. Its unchanged first stage was exported from the build cache and scanned independently. Compared to the previous runtime it retains 286 identical rows, removes 38 tuples and adds 206 at older versions of glibc, libunbound8 and linux-libc-dev. This includes header findings with vendor fixes. The 38 replaced tuples remain open at the builder versions. Reuse of this stage in the comparison depends on matching its recipe and every copied input. Never deploy the builder. Build-system exposure, runtime reachability, other platforms and current vendor remediation require separate assessment.

## Runtime compatibility

The first slim recipe lacked a standalone kill executable, so the nested Docker command exited 127 and the unchanged U5 worker overlay runner exited 1. See first-worker.log in the [replay archive](replay.tar.gz). [The failure archive](rejected.tar.gz) also preserves the missing Tk linkage and four lost Pillow features. The corrected runtime has procps 4.0.4, Tcl 8.6.16 and all 138 checked native paths load. The loader, bundled libraries, libpq 17.12, CPython ABI, all 16 Pillow features, five codec outputs, 148 trust anchors and Seoul/UTC timezone probes match the control. Native checks verify 12,383 and 12,460 RECORD entries respectively. Explicit installation of transitive pins adds 77 REQUESTED markers. The psycopg2 extension is recompiled.

Compose runs the same image for the Uvicorn application and worker. Media checks use sh and cat. Worker readiness uses /proc/1/stat and writable /tmp. The worker launches Celery and the scanner as Python subprocesses. The fault fixture also requires direct process-control tools. Backend health uses Python HTTP probes. The curl and wget probes in other services run in their own images. The image resize path uses Image and ImageOps. Alembic, IPython, PG17 client tools and CLI entry points remain available. U6 uses its own PG12/19 images for database recovery. The backend PG17 client cannot establish PG19 backup compatibility.

All checks used allowlisted synthetic projections. No ambient Compose, provider accounts, production configuration, private data or signing inputs were used. The raw build now excludes .venv. The synthetic image cannot attest an unrestricted build. The actual release context, supported target architecture and signed artifacts still require independent review.

## API, recovery and backout

[Regression receipts](regression.tar.gz) · [Member hashes](regression-members.json) · [Independent product review](product-review.md)

Both arms ran the U6 and U8 negative commands first. The 76 observations include one successful Firebase sentinel. Zero parent socket and Docker attempts were observed. Every clean PG12 and PG19 run verified DDL and connection targets, pip check, collection, the same 52 passing test identities and owned cleanup. The first projection missed scripts/test.sh. After restoring both test entry scripts from Git, the entry command passed all 52 on each arm. No original test was edited. The U6 suite also reported zero capture differences. All four API captures match e2d55932e1621b19ff58bad0a71620f327050e03803656eab84005fe2c7a18d9 and all four wire captures match 0544db1508d2c42bf4098fa60f53283f4df95ebee56cb27971b56b56b224a9ef.

The U6 suite and data image IDs differ from the scanned candidate. Their distribution documents differ only in the psycopg2 RECORD. The recompiled ELF differs only in .debug_line_str and .note.gnu.build-id. See bindings.json and native-rebuilds.json. The clean pair and live server backout used the measured image IDs. Historical CBC and GCM and current Linux clients completed 28 operations per engine across old, new and restored Uvicorn servers. Each engine retained six final rows across eleven SQL cutoffs. The first replay reused the current client after checking its digest and unchanged Flutter inputs. The [fresh replay](replay.tar.gz) with [member hashes](replay-members.json) rebuilt the current Linux client at dadd1fd7 using Dart 3.14.3 and verified the compiler, lock and 11 Pub inputs. Its SHA-256 c92aed8e72a88522242eb6a27b53bf6e952809efaa56a63333076d8359a93c06 matched the earlier binary. Both engines again passed 28 operations with eleven cutoffs and six final rows. Ten offline Twilio SDK transport cases and ten synthetic route outcomes matched. Pending verification still returns HTTP 500. No real messages were sent.

The corrected U6 data run took 14.704 seconds from write fence to verified CRUD, 7.999 seconds through PG12 recovery CRUD and 18.658 seconds to reconcile. The source was offline during both restores. All acknowledged markers survived recovery and no unreconciled rows remained. These local measurements do not establish operational RPO, RTO or a maximum write outage.
