#!/usr/bin/env bash
# PS5 Yamagi Quake II - Native Quake II port for PlayStation 5.
# Copyright (C) 2026 BlackBearReloaded
# SPDX-License-Identifier: GPL-3.0-or-later

set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
template="$root/third_party/ps5-native-app-boilerplate"
prefix="$root/.deps/ps5-opengl/release/sdk"
case "${YQ2_PS5_OPENING_BENCH:-0}" in
    0) app_definitions='YQ2_PS5 NO_SDL_GYRO' ;;
    1) app_definitions='YQ2_PS5 NO_SDL_GYRO YQ2_PS5_OPENING_BENCH=1 YQ2_PS5_RUN_SECONDS=45' ;;
    *) echo 'YQ2_PS5_OPENING_BENCH must be 0 or 1' >&2; exit 2 ;;
esac
case "${YQ2_PS5_MODE_BENCH:-0}" in
    0) ;;
    1) app_definitions='YQ2_PS5 NO_SDL_GYRO YQ2_PS5_OPENING_BENCH=1 YQ2_PS5_MODE_BENCH=1 YQ2_PS5_RUN_SECONDS=90' ;;
    *) echo 'YQ2_PS5_MODE_BENCH must be 0 or 1' >&2; exit 2 ;;
esac

# Build in an isolated stage; dependencies and the upstream checkout stay intact.
stage="$root/build/ps5-native-fixed"

[[ -f "$template/Makefile" && -f "$template/tools/build.sh" ]] || {
	printf 'missing PS5 native-app boilerplate: %s\n' "$template" >&2
	exit 2
}
python3 "$root/tools/deps.py" verify --strict --group source --group native --group graphics --group pacbrew
bash "$root/tools/setup-native-dependencies.sh" >/dev/null
test -s "$root/src/ps5/ps5_main.c"

[[ $(realpath -m -- "$stage") == "$root/build/ps5-native-fixed" ]] || exit 2
rm -rf -- "$stage"
mkdir -p "$stage/.deps"
cp "$template/Makefile" "$stage/Makefile"
for directory in assets runtime sce_sys tooling tools; do
	mkdir -p "$stage/$directory"
	cp -a "$template/$directory/." "$stage/$directory/"
done
# The stage consumes the same manifest as the outer build. Give it a private
# SDK for its AGC imports and share only the verified zlib and PacBrew trees.
cp "$root/deps.json" "$stage/"
cp "$root/tools/"{deps.py,setup-native-dependencies.sh,setup-pacbrew-dependencies.sh} "$stage/tools/"
mkdir -p "$stage/.deps/native" "$stage/third_party"
cp -a "$root/.deps/native/ps5-payload-sdk" "$stage/.deps/native/"
ln -s "$root/.deps/native/zlib" "$stage/.deps/native/zlib"
ln -s "$root/.deps/pacbrew" "$stage/.deps/pacbrew"
ln -s "$root/third_party/yquake2" "$stage/third_party/yquake2"
export DEPS_OFFLINE=1

rm -rf -- "$stage/src"
mkdir -p "$stage/src"
cp -a "$stage/third_party/yquake2/src/." "$stage/src/"
rm -rf -- \
	"$stage/src/backends/windows" \
	"$stage/src/client/refresh/gl1" \
	"$stage/src/client/refresh/soft" \
	"$stage/src/client/refresh/gl3/glad-gles3"
rm -f -- \
	"$stage/src/backends/unix/main.c" \
	"$stage/src/win-wrapper/wrapper.c" \
	"$stage/src/client/input/sdl3.c" \
	"$stage/src/client/vid/glimp_sdl2.c" \
	"$stage/src/client/vid/glimp_sdl3.c" \
	"$stage/src/client/refresh/gl3/gl3_sdl.c"
mkdir -p "$stage/src/ps5"
cp -a "$root/src/ps5/." "$stage/src/ps5/"

rm -rf -- "$stage/include"
mkdir -p "$stage/include"
cp -a "$prefix/include/." "$stage/include/"
cp -a "$root/assets/." "$stage/assets/"
cp -a "$root/sce_sys/." "$stage/sce_sys/"
bash "$template/tools/validate-assets.sh" "$stage/sce_sys"
cp "$root/tooling/native/app_heap.c" "$stage/src/app_heap.c"
cp "$root/tooling/native/runtime_shims.c" "$stage/src/runtime_shims.c"
cp "$root/tooling/native/app-symbols.map" "$stage/tooling/native/app-symbols.map"
cp "$stage/tooling/native/ps5-pie.ld" "$stage/tooling/native/ps5-pie-base.ld"
cp "$root/tooling/native/ps5-pie.ld" "$stage/tooling/native/ps5-pie.ld"

heap_default='write_u64(result.data, result.heap_size, std::numeric_limits<std::uint64_t>::max());'
test "$(grep -Fc "$heap_default" "$stage/tooling/native/sce_module_writer.cpp")" = 1
sed -i "s/$heap_default/write_u64(result.data, result.heap_size, 0x10000000ULL);/" \
	"$stage/tooling/native/sce_module_writer.cpp"
test "$(grep -Fc -- '--eh-frame-hdr \' "$stage/tools/build.sh")" = 1
sed -i 's@--eh-frame-hdr \\@--eh-frame-hdr --wrap=malloc --wrap=calloc --wrap=realloc --wrap=free --wrap=posix_memalign --wrap=malloc_usable_size \\@' \
	"$stage/tools/build.sh"
test "$(grep -Fc -- 'args=("$standard" -O2 -Wall -Wextra -ffunction-sections -fdata-sections)' "$stage/tools/build.sh")" = 1
sed -i 's@args=("\$standard" -O2 -Wall -Wextra -ffunction-sections -fdata-sections)@args=("\$standard" -std=gnu11 -O2 -Wall -Wextra -ffunction-sections -fdata-sections "-DYQ2OSTYPE=\\"PS5\\"" "-DYQ2ARCH=\\"x86_64\\"")@' \
	"$stage/tools/build.sh"
test "$(grep -Fc -- '"$sdk_root/bin/prospero-lld" -T' "$stage/tools/build.sh")" = 1
sed -i 's@"\$sdk_root/bin/prospero-lld" -T@"\$sdk_root/bin/prospero-lld" -L"\$sdk_root/target/lib" -T@' \
	"$stage/tools/build.sh"

sdk="$stage/.deps/native/ps5-payload-sdk"
mkdir -p "$stage/build/native-imports"
# The boilerplate's compiler wrapper routes through ccache by default; only fall back without it.
command -v ccache >/dev/null || export USE_CCACHE=0
# The official SDK ships complete import libraries for the Agc modules; they replace the
# game's old hand-written stubs, which lack the symbols newer runtimes call.
for library in libSceAgc.so libSceAgcDriver.so; do
	cp "$prefix/lib/$library" "$sdk/target/lib/$library"
done

mkdir -p "$stage/vendor"
compiler_runtime="$(clang-18 --print-resource-dir)/lib/linux/libclang_rt.builtins-x86_64.a"
test -s "$compiler_runtime"
{
	printf 'SEARCH_DIR("%s")\n' "$sdk/target/lib"
	printf 'SEARCH_DIR("%s")\n' "$prefix/lib"
	printf 'EXTERN(ps5_agc_gate2_run)\n'
	printf 'GROUP (\n'
	printf '  "%s"\n' "$prefix/lib/libPS5OpenGLCore33.a"
	printf '  "%s"\n' "$sdk/target/lib/libunwind.a"
	printf '  "%s"\n' "$sdk/target/lib/libc++abi.a"
	printf '  "%s"\n' "$sdk/target/lib/libc++.a"
	printf '  "%s"\n' "$compiler_runtime"
	printf ')\n'
} > "$stage/vendor/libps5_opengl_group.a"

printf '%s\n' \
	"APP_DEFINITIONS=$app_definitions" \
	'APP_INCLUDE_PATHS=include src/ps5 src/client/refresh/gl3/glad/include' \
	'APP_STATIC_ARCHIVES=vendor/libps5_opengl_group.a' \
	'PACBREW_PACKAGES=sdl2' > "$stage/.env"

make -C "$stage" --no-print-directory app
printf 'Built native app stage: %s\n' "$stage/dist/PPSA99007"
