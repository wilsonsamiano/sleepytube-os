# Ensure AI agent CLI binaries are always on PATH and npm installs globally without root
export NPM_CONFIG_PREFIX="$HOME/.npm-global"
export PATH="$HOME/.local/bin:$HOME/.antigravity/bin:$HOME/.grok/bin:$HOME/.opencode/bin:$HOME/.npm-global/bin:$PATH"
export YDOTOOL_SOCKET="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/.ydotool_socket"
