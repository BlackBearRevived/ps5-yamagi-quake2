#!/usr/bin/env bash
# PS5 Yamagi Quake II - Native Quake II port for PlayStation 5.
# Copyright (C) 2026 BlackBearReloaded
# SPDX-License-Identifier: GPL-3.0-or-later

# Read-only dependency check; does not rebuild, deploy or contact the console.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
prefix=$(realpath -- "${PS5_OPENGL_PREFIX:-$root/.deps/ps5-opengl/current}")
manifest=$(sha256sum "$prefix/manifest.sha256" | cut -d' ' -f1)
[[ $manifest == 0d432edc9d648d6e0cccb4d5eb3db8484f10ba4b075b5ccf23edda3251b66360 ]] || { echo "FAIL: expected the pinned official ps5-opengl 1.0.4 SDK." >&2; exit 1; }
(cd "$prefix" && sha256sum --check --strict manifest.sha256 >/dev/null)
[[ $(git -C "$root/upstream/yquake2" rev-parse HEAD) == 76e81f9f3fc3ed859006d81904bfeb6cb33fb525 ]] || {
    echo 'FAIL: Yamagi base commit differs from the handoff.' >&2; exit 1;
}
(cd "$root/tooling/native" && sha256sum --check --strict SHA256SUMS >/dev/null)
git -C "$root/upstream/yquake2" diff --exit-code HEAD -- >/dev/null
printf '%s\n' 'PASS: pinned SDK, Yamagi base commit and copied native helper hashes.' \
    'This does not validate game patches, native packaging or console execution.'
