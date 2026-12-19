<!--
PS5 Yamagi Quake II - Native Quake II port for PlayStation 5.
Copyright (C) 2026 BlackBearReloaded
SPDX-License-Identifier: GPL-3.0-or-later
-->

# Changelog

## 1.000.010

- Accept OpenGL 4.6 contexts and keep frame timing reports in memory until renderer shutdown.
- Pin build dependencies in a single manifest and verify the demo ZIP, PKG and source archive.
- Use the PS5 content version for release tags.

## 0.3.0-alpha.1 — 2026-12-09

- Build against the official PS5 OpenGL SDK 1.0.4, which switches size and refresh
  rate at runtime, instead of the private frozen game SDK. The game asks for 120 Hz
  before EGL starts; a display that cannot show it keeps presenting at 60 Hz.
- Use the SDK's own Agc import libraries in place of the old hand-written stubs.
- Publish the PS5 package (PKG), built and verified with ps5-pkgkit, next to the folder ZIP.
- Fetch the official demo archive from Yamagi's mirror and check its pinned SHA-256.
- Build nightly on main and keep the compiler cache snapshot fresh.
- Show the native resolution as fixed in the Video menu, disable unsupported
  fullscreen changes, and avoid unnecessary mode restarts when applying settings.

## 0.1.0-alpha.3 — 2026-09-09

- Adopt the current PS5 OpenGL runtime and native heap helper at 1080p60.
- Owner reports 60 FPS throughout the bounded gameplay check, including underwater.
- Freeze the tested SDK with full source archives and checksums for CI builds.
- Publish folder ZIP packages only; withdraw the nonworking FFPFSC format.

## 0.1.0-alpha.2 — 2026-09-08

- Fix clean-install startup by including the hash-verified official demo and
  original notices in both ZIP and FFPFSC releases.
- Unpack the finished FFPFSC in CI, compare every file and validate startup assets
  before uploading either playable package.

## 0.1.0-alpha.1 — 2026-09-08

- First packaged 1080p PS5 release of the Yamagi Quake II 8.70 port.
- Native startup, controller sampling, PCM audio, local saves and FPS overlay.
- Glyph/world batching, material grouping, instanced particles, buffer allocation
  and per-batch texture flush reuse; stable 60 FPS reported in the bounded demo test.
- Shell artwork and prepared looping selection music.
- ProsperoAI-style repository layout, pinned dependency restoration, host CI and
  game-data-free folder packaging. 4K remains experimental and is excluded.
