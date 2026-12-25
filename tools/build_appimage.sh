#!/bin/sh
# Builds dist/Autopsy-x86_64.AppImage. Needs blood, clang, mksquashfs, curl, ar and tar.
# For a plain program instead, `blood build autopsy.main -o autopsy` is enough.
set -eu
cd "$(dirname "$0")/.."
mkdir -p .build dist
ROOT=$PWD/.build/oldlibc
LIBS=lib/x86_64-linux-gnu
# Linking against the C library of 2018 lets the program start on old and new systems.
if [ ! -e "$ROOT/ready" ]; then
  mkdir -p "$ROOT"
  for d in libc6 libc6-dev; do
    curl -fL -o ".build/$d.deb" "http://archive.ubuntu.com/ubuntu/pool/main/g/glibc/${d}_2.27-3ubuntu1.6_amd64.deb"
    (cd .build && ar x "$d.deb" data.tar.xz && tar -C "$ROOT" -xf data.tar.xz && rm data.tar.xz)
  done
  rm -rf "$ROOT/usr/include"
  ln -sfn /usr/include "$ROOT/usr/include"
  mkdir -p "$ROOT/usr/lib/gcc" "$ROOT/lib64"
  ln -sfn /usr/lib/gcc/x86_64-linux-gnu "$ROOT/usr/lib/gcc/x86_64-linux-gnu"
  ln -sfn "/usr/$LIBS/libgcc_s.so.1" "$ROOT/$LIBS/libgcc_s.so.1"
  ln -sfn "../$LIBS/ld-2.27.so" "$ROOT/lib64/ld-linux-x86-64.so.2"
  for l in dl:2 rt:1 util:1 resolv:2; do ln -sfn "../../../$LIBS/lib${l%:*}.so.${l#*:}" "$ROOT/usr/$LIBS/lib${l%:*}.so"; done
  touch "$ROOT/ready"
fi
cat > .build/cc <<CC
#!/bin/sh
for a in "\$@"; do case "\$a" in -c|-S|-E|--version|-v|-print-*|-dump*) exec clang --sysroot="$ROOT" "\$@";; esac; done
exec clang --sysroot="$ROOT" "\$@" -Wl,-z,nopack-relative-relocs
CC
chmod +x .build/cc
BLOOD_CC=$PWD/.build/cc BLOOD_CPU=generic blood build autopsy.main -o .build/autopsy

[ -e .build/runtime ] || curl -fL -o .build/runtime https://github.com/AppImage/type2-runtime/releases/download/continuous/runtime-x86_64
DIR=.build/AppDir
rm -rf "$DIR"
mkdir -p "$DIR/usr/bin" "$DIR/usr/share/applications" "$DIR/usr/share/icons/hicolor/scalable/apps" "$DIR/usr/share/icons/hicolor/256x256/apps" "$DIR/usr/share/doc/autopsy"
cp .build/autopsy "$DIR/usr/bin/autopsy"
cp art/autopsy.desktop "$DIR/usr/share/applications/"
cp art/icon.svg "$DIR/usr/share/icons/hicolor/scalable/apps/autopsy.svg"
cp art/icon.png "$DIR/usr/share/icons/hicolor/256x256/apps/autopsy.png"
cp LICENSE NOTICES.txt "$DIR/usr/share/doc/autopsy/"
ln -s usr/bin/autopsy "$DIR/AppRun"
ln -s usr/share/applications/autopsy.desktop "$DIR/autopsy.desktop"
cp art/icon.png "$DIR/autopsy.png"
ln -s autopsy.png "$DIR/.DirIcon"
rm -f .build/app.squashfs
mksquashfs "$DIR" .build/app.squashfs -root-owned -noappend -comp zstd -quiet -no-progress
cat .build/runtime .build/app.squashfs > dist/Autopsy-x86_64.AppImage
chmod +x dist/Autopsy-x86_64.AppImage
ls -l dist/*.AppImage
