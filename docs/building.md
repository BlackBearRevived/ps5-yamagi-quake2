<!--
PS5 Yamagi Quake II - Native Quake II port for PlayStation 5.
Copyright (C) 2026 BlackBearReloaded
SPDX-License-Identifier: GPL-3.0-or-later
-->

# Build and dependency reproduction

The supported release uses the official ps5-opengl SDK pinned in
`dependencies.json`. Run `make deps`, `make test`, then `make package`.
Python 3.12+, Clang, Make, SDL2 and Mesa development libraries are required;
native builds also use Clang/LLD 18 and the pinned public payload toolchain.

`make deps` downloads the SDK from the ps5-opengl release (`tools/fetch-opengl-sdk.sh`),
verifies the archive and manifest checksums and exposes it at `.deps/ps5-opengl/current`.
The SDK starts at 1080p60 and switches size and refresh rate at runtime. The game
selects 1080p, 1440p or 2160p from its Video menu and always requests 120 Hz
(`src/ps5/ps5_refresh.h`, applied before `eglInitialize`); `sce_sys/param.json` declares
the 120 Hz capability. A display that cannot show 120 Hz keeps presenting at 60 Hz.

| Dependency | Pin |
| --- | --- |
| Yamagi 8.70 | `76e81f9f3fc3ed859006d81904bfeb6cb33fb525` |
| Native app boilerplate | `722f2227a8bb6fa2229120546995b6562552c752` plus the tracked RELRO patch |
| Public payload SDK / PacBrew SDL2 | `v0.42` / `v0.40.2`, archive hashes checked |
| ps5-opengl SDK | `1.0.4` (archive `503dd4b6…`) |
| SDK manifest | `0d432edc9d648d6e0cccb4d5eb3db8484f10ba4b075b5ccf23edda3251b66360` |

Existing dependency caches with different pins must be moved aside
explicitly. Bootstrap does not silently overwrite them.

`make check` validates frozen source, SDK and native helper hashes. `make test`
runs host input/save, lifecycle, resolver, geometry, particle, audio, resolution
switching, renderer restart and package regressions. `make native` stages a
complete build under `build/ps5-native-fixed/`.
`make package` adds the hash-verified official demo and original notices to
`dist/PPSA99007.zip`, with an accompanying SHA-256 file.

GitHub Actions publishes the folder ZIP only, and the build makes no image.
FFPFSC downloads were withdrawn after a console startup failure despite passing
offline round-trip checks.

The SDK release carries its own sources and rebuild guide. The game uses the current 128 MiB native heap helper with all six allocator
wraps, and retains the tested PacBrew SDL2 input/audio integration.

Normal builds open the menu and allow unlimited play. Diagnostic builds are
opt-in: `YQ2_PS5_OPENING_BENCH=1` captures the opening scene for 45 seconds;
`YQ2_PS5_MODE_BENCH=1` exercises repeated resolution switches for 90 seconds.
Neither is enabled in release packages.

CI rebuilds the application independently using the same SDK; its executable
is not byte-identical to the development build and retains its own validation
scope. See the release's validation receipt for checks on the downloadable ZIP.
