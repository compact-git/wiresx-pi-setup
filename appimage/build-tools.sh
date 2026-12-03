#!/bin/sh
# Builds the helper programs bundled in the AppImage, inside a Debian 12 (bookworm) container
# (an old glibc, so they run on newer distributions too):
#   yad   (dialogs; uses the host's GTK3)          — every architecture
#   box64 (runs x86_64 Wine on ARM)                — aarch64 only
# Usage (in the container): sh appimage/build-tools.sh <output folder>
#   e.g. docker run --rm -v "$PWD:/src" -w /src debian:bookworm sh appimage/build-tools.sh out/tools-$(uname -m)
set -eu
OUT="$1"
YAD_TAG="v14.1"
BOX64_TAG="v0.4.4"
mkdir -p "$OUT"
OUT=$(cd "$OUT" && pwd)
ARCH=$(uname -m)

export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -y -q --no-install-recommends ca-certificates git build-essential pkg-config \
  autoconf automake intltool gettext libgtk-3-dev cmake python3 file

# ---- yad: no HTML / spell / source view / tools / icon browser; standalone = no GSettings schema needed
rm -rf /tmp/yad
git clone -q --depth 1 --branch "$YAD_TAG" https://github.com/v1cont/yad /tmp/yad
cd /tmp/yad
autoreconf -ivf >/dev/null 2>&1
intltoolize --automake --copy --force >/dev/null
./configure -q --prefix=/usr --enable-standalone --disable-html --disable-spell --disable-sourceview \
  --disable-tools --disable-icon-browser
make -s -j"$(nproc)"
strip src/yad
install -m 755 src/yad "$OUT/yad"
cp COPYING "$OUT/yad.COPYING"
echo "yad $YAD_TAG $(git rev-parse HEAD)" >"$OUT/BUILDINFO"
ldd "$OUT/yad" | sed 's/^/  yad: /'

# ---- box64 (generic ARM64 build with the dynamic recompiler)
if [ "$ARCH" = aarch64 ]; then
  rm -rf /tmp/box64
  git clone -q --depth 1 --branch "$BOX64_TAG" https://github.com/ptitSeb/box64 /tmp/box64
  cd /tmp/box64
  mkdir -p build && cd build
  cmake .. -DARM_DYNAREC=ON -DCMAKE_BUILD_TYPE=RelWithDebInfo -DNO_LIB_INSTALL=ON -DNO_CONF_INSTALL=ON >/dev/null
  make -s -j"$(nproc)"
  mkdir -p "$OUT/box64/x64lib"
  install -m 755 box64 "$OUT/box64/box64"
  strip "$OUT/box64/box64"
  # Only the x86_64 GCC runtime libraries box64 ships for programs that need them (GCC Runtime Library
  # Exception); its other libraries (OpenSSL, mbed TLS, libpng) are not needed by Wine and are left out.
  cp ../x64lib/libstdc++.so.6 ../x64lib/libgcc_s.so.1 "$OUT/box64/x64lib/"
  cp ../system/box64.box64rc "$OUT/box64/box64rc"
  cp ../LICENSE "$OUT/box64/LICENSE"
  echo "box64 $BOX64_TAG $(git -C .. rev-parse HEAD)" >>"$OUT/BUILDINFO"
  ldd "$OUT/box64/box64" | sed 's/^/  box64: /'
fi
cat "$OUT/BUILDINFO"
