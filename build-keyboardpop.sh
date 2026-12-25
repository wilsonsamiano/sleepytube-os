#!/usr/bin/env bash
set -euo pipefail

# Rebuilds KeyboardPOP (https://github.com/wilsonsamiano/Omarchy-KeyboardPOP)
# with strict baseline x86-64 flags (no AVX/AVX2) for the 1st Gen Surface Go
# (Intel Pentium Gold 4415Y), verifies instruction safety, and installs it into
# archiso-profile/airootfs/.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOTFS="$SCRIPT_DIR/archiso-profile/airootfs"
REPO_URL="https://github.com/wilsonsamiano/Omarchy-KeyboardPOP.git"
TMP_DIR="$(mktemp -d /tmp/keyboardpop-rebuild.XXXXXX)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "==> Cloning $REPO_URL..."
git clone --depth 1 "$REPO_URL" "$TMP_DIR/src"

echo "==> Building KeyboardPOP for baseline x86-64..."
mkdir -p "$TMP_DIR/build"
cd "$TMP_DIR/build"
qmake6 "$TMP_DIR/src/keyboardpop.pro" \
  'QMAKE_CFLAGS+=-march=x86-64 -mtune=generic -mno-avx -mno-avx2 -mno-fma -mno-bmi -mno-bmi2 -mno-lzcnt' \
  'QMAKE_CXXFLAGS+=-march=x86-64 -mtune=generic -mno-avx -mno-avx2 -mno-fma -mno-bmi -mno-bmi2 -mno-lzcnt'
make -j"$(nproc)"

echo "==> Checking for AVX/AVX2/FMA/BMI/LZCNT/TZCNT instructions..."
if objdump -d "$TMP_DIR/build/keyboardpop" | grep -E '\b(vmov|vadd|vsub|vmul|vpxor|vpcmpeq|vzeroupper|vfmadd|andn|bzhi|pext|pdep|shlx|shrx|sarx|tzcnt|lzcnt)\b'; then
    echo "ERROR: Non-baseline instructions detected in binary!" >&2
    exit 1
fi
echo "OK: clean baseline x86-64 binary."

echo "==> Installing KeyboardPOP into $ROOTFS..."
install -Dm755 "$TMP_DIR/build/keyboardpop" "$ROOTFS/usr/local/bin/keyboardpop"
install -Dm644 "$TMP_DIR/src/pkgbuild/70-keyboardpop-touchscreen.rules" "$ROOTFS/etc/udev/rules.d/70-keyboardpop-touchscreen.rules"
install -Dm644 "$TMP_DIR/src/pkgbuild/keyboardpop.svg" "$ROOTFS/usr/share/icons/hicolor/scalable/apps/keyboardpop.svg"
install -Dm644 "$TMP_DIR/src/LICENSE" "$ROOTFS/usr/share/licenses/keyboardpop/LICENSE"

echo "==> Done! Updated $ROOTFS/usr/local/bin/keyboardpop"
ls -lh "$ROOTFS/usr/local/bin/keyboardpop"
