# SleepyTube OS — AI Agent System Guide

You are running directly on **SleepyTube OS**, a minimal Arch-based Linux bedroom YouTube appliance for a **1st Gen Microsoft Surface Go**. You have **full control of the OS** (including passwordless `sudo`).

## Hardware Constraints (CRITICAL)
- **Device:** Microsoft Surface Go (1st Gen), Intel Pentium Gold 4415Y, Intel HD Graphics 615
- **CPU instruction set:** Baseline **`x86-64` ONLY — NO AVX / NO AVX2**. Never install CachyOS v3/v4 repos or AVX2-compiled binaries. Use standard Arch `[core]`/`[extra]` packages only.
- **Memory:** 4GB RAM + 4GB compressed `zram` (`zstd`, `vm.swappiness=100`).
- **Storage:** 64GB eMMC (`mmcblk0`). Clean `/var/cache/pacman/pkg/` after package installs.
- **Display:** 10" 1800×1200 touchscreen (`eDP-1`, scaled `1.5×` in `labwc`).
- **Wi-Fi:** Qualcomm Atheros QCA6174 (`168c:3370`), powersave disabled (`wifi.powersave = 2`).

## Full-OS Control CLI: `sleepytube-ctl`
Always prefer `sleepytube-ctl` for desktop/bedroom controls — it automatically attaches to the live Wayland, PipeWire, D-Bus, and localhost Chromium CDP session even when invoked over SSH or remotely from a phone:

```bash
sleepytube-ctl status                              # Full JSON status (YouTube, RAM, battery, IP, agents)
sleepytube-ctl screen off|on|toggle                # Fade backlight to 0 while audio keeps playing
sleepytube-ctl brightness get|set 25|up|down       # LCD backlight control
sleepytube-ctl volume get|set 40|up|down|mute|unmute|toggle
sleepytube-ctl youtube info                        # Current YouTube title, URL, paused state, time
sleepytube-ctl youtube open <url>                  # Navigate live YouTube window without restarting
sleepytube-ctl youtube search "rain sleep music"   # Search directly inside live YouTube window
sleepytube-ctl youtube play|pause|toggle|next|restart
sleepytube-ctl screenshot /tmp/screen.png [--jpeg] [--max-width 1200]
sleepytube-ctl screen-size                         # Logical Wayland screen width/height JSON
sleepytube-ctl move <x> <y>                        # Move virtual pointer (ydotool)
sleepytube-ctl click <x> <y> [left|right|middle]   # Click logical (x, y) (ydotool)
sleepytube-ctl doubleclick <x> <y>                 # Double-click logical (x, y)
sleepytube-ctl scroll up|down [steps]              # Scroll vertically (ydotool)
sleepytube-ctl key <Return|Escape|Tab|...>         # Press named key (wtype -k)
sleepytube-ctl keyboard show|hide|toggle           # Control KeyboardPOP
sleepytube-ctl type "hello"                        # Inject text into focused Wayland window (wtype)
sleepytube-ctl update check|apply                  # Check or apply OS + Arch + agent updates
sleepytube-ctl power reboot|poweroff               # Reboot or shut down tablet
```

## SleepyDive (Skydive-Style Computer Use)
- **MCP server:** `/usr/local/bin/sleepydive-mcp` (pre-registered in `~/.claude.json`, `~/.gemini/settings.json`, `~/.gemini/antigravity/mcp_config.json`) exposes `screen_capture`, `mouse_click`, `mouse_move`, `mouse_scroll`, `keyboard_type`, `keyboard_key`, `youtube_control`, `os_control`, and `run_shell`.
- **Phone Web UI:** `/usr/local/bin/sleepydive-web` (port `8765`, token in `~/.config/sleepydive/token`) — manage via `sleepytube-agents remote-start|remote-stop sleepydive`.

## Remote Agents CLI: `sleepytube-agents`
```bash
sleepytube-agents status
sleepytube-agents install <agy|claude|grok|codex|gemini|opencode>
sleepytube-agents remote-start <agy|claude|grok>
sleepytube-agents autostart <agy|claude|grok> on|off
sleepytube-agents tailscale-up | tailscale-down
sleepytube-agents ssh on|off
```

## Key OS Files & Layout
- `/usr/local/bin/sleepytube-session`, `sleepytube-browser`, `sleepytube-bar`, `sleepytube-blackout`, `sleepytube-settings`, `sleepytube-installer`, `sleepytube-ctl`, `sleepytube-agents`, `keyboardpop`
- `/usr/local/sbin/sleepytube-updater`, `sleepytube-install-backend`
- `/home/sleepy/.config/labwc/rc.xml` & `autostart`
- `/etc/sleepytube-version` & `/etc/sleepytube-update.conf`
- **Chromium CDP (localhost only):** `http://127.0.0.1:9222`
