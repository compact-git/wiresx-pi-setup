#!/usr/bin/env bash
# Builds the installer AppImage: appimage/out/WIRES-X-Setup_v<version>-<arch>.AppImage
#   appimage/build.sh <x86_64|aarch64> [tools folder]
#     tools folder: output of build-tools.sh for that architecture (yad, and box64 for aarch64).
#                   aarch64 cannot be built without box64. Without yad, the AppImage uses the host's yad / zenity.
# Needs: bash, curl, git, tar, xz, sha256sum, python3 (runs on x86_64; the AppImage for aarch64 is packed here too)
set -Eeuo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
ARCH="${1:?usage: build.sh <x86_64|aarch64> [tools folder]}"
TOOLS="${2:-}"
VER="$(cat "$HERE/VERSION")"
case "$ARCH" in x86_64|aarch64) ;; *) echo "arch must be x86_64 or aarch64" >&2; exit 2 ;; esac

# ---- pinned inputs
WINE_NAME="wine-10.0-amd64-wow64"
WINE_SHA256="aeebbbf239e548f0136f1cd72a2e109dd9a572a8f703da3c09fa40d74d5c255f"
WINE_URL="https://github.com/Kron4ek/Wine-Builds/releases/download/10.0/$WINE_NAME.tar.xz"
NOTO_TAG="Sans2.004"
NOTO_SHA256="dff723ba59d57d136764a04b9b2d03205544f7cd785a711442d6d2d085ac5073"
NOTO_LICENSE_SHA256="6a73f9541c2de74158c0e7cf6b0a58ef774f5a780bf191f2d7ec9cc53efe2bf2"
TOOL_BASE="https://github.com/AppImage"

CACHE="$HERE/build/cache"; WORK="$HERE/build/$ARCH"; OUTDIR="$HERE/out"
AD="$WORK/AppDir"; PAY="$AD/payload"
mkdir -p "$CACHE" "$OUTDIR"
rm -rf "$WORK"; mkdir -p "$PAY"

check() { echo "$2  $1" | sha256sum -c --quiet - || { echo "SHA-256 mismatch: $1" >&2; exit 1; }; }

# ---- Wine 10.0 (Kron4ek). Taken from the copy in this repository (mirror/) when it is there, else from GitHub
W="$CACHE/$WINE_NAME.tar.xz"
if [ ! -f "$W" ]; then
  if ls "$ROOT/mirror/$WINE_NAME.tar.xz.part"* >/dev/null 2>&1; then cat "$ROOT/mirror/$WINE_NAME.tar.xz.part"* >"$W"
  else curl -fL --retry 3 -o "$W" "$WINE_URL"; fi
fi
check "$W" "$WINE_SHA256"
mkdir -p "$PAY/runtime/wine"
tar -xJf "$W" -C "$PAY/runtime/wine"
ln -sfn "$WINE_NAME" "$PAY/runtime/wine/current"
# The WIRES-X fixes (32-bit parts): replace the originals
LIB32="$PAY/runtime/wine/$WINE_NAME/lib/wine/i386-windows"
for f in wininet.dll msgsm32.acm comctl32.dll user32.dll; do
  [ -f "$LIB32/$f" ] || { echo "missing in Wine: $f" >&2; exit 1; }
  install -m 644 "$HERE/src/share/wine-fixes/$f" "$LIB32/$f"
done

# ---- the kit's programs
cp -a "$HERE/src/bin" "$HERE/src/lib" "$HERE/src/share" "$PAY/"
find "$PAY" -name __pycache__ -prune -exec rm -rf {} +
echo "$VER" >"$PAY/share/VERSION"
echo "$ARCH" >"$PAY/share/ARCH"
cp "$ROOT/LICENSE" "$PAY/share/LICENSE"
cp "$HERE/THIRD_PARTY_NOTICES.md" "$PAY/share/THIRD_PARTY_NOTICES.md"
cp "$ROOT/mirror/wine-10.0-SHA256SUMS" "$PAY/share/wine-fixes/" 2>/dev/null || true

# ---- Japanese font (Noto Sans JP, SIL OFL 1.1)
F="$CACHE/noto-$NOTO_TAG"
if [ ! -f "$F/Sans/SubsetOTF/JP/NotoSansJP-Regular.otf" ]; then
  rm -rf "$F"
  git clone -q --depth 1 --branch "$NOTO_TAG" --filter=blob:none --sparse https://github.com/notofonts/noto-cjk "$F"
  git -C "$F" sparse-checkout set --no-cone /Sans/SubsetOTF/JP/NotoSansJP-Regular.otf /LICENSE
fi
check "$F/Sans/SubsetOTF/JP/NotoSansJP-Regular.otf" "$NOTO_SHA256"
check "$F/LICENSE" "$NOTO_LICENSE_SHA256"
mkdir -p "$PAY/share/fonts"
cp "$F/Sans/SubsetOTF/JP/NotoSansJP-Regular.otf" "$PAY/share/fonts/"
cp "$F/LICENSE" "$PAY/share/fonts/LICENSE-NotoSansJP.txt"

# ---- bundled helpers (yad; box64 for aarch64)
mkdir -p "$PAY/runtime/tools"
if [ -n "$TOOLS" ] && [ -f "$TOOLS/yad" ]; then
  install -m 755 "$TOOLS/yad" "$PAY/runtime/tools/yad"
  cp "$TOOLS/yad.COPYING" "$PAY/runtime/tools/yad.COPYING" 2>/dev/null || true
else
  echo "note: no yad bundled (the host's yad / zenity will be used)" >&2
fi
if [ "$ARCH" = aarch64 ]; then
  [ -n "$TOOLS" ] && [ -x "$TOOLS/box64/box64" ] || { echo "aarch64 needs box64 (build-tools.sh output)" >&2; exit 1; }
  cp -a "$TOOLS/box64" "$PAY/runtime/box64"
fi
[ -n "$TOOLS" ] && [ -f "$TOOLS/BUILDINFO" ] && cp "$TOOLS/BUILDINFO" "$PAY/share/BUILDINFO"

# ---- AppDir root
install -m 755 "$HERE/src/AppRun" "$AD/AppRun"
cp "$HERE/src/share/icons/wiresx-lab.svg" "$AD/wiresx-lab.svg"
ln -sfn wiresx-lab.svg "$AD/.DirIcon"
cat >"$AD/wiresx-kit.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=WIRES-X Linux Kit
Name[ja]=WIRES-X Linux キット
Comment=Installs the WIRES-X Linux Kit into your home folder
Comment[ja]=WIRES-X Linux キットをホームフォルダに導入します
Exec=AppRun
Icon=wiresx-lab
Terminal=false
Categories=HamRadio;Network;
EOF

# ---- pack (appimagetool + the static type2 runtime: needs only fusermount on the user's PC)
T="$CACHE/appimagetool-x86_64.AppImage"; R="$CACHE/runtime-$ARCH"
[ -f "$T" ] || curl -fL --retry 3 -o "$T" "$TOOL_BASE/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage"
[ -f "$R" ] || curl -fL --retry 3 -o "$R" "$TOOL_BASE/type2-runtime/releases/download/continuous/runtime-$ARCH"
chmod +x "$T"
OUT="$OUTDIR/WIRES-X-Setup_v${VER}-${ARCH}.AppImage"
rm -f "$OUT"
ARCH="$ARCH" "$T" --appimage-extract-and-run --no-appstream --runtime-file "$R" "$AD" "$OUT" >"$WORK/appimagetool.log" 2>&1 ||
  { cat "$WORK/appimagetool.log" >&2; exit 1; }
chmod +x "$OUT"
{
  echo "WIRES-X-Setup v$VER $ARCH"
  echo "wine $WINE_NAME $WINE_SHA256"
  echo "noto-cjk $NOTO_TAG NotoSansJP-Regular.otf $NOTO_SHA256"
  echo "appimagetool $(sha256sum "$T" | cut -d' ' -f1)"
  echo "runtime-$ARCH $(sha256sum "$R" | cut -d' ' -f1)"
  [ -f "$PAY/share/BUILDINFO" ] && cat "$PAY/share/BUILDINFO"
} >"$OUT.buildinfo"
ls -l "$OUT"
