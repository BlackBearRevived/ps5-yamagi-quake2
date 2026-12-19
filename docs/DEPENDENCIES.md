<!--
PS5 Yamagi Quake II - Native Quake II port for PlayStation 5.
Copyright (C) 2026 BlackBearReloaded
SPDX-License-Identifier: GPL-3.0-or-later
-->

# Dependency maintenance

[deps.json](../deps.json) records source commits, archive hashes, destinations,
licenses and upstream tracking rules. Run `python3 tools/deps.py list` for the
current versions. The manager and setup scripts follow ProsperoLight's layout.

| Location | Contents |
| --- | --- |
| `third_party/` | Yamagi and the native app boilerplate |
| `patches/yquake2/` | Patches applied in filename order at fetch time |
| `.deps/downloads/` | Original downloads indexed by SHA-256 |
| `.deps/native/` | Payload SDK, zlib source and compiled host library |
| `.deps/ps5-opengl/release/sdk/` | OpenGL SDK verified against its inner manifest |
| `.deps/pacbrew/sysroot/` | SDL2 headers and libraries |
| `.deps/release/` | Verified ps5-pkgkit wheel |
| `build/`, `dist/` | Intermediate files and final artifacts |

Run `make source-deps` for patched sources or `make deps` for all eight inputs.
`make deps-verify` requires every entry. It checks stamps, Git revisions, local
edits, single-file hashes and the SDK file manifest. Archives are hash-checked
before extraction. Set `DEPS_OFFLINE=1` to refuse downloads after fetching.
The source archive includes both patched Git trees and their verification
records. Download binary dependencies and demo data separately with `make deps`.
`make clean` removes build outputs. `make distclean` also removes managed
dependencies and download and compiler caches. Keep any local edits first.

## Updating a pin

Use `make deps-outdated` to query upstreams, then `make deps-update NAME=zlib`
or `make deps-update NAME=zlib TO=1.4`. Use `NAME=all` for all tracked entries.
Review the manifest and generated notices together. Run `make lint` and the
[full build](building.md). The payload SDK and official demo are held fixed.
Regenerate notices with `python3 tools/deps.py notices` after manual edits.

## Refreshing a patch

Keep upstream changes in `patches/<dependency>/*.patch`. To rebase the
Yamagi patch, use a separate checkout of the desired revision, apply the
existing patch, resolve any conflicts and export the complete diff against
that revision. Replace the patch file, then rerun the pin update and tests.
Tests and the native stage both consume the already patched source.
The historical G7 patch at the root of `patches/` is an experiment outside
the public SDK build.

## Automation

The weekly **Dependency updates** workflow maintains one `deps/update`
branch and holds back changes whose patches fail. It leaves maintainer commits
alone. Configure repository Actions secrets `DEPS_APP_CLIENT_ID` and
`DEPS_APP_PRIVATE_KEY` for a GitHub App installed with Contents and Pull
requests read/write. The app opens or updates one PR, which starts Build.
Without the secrets, the run summary links to the manual PR form.
Updates are never merged automatically. Main builds save verified downloads
and compiler caches. The nightly compiler snapshot is published separately.
