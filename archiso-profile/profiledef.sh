#!/usr/bin/env bash
# shellcheck disable=SC2034

iso_name="sleepytube-os"
iso_label="SLEEPYTUBE_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%y%m)"
iso_publisher="SleepyTube OS"
iso_application="SleepyTube OS for Surface Go (1st Gen)"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="arch"
buildmodes=('iso')
bootmodes=('uefi.systemd-boot')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '15' '-b' '1M')
bootstrap_tarball_compression=('zstd' '-c' '-T0' '--auto-threads=logical' '--long' '-19')
file_permissions=(
  ["/etc/sudoers.d"]="0:0:0750"
  ["/etc/sudoers.d/sleepytube"]="0:0:0440"
  ["/etc/polkit-1/rules.d"]="0:0:0750"
  ["/etc/polkit-1/rules.d/50-sleepytube-nm.rules"]="0:0:0644"
  ["/etc/profile.d/sleepytube-agents.sh"]="0:0:0644"
  ["/home/sleepy"]="1000:1000:0755"
  ["/home/sleepy/.bashrc"]="1000:1000:0644"
  ["/home/sleepy/AGENTS.md"]="1000:1000:0644"
  ["/home/sleepy/.claude.json"]="1000:1000:0644"
  ["/home/sleepy/.gemini"]="1000:1000:0755"
  ["/home/sleepy/.gemini/antigravity"]="1000:1000:0755"
  ["/home/sleepy/.config"]="1000:1000:0755"
  ["/home/sleepy/.config/labwc"]="1000:1000:0755"
  ["/home/sleepy/.config/labwc/rc.xml"]="1000:1000:0644"
  ["/home/sleepy/.config/labwc/autostart"]="1000:1000:0755"
  ["/home/sleepy/.config/labwc/themerc-override"]="1000:1000:0644"
  ["/home/sleepy/.config/foot"]="1000:1000:0755"
  ["/home/sleepy/.config/foot/foot.ini"]="1000:1000:0644"
  ["/usr/local/bin/sleepytube-session"]="0:0:0755"
  ["/usr/local/bin/sleepytube-browser"]="0:0:0755"
  ["/usr/local/bin/sleepytube-bar"]="0:0:0755"
  ["/usr/local/bin/sleepytube-blackout"]="0:0:0755"
  ["/usr/local/bin/sleepytube-settings"]="0:0:0755"
  ["/usr/local/bin/sleepytube-installer"]="0:0:0755"
  ["/usr/local/bin/sleepytube-ctl"]="0:0:0755"
  ["/usr/local/bin/sleepytube-agents"]="0:0:0755"
  ["/usr/local/bin/sleepydive-mcp"]="0:0:0755"
  ["/usr/local/bin/sleepydive-web"]="0:0:0755"
  ["/usr/local/bin/keyboardpop"]="0:0:0755"
  ["/usr/local/sbin/sleepytube-install-backend"]="0:0:0755"
  ["/usr/local/sbin/sleepytube-updater"]="0:0:0755"
)
