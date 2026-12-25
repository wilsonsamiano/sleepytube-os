# SleepyTube OS (Surface Go 1st Gen Edition)

A lightweight, custom Arch-based Linux bedroom appliance built specifically for the **1st Gen Microsoft Surface Go** (`Pentium Gold 4415Y`, `Intel HD Graphics 615`, `4GB RAM`, `64GB eMMC`, `QCA6174 Wi-Fi`, `1800×1200` 10" touchscreen).

## What's Included
- **Official YouTube Premium ready**: Boots straight into YouTube via Chromium Wayland app mode with `intel-media-driver` VA-API hardware decoding and `--password-store=basic` (no keyring popups). Always up to date from YouTube's servers.
- **One-Tap Blackout / Screen Off**: Tap **`🌙 Screen Off`** in the top bar (or short-press the **Power button**) to smoothly turn the LCD backlight completely off while YouTube audio continues playing uninterrupted. **Double-tap anywhere** (or press Power again) to wake.
- **Surface Go 1st Gen tuning**:
  - Uses baseline `x86_64` Arch `[core]` and `[extra]` repos only (**no AVX/AVX2 CachyOS binaries**).
  - Upstream `linux-firmware-atheros` with QCA6174 (`168c:3370`) board calibration and NetworkManager Wi-Fi powersave disabled (`wifi.powersave = 2`) for reliable overnight streaming.
  - 4GB compressed zram (`zstd`, `vm.swappiness=100`), `noatime,commit=60` ext4 mount options, and 50MB journald cap.
  - Automatic `1.5×` scaling on `eDP-1` and **KeyboardPOP** (`Omarchy-KeyboardPOP`) built for baseline `x86-64` — with key popups, swipe typing, smart suggestions, auto-popup on tapped text fields, and a top-bar `⌨` toggle.
  - Short Power press = Screen Off; Long Power hold = Power Off; Lid close = ignored.
- **Live USB + One-Click eMMC Installer:** Test live first, connect to Wi-Fi, sign into YouTube Premium, then tap **`⬇ Install to Surface Go`** to wipe the 64GB eMMC and optionally keep your Wi-Fi and YouTube login.
- **Automatic Update Checks & One-Tap Updater:** Once installed to eMMC, a background timer checks every 12 hours for new SleepyTube OS releases (including **KeyboardPOP**) and baseline Arch `x86-64` package updates without interrupting playback. When updates are ready, an **`⬆ Update`** pill appears in the top bar — tap it (or **Settings → System → Update Now**) to install safely, clean the package cache, and reboot when ready. Supports **Alpha / Prereleases** (default) or **Stable only**.

---

## 1. Build the ISO
On your Arch/CachyOS host:

```bash
cd /home/wilsonsamiano/Documents/sleepytube-os
sudo ./build.sh
```

`build.sh` automatically installs `archiso` if missing, verifies there are no CachyOS AVX2 repos in `archiso-profile/pacman.conf`, builds the bootable UEFI ISO into `out/sleepytube-os-*.iso`, and prints its SHA256 checksum.

## 2. Test in QEMU (Optional)
```bash
./test-vm.sh
```

Boots the ISO in UEFI mode with 4GB RAM and a sparse 64GB virtual disk so you can test both the live desktop and the installer.

For an automated headless boot check:
```bash
./test-vm.sh --headless-check
```

## 3. Flash to a USB Drive
Find your USB drive (e.g. `/dev/sdX`) with `lsblk`, then write the ISO (**double-check the target device!**):

```bash
sudo dd bs=4M if=out/sleepytube-os-*.iso of=/dev/sdX conv=fsync oflag=direct status=progress
```

(Balena Etcher in raw/ISO mode also works.)

## 4. Disable Secure Boot on Surface Go (1st Gen)
1. Shut down the Surface Go completely.
2. Hold **Volume Up** and press **Power** once. Release Volume Up when the Surface UEFI screen appears.
3. Go to **Security** → **Change configuration** → select **None** (disables Secure Boot).
4. Go to **Boot configuration**, ensure **USB Storage** is enabled and dragged above Internal Storage (or swipe left on USB Storage to boot immediately).
5. Plug in your SleepyTube OS USB drive and **Exit → Restart now**.

## 5. Live Test & Install to the 64GB eMMC
1. On first boot without Wi-Fi, **Settings → Wi-Fi** opens automatically. Tap your network and use the on-screen keyboard (`⌨ Keyboard`) to connect.
2. Sign into your **YouTube Premium** account inside YouTube.
3. Test **Screen Off** (`🌙 Screen Off` or short-press Power), then **double-tap anywhere** to wake.
4. Tap **`⬇ Install to Surface Go`** in the top bar:
   - Confirm the target is `/dev/mmcblk0` (~58.2 GB eMMC).
   - Leave **"Keep my Wi-Fi & YouTube Premium login"** checked.
   - Tap **Erase Disk & Install SleepyTube OS**.
5. When finished, tap **Reboot Now (Remove USB)** and unplug the USB drive.

## Controls Quick Reference
| Action | Control |
|---|---|
| Screen Off / Wake | Top bar **`🌙 Screen Off`** or short-press **Power** |
| Wake from Screen Off | **Double-tap** screen, short-press **Power**, or `Esc`/`Space` |
| Power Off tablet | Hold **Power** or **Settings → System → Power Off** |
| Volume | Hardware Volume buttons, top bar **`🔊− / +`**, or Settings |
| Brightness | Top bar **`☀− / +`** or Settings |
| On-Screen Keyboard | Top bar **`⌨`** (**KeyboardPOP** — also auto-pops on tapped text fields) |
| Wi-Fi / Bluetooth / Restart YouTube | Top bar **`⚙`** |
| Emergency Terminal (with keyboard) | `Super + Enter` (`foot`) |

## AI Agent Remote Control (Full OS Control from Your Phone)
Open **Settings → AI Agents** (or run `sleepytube-agents` / `sleepytube-ctl`) to give AI agents full control of your Surface Go — including passwordless `sudo`, live Wayland control, screenshots, and direct localhost YouTube playback control:

- **Google Antigravity (`agy`)**: One-tap Install, Sign In, and Start Remote Control daemon (connect from **Antigravity Mobile**).
- **Claude Code (`claude`)**: One-tap Install, Sign In, and Start `claude remote-control` in a persistent `tmux` session (connect from **Claude Mobile → Code**).
- **Grok (`grok`)**: One-tap Install, Sign In, and persistent `tmux` workspace ready for SSH/Tailscale or companion bridges.
- **Other AI Agents**: One-tap Install & Launch for **OpenAI Codex CLI**, **Gemini CLI**, and **OpenCode** (plus a local terminal button for any custom agent).
- **Tailscale & SSH**: Connect to your tailnet or toggle SSH on/off right from the touch UI (`tailscaled` is pre-enabled; `sshd` stays off until you toggle it on).
- **SleepyDive (Skydive-style live voice + screen control):** Open the tokenized phone dashboard (`http://<tailscale-or-lan-ip>:8765/?token=...`, shown in **Settings → AI Agents**) to view the live Surface Go screen, tap anywhere to click via `ydotool`, trigger bedroom buttons, and speak/type commands directly to your own **Claude Code**, **Antigravity**, **Grok**, **Gemini CLI**, **Codex**, or **OpenCode** subscription (uses your phone's mic via Web Speech API — zero local Whisper CPU load).
- **Pre-registered Computer-Use MCP (`sleepydive-mcp`):** Auto-configured for Claude, Gemini CLI, and Antigravity with `screen_capture`, `mouse_click`, `mouse_move`, `mouse_scroll`, `keyboard_type`, `keyboard_key`, `youtube_control`, `os_control`, and `run_shell`.
- **Unified One-Tap Updates:** **Settings → System → Update Now** updates Arch packages, syncs newly added OS packages from `packages.x86_64`, updates SleepyTube OS + KeyboardPOP, and updates all installed AI agent CLIs.
- **Auto-loaded Agent Context**: Ships `~/AGENTS.md`, `~/CLAUDE.md`, and `~/.gemini/GEMINI.md` so every agent immediately knows the Surface Go hardware limits (no AVX/AVX2) and every `sleepytube-ctl` command.

```bash
sleepytube-ctl status
sleepytube-ctl youtube search "rain sleep music"
sleepytube-ctl screen off
sleepytube-ctl volume set 35
sleepytube-ctl screenshot /tmp/screen.png
```

## Updating KeyboardPOP
To pull the latest [Omarchy-KeyboardPOP](https://github.com/wilsonsamiano/Omarchy-KeyboardPOP), rebuild it for baseline `x86-64`, verify there are no AVX/AVX2 instructions, and update the ISO rootfs:

```bash
cd /home/wilsonsamiano/Documents/sleepytube-os
./build-keyboardpop.sh
sudo ./build.sh
```
