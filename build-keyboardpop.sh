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
QMAKE_EXTRA_ARGS=()
if readelf -n /usr/lib/Scrt1.o 2>/dev/null | grep -qE 'x86-64-v[234]'; then
    echo "==> Host /usr/lib/Scrt1.o requires x86-64-v2/v3/v4; looking for baseline Arch CRT objects..."
    ARCH_CRT_DIR="$SCRIPT_DIR/work/x86_64/airootfs/usr/lib"
    if [[ -f "$ARCH_CRT_DIR/Scrt1.o" ]] && ! readelf -n "$ARCH_CRT_DIR/Scrt1.o" 2>/dev/null | grep -qE 'x86-64-v[234]'; then
        mkdir -p "$TMP_DIR/baseline-crt"
        cp "$ARCH_CRT_DIR"/{Scrt1,crt1,crti,crtn}.o "$TMP_DIR/baseline-crt/"
        QMAKE_EXTRA_ARGS+=("QMAKE_LFLAGS+=-B$TMP_DIR/baseline-crt/")
        echo "OK: using baseline Arch CRT objects from $ARCH_CRT_DIR"
    else
        echo "ERROR: Host /usr/lib/Scrt1.o requires x86-64-v2/v3/v4 and no baseline Arch CRT objects were found in $ARCH_CRT_DIR." >&2
        echo "Run build-keyboardpop.sh on baseline Arch Linux, or after build.sh populates work/x86_64/airootfs/usr/lib/." >&2
        exit 1
    fi
fi

mkdir -p "$TMP_DIR/build"
cd "$TMP_DIR/build"
qmake6 "$TMP_DIR/src/keyboardpop.pro" \
  'QMAKE_CFLAGS+=-march=x86-64 -mtune=generic -mno-avx -mno-avx2 -mno-fma -mno-bmi -mno-bmi2 -mno-lzcnt' \
  'QMAKE_CXXFLAGS+=-march=x86-64 -mtune=generic -mno-avx -mno-avx2 -mno-fma -mno-bmi -mno-bmi2 -mno-lzcnt' \
  "${QMAKE_EXTRA_ARGS[@]}"
make -j"$(nproc)"

echo "==> Checking for AVX/AVX2/FMA/BMI/LZCNT/TZCNT instructions..."
if objdump -d "$TMP_DIR/build/keyboardpop" | grep -E '\b(vmov|vadd|vsub|vmul|vpxor|vpcmpeq|vzeroupper|vfmadd|andn|bzhi|pext|pdep|shlx|shrx|sarx|tzcnt|lzcnt)\b'; then
    echo "ERROR: Non-baseline instructions detected in binary!" >&2
    exit 1
fi
echo "OK: clean baseline x86-64 binary."

echo "==> Checking ELF GNU property ISA notes..."
if readelf -n "$TMP_DIR/build/keyboardpop" | grep -qE 'x86-64-v[234]'; then
    echo "ERROR: Binary requires x86-64-v2/v3/v4 ISA level (incompatible with Pentium Gold 4415Y)!" >&2
    readelf -n "$TMP_DIR/build/keyboardpop" >&2
    exit 1
fi
echo "OK: clean x86-64-baseline ELF notes."

echo "==> Installing KeyboardPOP into $ROOTFS..."
install -Dm755 "$TMP_DIR/build/keyboardpop" "$ROOTFS/usr/local/bin/keyboardpop"
install -Dm644 "$TMP_DIR/src/pkgbuild/70-keyboardpop-touchscreen.rules" "$ROOTFS/etc/udev/rules.d/70-keyboardpop-touchscreen.rules"
install -Dm644 "$TMP_DIR/src/pkgbuild/keyboardpop.svg" "$ROOTFS/usr/share/icons/hicolor/scalable/apps/keyboardpop.svg"
install -Dm644 "$TMP_DIR/src/LICENSE" "$ROOTFS/usr/share/licenses/keyboardpop/LICENSE"

echo "==> Done! Updated $ROOTFS/usr/local/bin/keyboardpop"
ls -lh "$ROOTFS/usr/local/bin/keyboardpop"
