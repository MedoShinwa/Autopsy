#!/bin/sh
# Builds Autopsy.exe and autopsy-cli.exe on Linux. Needs blood, clang, lld, llvm-ar, python3, curl.
# On Windows itself, run `blood build autopsy.main -o raw.exe` and then the two brand_exe.py lines.
set -eu
cd "$(dirname "$0")/.."
mkdir -p .build/winlib dist
KIT=llvm-mingw-20250528-ucrt-ubuntu-22.04-x86_64
KIT_DIR=${LLVM_MINGW:-.build/$KIT}
if [ ! -d "$KIT_DIR" ]; then
  curl -fL -o .build/kit.tar.xz "https://github.com/mstorsjo/llvm-mingw/releases/download/20250528/$KIT.tar.xz"
  tar -C .build -xf .build/kit.tar.xz
fi
AR=$(command -v llvm-ar || command -v llvm-ar-18)
# Import libraries: lists of what the DLLs that ship with Windows offer. No code from them is linked in.
for n in kernel32 user32 gdi32 shell32 dwmapi bcrypt ws2_32 ucrt synchronization crypt32 advapi32 ole32 comctl32 secur32; do
  cp "$KIT_DIR/x86_64-w64-mingw32/lib/lib$n.a" ".build/winlib/$n.lib"
done
# Microsoft's C start-up code is not needed: windows_start.c does its part. The others stay empty.
clang --target=x86_64-pc-windows-msvc -O2 -mno-stack-arg-probe -c tools/windows_start.c -o .build/start.obj
rm -f .build/winlib/msvcrt.lib
"$AR" rcs .build/winlib/msvcrt.lib .build/start.obj
for n in vcruntime legacy_stdio_definitions oldnames; do printf '!<arch>\n' > ".build/winlib/$n.lib"; done

VERSION=$(sed -n 's/^ *version: "\(.*\)"/\1/p' package.blood | head -1)
# x86-64: runs on every 64-bit processor.
LIB="$PWD/.build/winlib" BLOOD_CPU=x86-64 blood build autopsy.main --target windows-x64 -o .build/raw.exe
python3 tools/brand_exe.py .build/raw.exe dist/Autopsy.exe --icon art/autopsy.ico --version "$VERSION" --app
python3 tools/brand_exe.py .build/raw.exe dist/autopsy-cli.exe --icon art/autopsy.ico --version "$VERSION"
ls -l dist/*.exe
