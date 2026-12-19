<!--
PS5 Yamagi Quake II - Native Quake II port for PlayStation 5.
Copyright (C) 2026 BlackBearReloaded
SPDX-License-Identifier: GPL-3.0-or-later
-->

# Build and dependency reproduction

On Ubuntu 24.04 or WSL, run `make host-deps` once to install the build
tools, including Clang and LLD 18. Use Python 3.12 or newer.

```sh
make deps deps-verify
DEPS_OFFLINE=1 make smoke pkg deps-bundle
```

The [dependency guide](DEPENDENCIES.md) explains the layout and update process.
`make test` fetches just the source group and runs the host regressions.
`make check` verifies native dependencies and helper checksums offline.
`make smoke` links the SDK consumer. `make native` builds under
`build/ps5-native-fixed/` with an isolated payload SDK for the AGC imports.
The boilerplate stage reads the same manifest, with network fetches disabled.

`make package` creates the app folder and playable demo ZIP in `dist/`.
`make pkg` also builds and verifies the PKG with the pinned wheel.
`make deps-bundle` writes `dist/PPSA99007-source.tar.gz`. Each archive has
a SHA-256 sidecar. The demo installer is checked and extracted without execution.

The SDK starts at 1080p60 and switches size and refresh rate at runtime. The game
selects 1080p, 1440p or 2160p from its Video menu and always requests 120 Hz
(`src/ps5/ps5_refresh.h`, applied before `eglInitialize`); `sce_sys/param.json` declares
the 120 Hz capability. A display that cannot show 120 Hz keeps presenting at 60 Hz.

Normal builds open the menu and allow unlimited play. Diagnostic builds are
opt-in: `YQ2_PS5_OPENING_BENCH=1` captures the opening scene for 45 seconds;
`YQ2_PS5_MODE_BENCH=1` exercises repeated resolution switches for 90 seconds.
Neither is enabled in release packages.
