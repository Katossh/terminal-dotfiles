# Utils & alternatives
if type hub > /dev/null; then
  alias git='hub'
fi

alias info='info --vi-keys'
alias zed='zeditor'
alias ff='fastfetch'
alias neofetch='fastfetch'

# Run the OpenCode sandbox from the current project directory.
# Override OPENCODE_SANDBOX_SCRIPT if the Docker repository lives elsewhere.
oc() {
  local launcher="${OPENCODE_SANDBOX_SCRIPT:-$HOME/Projects/Docker/scripts/opencode-sandbox.sh}"

  if [[ ! -x "$launcher" ]]; then
    print -u2 "oc: sandbox launcher not found or not executable: $launcher"
    print -u2 "Set OPENCODE_SANDBOX_SCRIPT to its actual path."
    return 127
  fi

  "$launcher" "$@"
}

# GNU objdump supports these flags; Apple's objdump does not.
if [[ "$OSTYPE" == linux* ]] && command -v objdump >/dev/null 2>&1; then
  alias objdump='objdump --disassembler-color=extended --visualize-jumps=extended-color'
fi
alias rm="rm -i"
alias sl='ls'

# Linux system diagnostics.
if [[ "$OSTYPE" == linux* ]]; then
  alias jerr='journalctl -p err -b'
  alias ports='ss -tulpen'
  alias mem='free -h'
  alias myip='ip -brief address'
fi

# Control the DeepCool AK620 Digital display daemon managed by Home Manager.
# This is a systemd user unit; it does not require sudo.
temp() {
  local unit="deepcool-digital-linux.service"

  if (( $# == 0 )) || [[ "$1" == -h || "$1" == --help || "$1" == help ]]; then
    print -- "Usage: temp {on|off|status|restart}"
    return 0
  fi

  if (( $# != 1 )); then
    print -u2 -- "temp: expected exactly one action"
    print -u2 -- "Usage: temp {on|off|status|restart}"
    return 2
  fi

  if ! command -v systemctl >/dev/null 2>&1; then
    print -u2 -- "temp: systemctl is unavailable; this command requires Linux with systemd."
    return 127
  fi

  case "$1" in
    on)
      systemctl --user start "$unit"
      ;;
    off)
      systemctl --user stop "$unit"
      ;;
    status)
      systemctl --user --no-pager status "$unit"
      ;;
    restart)
      systemctl --user restart "$unit"
      ;;
    *)
      print -u2 -- "temp: unknown action '$1'"
      print -u2 -- "Usage: temp {on|off|status|restart}"
      return 2
      ;;
  esac
}

preview() {
  while true; do
    local file
    file=$(fzf --preview 'bat --color "always" {}' \
               --bind 'ctrl-j:preview-down,ctrl-k:preview-up')
    if [[ -n $file ]]; then
      nvim "$file"
    else
      break
    fi
  done
}
