#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE_DIR="$SCRIPT_DIR/archiso-profile"
WORK_DIR="$SCRIPT_DIR/work"
OUT_DIR="$SCRIPT_DIR/out"

if [[ "$EUID" -ne 0 ]]; then
    echo "ERROR: build.sh must be run as root (e.g. sudo ./build.sh)." >&2
    exit 1
fi

# Safety guard: Pentium Gold 4415Y (Surface Go 1st Gen) has NO AVX/AVX2.
if grep -qi 'cachyos' "$PROFILE_DIR/pacman.conf"; then
    echo "ERROR: CachyOS repo detected in archiso-profile/pacman.conf!" >&2
    echo "Surface Go 1st Gen requires baseline x86_64 Arch [core]/[extra] packages only." >&2
    exit 1
fi

# Safety guard: ensure no ELF binaries in airootfs require x86-64-v2/v3/v4 ISA level.
for bin_dir in "$PROFILE_DIR/airootfs/usr/local/bin" "$PROFILE_DIR/airootfs/usr/local/sbin"; do
    [[ -d "$bin_dir" ]] || continue
    while IFS= read -r -d '' f; do
        if file -b "$f" | grep -q '^ELF '; then
            if readelf -n "$f" 2>/dev/null | grep -qE 'x86-64-v[234]'; then
                echo "ERROR: $f requires x86-64-v2/v3/v4 ISA level (incompatible with Pentium Gold 4415Y)!" >&2
                readelf -n "$f" >&2
                exit 1
            fi
        fi
    done < <(find "$bin_dir" -type f -print0)
done

if ! command -v mkarchiso >/dev/null 2>&1; then
    echo "==> Installing archiso..."
    pacman -S --needed --noconfirm archiso
fi

# Ensure executables have right mode on disk before mkarchiso
chmod 755 \
    "$PROFILE_DIR/airootfs/usr/local/bin/sleepytube-session" \
    "$PROFILE_DIR/airootfs/usr/local/bin/sleepytube-browser" \
    "$PROFILE_DIR/airootfs/usr/local/bin/sleepytube-bar" \
    "$PROFILE_DIR/airootfs/usr/local/bin/sleepytube-blackout" \
    "$PROFILE_DIR/airootfs/usr/local/bin/sleepytube-settings" \
    "$PROFILE_DIR/airootfs/usr/local/bin/sleepytube-installer" \
    "$PROFILE_DIR/airootfs/usr/local/bin/sleepytube-ctl" \
    "$PROFILE_DIR/airootfs/usr/local/bin/sleepytube-agents" \
    "$PROFILE_DIR/airootfs/usr/local/bin/sleepydive-mcp" \
    "$PROFILE_DIR/airootfs/usr/local/bin/sleepydive-web" \
    "$PROFILE_DIR/airootfs/usr/local/bin/keyboardpop" \
    "$PROFILE_DIR/airootfs/usr/local/sbin/sleepytube-install-backend" \
    "$PROFILE_DIR/airootfs/usr/local/sbin/sleepytube-updater" \
    "$PROFILE_DIR/airootfs/usr/local/sbin/sleepytube-timesync" \
    "$PROFILE_DIR/airootfs/home/sleepy/.config/labwc/autostart"

echo "==> Cleaning previous work directory..."
rm -rf "$WORK_DIR"
mkdir -p "$OUT_DIR"

echo "==> Building SleepyTube OS ISO..."
mkarchiso -v -w "$WORK_DIR" -o "$OUT_DIR" "$PROFILE_DIR"

if [[ -n "${SUDO_USER:-}" ]]; then
    chown -R "$SUDO_USER:$SUDO_USER" "$OUT_DIR"
fi

echo ""
echo "==> Build complete!"
ls -lh "$OUT_DIR"/sleepytube-os-*.iso
echo "==> SHA256 checksums:"
sha256sum "$OUT_DIR"/sleepytube-os-*.iso
