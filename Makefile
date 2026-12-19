# PS5 Yamagi Quake II - Native Quake II port for PlayStation 5.
# Copyright (C) 2026 BlackBearReloaded
# SPDX-License-Identifier: GPL-3.0-or-later

SHELL := bash
.DEFAULT_GOAL := help

PS5_PAYLOAD_SDK := $(abspath .deps/native/ps5-payload-sdk)
PS5_OPENGL_PREFIX := $(abspath .deps/ps5-opengl/release/sdk)
export PS5_PAYLOAD_SDK PS5_OPENGL_PREFIX
DEPS := python3 tools/deps.py

.PHONY: help host-deps deps source-deps native-deps deps-verify deps-outdated deps-update deps-bundle lint check smoke contract test native app package demo pkg clean distclean
help:
	@printf '%s\n' 'host-deps: install Ubuntu host tools' 'source-deps: fetch patched sources' \
	  'deps: fetch all pinned dependencies' 'deps-verify: check all pins offline' \
	  'deps-outdated: check upstream versions' 'deps-update NAME=<name>|all [TO=<version>]' \
	  'deps-bundle: archive the repository and patched sources' 'test: run host regressions' \
	  'native: build the PS5 application' 'package: build the playable demo ZIP' 'pkg: also build and verify the PKG'

host-deps:
	bash tools/install-host-dependencies.sh

source-deps:
	$(DEPS) fetch --group source
	$(DEPS) verify --strict --group source

native-deps: source-deps
	$(DEPS) fetch --group native --group graphics --group pacbrew

deps:
	$(DEPS) fetch

deps-verify:
	$(DEPS) verify --strict

deps-outdated:
	$(DEPS) outdated

deps-update:
	@test -n "$(NAME)" || { echo 'Set NAME=<dependency> or NAME=all'; exit 2; }
	$(DEPS) update $(if $(filter all,$(NAME)),--all,$(NAME)) $(if $(TO),--to $(TO))

deps-bundle: source-deps
	$(DEPS) bundle dist/PPSA99007-source.tar.gz
	cd dist && sha256sum PPSA99007-source.tar.gz > PPSA99007-source.tar.gz.sha256

lint:
	$(DEPS) lint
	python3 tools/check-version.py

check:
	bash tools/check.sh

smoke: check
	$(MAKE) --no-print-directory -f tests/Makefile

test: contract

contract: source-deps lint
	python3 tests/test_deps.py
	python3 tests/ps5_contract.py
	python3 tests/test_lifecycle.py
	python3 tests/test_video_size.py
	python3 tests/test_video_menu.py
	python3 tests/test_depth_clear.py
	python3 tests/test_water_batch.py
	python3 tests/test_inline_brush.py
	python3 tests/test_renderer_restart.py
	python3 tests/test_opening_bench.py
	python3 tests/test_game_data.py
	python3 tests/test_realpath.py
	python3 tests/test_native_resolver.py
	python3 tests/test_input_saves.py
	python3 tests/test_fps_profile.py
	python3 tests/test_triangle_path.py
	python3 tests/test_particles.py
	python3 tests/test_menu_audio.py
	python3 tests/check_gamepad_defaults.py
	python3 tests/test_package.py

app: native

native: native-deps contract
	bash tools/check.sh
	bash tools/build-ps5.sh

demo:
	python3 tools/prepare-demo.py --download --destination .deps/demo-baseq2

package: native demo
	python3 tools/package.py --stage build/ps5-native-fixed/dist/PPSA99007

pkg: package
	python3 -m venv build/pkgkit
	build/pkgkit/bin/python -m pip install --no-index --no-deps --force-reinstall "$$($(DEPS) fetch --print ps5-pkgkit)"
	build/pkgkit/bin/ps5-pkgkit build dist/PPSA99007 -o dist/PPSA99007.pkg --level fast
	build/pkgkit/bin/ps5-pkgkit verify dist/PPSA99007.pkg
	cd dist && sha256sum PPSA99007.pkg > PPSA99007.pkg.sha256

clean:
	rm -rf -- build dist

distclean: clean
	$(DEPS) clean
	rm -rf -- .deps/downloads .deps/ccache
