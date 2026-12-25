#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_DIR="$SCRIPT_DIR/out"
OVMF_CODE="/usr/share/edk2/x64/OVMF_CODE.4m.fd"
OVMF_VARS_SRC="/usr/share/edk2/x64/OVMF_VARS.4m.fd"
OVMF_VARS="$SCRIPT_DIR/test-ovmf-vars.fd"
DISK_IMG="$SCRIPT_DIR/test-disk.qcow2"

HEADLESS=0
CREATE_DISK=1
for arg in "$@"; do
    case "$arg" in
        --headless-check) HEADLESS=1 ;;
        --no-disk) CREATE_DISK=0 ;;
        *)
            echo "Usage: ./test-vm.sh [--headless-check] [--no-disk]" >&2
            exit 1
            ;;
    esac
done

ISO_PATH="$(ls -1t "$OUT_DIR"/sleepytube-os-*.iso 2>/dev/null | head -n 1 || true)"
if [[ -z "$ISO_PATH" ]]; then
    echo "ERROR: No SleepyTube OS ISO found in $OUT_DIR. Run 'sudo ./build.sh' first." >&2
    exit 1
fi

if [[ ! -f "$OVMF_CODE" || ! -f "$OVMF_VARS_SRC" ]]; then
    echo "ERROR: OVMF UEFI firmware not found at $OVMF_CODE" >&2
    exit 1
fi

if [[ ! -f "$OVMF_VARS" ]]; then
    cp "$OVMF_VARS_SRC" "$OVMF_VARS"
fi

if [[ "$CREATE_DISK" -eq 1 && ! -f "$DISK_IMG" ]]; then
    echo "==> Creating sparse 64GB virtual disk for installer testing: $DISK_IMG"
    qemu-img create -f qcow2 "$DISK_IMG" 64G
fi

KVM_ARGS=()
if [[ -r /dev/kvm && -w /dev/kvm ]]; then
    KVM_ARGS=(-enable-kvm -cpu host)
else
    KVM_ARGS=(-cpu qemu64)
fi

DISK_ARGS=()
if [[ "$CREATE_DISK" -eq 1 ]]; then
    DISK_ARGS=(-drive "file=$DISK_IMG,if=virtio,format=qcow2")
fi

echo "==> Booting $ISO_PATH with 4GB RAM (UEFI)..."

if [[ "$HEADLESS" -eq 1 ]]; then
    MON_SOCK="/tmp/sleepytube-qemu-mon.sock"
    SER_LOG="/tmp/sleepytube-boot.log"
    SCREEN_PPM="/tmp/sleepytube-screen.ppm"
    rm -f "$MON_SOCK" "$SER_LOG" "$SCREEN_PPM"

    qemu-system-x86_64 \
        "${KVM_ARGS[@]}" \
        -m 4096 \
        -smp 2 \
        -machine q35 \
        -drive "if=pflash,format=raw,readonly=on,file=$OVMF_CODE" \
        -drive "if=pflash,format=raw,file=$OVMF_VARS" \
        -cdrom "$ISO_PATH" \
        "${DISK_ARGS[@]}" \
        -vga virtio \
        -audiodev none,id=snd0 \
        -device intel-hda -device hda-duplex,audiodev=snd0 \
        -netdev user,id=net0 -device virtio-net-pci,netdev=net0 \
        -display none \
        -serial "file:$SER_LOG" \
        -monitor "unix:$MON_SOCK,server,nowait" \
        -daemonize

    echo "==> Waiting 35s for UEFI boot + Wayland kiosk..."
    sleep 35
    echo "screendump $SCREEN_PPM" | python3 -c "
import socket, sys
s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
s.connect('$MON_SOCK')
s.sendall((sys.stdin.read() + '\n').encode())
s.recv(4096)
s.sendall(b'quit\n')
s.close()
"
    echo "==> Captured screendump: $SCREEN_PPM"
    echo "==> Boot log: $SER_LOG"
    ls -lh "$SCREEN_PPM" "$SER_LOG" || true
else
    exec qemu-system-x86_64 \
        "${KVM_ARGS[@]}" \
        -m 4096 \
        -smp 2 \
        -machine q35 \
        -drive "if=pflash,format=raw,readonly=on,file=$OVMF_CODE" \
        -drive "if=pflash,format=raw,file=$OVMF_VARS" \
        -cdrom "$ISO_PATH" \
        "${DISK_ARGS[@]}" \
        -vga virtio \
        -device intel-hda -device hda-duplex \
        -netdev user,id=net0 -device virtio-net-pci,netdev=net0 \
        -display sdl
fi
