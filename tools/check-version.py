#!/usr/bin/env python3
# PS5 Yamagi Quake II - Native Quake II port for PlayStation 5.
# Copyright (C) 2026 BlackBearReloaded
# SPDX-License-Identifier: GPL-3.0-or-later

"""Check the PS5 version against the current changelog and optional release tag."""
import json
from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parents[1]
version = json.loads((root / "sce_sys/param.json").read_text())["contentVersion"]
if not re.fullmatch(r"[0-9]{1,2}\.[0-9]{3}\.[0-9]{3}", version):
    sys.exit("Expected contentVersion in N.NNN.NNN or NN.NNN.NNN format")
if len(sys.argv) > 1 and sys.argv[1] and sys.argv[1] != version:
    sys.exit(f"Release tag must match contentVersion exactly: {version}")
heading = next((line for line in (root / "CHANGELOG.md").read_text().splitlines()
                if line.startswith("## ")), None)
if heading != f"## {version}":
    sys.exit(f"Expected the first changelog heading to be '## {version}'")
print(f"PS5 content version {version}")
