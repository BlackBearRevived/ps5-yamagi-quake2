#!/usr/bin/env bash
# PS5 Yamagi Quake II - Native Quake II port for PlayStation 5.
# Copyright (C) 2026 BlackBearReloaded
# SPDX-License-Identifier: GPL-3.0-or-later

# Read-only dependency check; does not rebuild, deploy or contact the console.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
python3 "$root/tools/deps.py" verify --strict --group source --group native --group graphics --group pacbrew
(cd "$root/tooling/native" && sha256sum --check --strict SHA256SUMS >/dev/null)
echo "PASS: pinned sources, SDK, PacBrew and native helpers"
