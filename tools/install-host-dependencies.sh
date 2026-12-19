#!/usr/bin/env bash
# PS5 Yamagi Quake II - Native Quake II port for PlayStation 5.
# Copyright (C) 2026 BlackBearReloaded
# SPDX-License-Identifier: GPL-3.0-or-later

# Read-only dependency check; does not rebuild, deploy or contact the console.
set -euo pipefail
sudo apt-get update
sudo apt-get install -y build-essential clang clang-18 lld-18 llvm-18 make ninja-build ccache python3 python3-venv git pkg-config unzip libssl-dev libsdl2-dev libegl1-mesa-dev libgl1-mesa-dri glslang-tools
