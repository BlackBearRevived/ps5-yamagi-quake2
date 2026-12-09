#!/usr/bin/env python3
# PS5 Yamagi Quake II - Native Quake II port for PlayStation 5.
# Copyright (C) 2026 BlackBearReloaded
# SPDX-License-Identifier: GPL-3.0-or-later

"""Restore immutable source pins and the pinned official ps5-opengl SDK."""
import argparse
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]


def run(*args, **kwargs):
    return subprocess.run(args, check=True, **kwargs)


def checkout(url, revision, destination):
    if not destination.exists():
        destination.parent.mkdir(parents=True, exist_ok=True)
        run('git', 'clone', '--no-checkout', url, str(destination))
        run('git', '-C', str(destination), 'checkout', '--detach', revision)
    head = subprocess.check_output(['git', '-C', str(destination), 'rev-parse', 'HEAD'], text=True).strip()
    if head != revision:
        raise SystemExit(f'{destination}: wrong revision; preserve it and move it aside before retrying')
    run('git', '-C', str(destination), 'diff', '--exit-code', 'HEAD', '--')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--host-only', action='store_true')
    args = parser.parse_args()
    pins = json.loads((ROOT / 'dependencies.json').read_text())
    for name in ('yamagi',) if args.host_only else ('yamagi', 'native_app'):
        pin = pins[name]
        checkout(pin['url'], pin['revision'], ROOT / pin['directory'])
    if args.host_only:
        return
    cache = ROOT / '.deps'
    prefix = subprocess.check_output(['bash', str(ROOT / 'tools/fetch-opengl-sdk.sh')], text=True).strip()
    current = cache / 'ps5-opengl/current'
    current.parent.mkdir(parents=True, exist_ok=True)
    if current.is_symlink() or current.exists():
        current.unlink()
    current.symlink_to(prefix, target_is_directory=True)
    run('bash', str(ROOT / 'tools/check.sh'))
    template = ROOT / pins['native_app']['directory']
    run('bash', str(template / 'tools/setup-native-dependencies.sh'))
    pacbrew = cache / 'pacbrew'
    if not pacbrew.exists():
        run('bash', str(template / 'tools/setup-pacbrew-dependencies.sh'), '--resolve', 'sdl2')
        pacbrew.symlink_to(template / '.deps/pacbrew', target_is_directory=True)


if __name__ == '__main__':
    main()
