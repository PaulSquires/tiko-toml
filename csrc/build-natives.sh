#!/usr/bin/env bash
# build-natives.sh <name> <target>: csrc/*.c built into lib/ for one target, in the layout
# '#foreignlib' probes -- written by 'tiko new --lib --natives', run by
# .github/workflows/natives.yml, and runnable by hand (clang and llvm-ar on PATH; on macOS
# Apple's clang and ar).
#   windows-x86_64: lib/<name>.dll (exports: every global csrc defines, through a .def) and
#                   lib/<name>_windows_x86_64.a
#   linux-x86_64:   lib/<name>_linux_x86_64.so (soname its own name) and .a
#   macos-arm64:    lib/<name>_macos_arm64.dylib (install name @rpath/...) and .a
set -euo pipefail
name=$1; target=$2
stem="${name}_${target//-/_}"
CC=${CC:-clang}
rm -rf lib out/natives
mkdir -p lib out/natives/shared out/natives/static
case $target in
    windows-x86_64) triple=x86_64-pc-windows-msvc; pic= ;;
    linux-x86_64)   triple=x86_64-pc-linux-gnu;    pic=-fPIC ;;
    linux-arm64)    triple=aarch64-unknown-linux-gnu; pic=-fPIC ;;
    macos-arm64)    triple=arm64-apple-macosx13.0; pic= ;;
    *) echo "build-natives: unknown target '$target'" >&2; exit 2 ;;
esac
for c in csrc/*.c; do
    o=$(basename "${c%.c}").o
    "$CC" --target=$triple -O2 $pic -D_CRT_SECURE_NO_WARNINGS -Icsrc -c "$c" -o "out/natives/shared/$o"
    cp "out/natives/shared/$o" "out/natives/static/$o"
done
AR=${AR:-$(command -v llvm-ar || command -v ar)}
"$AR" rcs "lib/$stem.a" out/natives/static/*.o
case $target in
    windows-*)
        NM=${NM:-$(command -v llvm-nm)}
        { echo "EXPORTS"; "$NM" --extern-only --defined-only --format=just-symbols out/natives/shared/*.o; } > "out/natives/$name.def"
        "$CC" --target=$triple -shared -fuse-ld=lld -o "lib/$name.dll" \
            -Wl,-def:"out/natives/$name.def" -Wl,-implib:"out/natives/$name.lib" out/natives/shared/*.o ;;
    macos-*)
        "$CC" --target=$triple -dynamiclib -Wl,-install_name,"@rpath/$stem.dylib" -o "lib/$stem.dylib" out/natives/shared/*.o ;;
    *)
        "$CC" --target=$triple -shared -Wl,-soname,"$stem.so" -o "lib/$stem.so" out/natives/shared/*.o ;;
esac
ls -l lib
