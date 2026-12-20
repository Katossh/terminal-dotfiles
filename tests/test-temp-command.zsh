#!/usr/bin/env zsh
setopt errexit nounset

REPO_DIR="${0:A:h:h}"
SYSTEMCTL_LOG="$(mktemp)"
trap 'command rm -f -- "$SYSTEMCTL_LOG"' EXIT

# Stub systemctl so the helper can be tested without touching the real service.
systemctl() {
  print -r -- "$*" >> "$SYSTEMCTL_LOG"
}

source "$REPO_DIR/config/terminal/zsh/aliases.zsh"

assert_eq() {
  local label="$1"
  local expected="$2"
  local actual="$3"

  [[ "$actual" == "$expected" ]] || {
    print -u2 -- "not ok - $label (expected '$expected', got '$actual')"
    exit 1
  }
  print -- "ok - $label"
}

: > "$SYSTEMCTL_LOG"
temp on
assert_eq "on starts the Home Manager user service" "--user start deepcool-digital-linux.service" "$(cat "$SYSTEMCTL_LOG")"

: > "$SYSTEMCTL_LOG"
temp off
assert_eq "off stops the Home Manager user service" "--user stop deepcool-digital-linux.service" "$(cat "$SYSTEMCTL_LOG")"

: > "$SYSTEMCTL_LOG"
temp status
assert_eq "status inspects the user service without a pager" "--user --no-pager status deepcool-digital-linux.service" "$(cat "$SYSTEMCTL_LOG")"

: > "$SYSTEMCTL_LOG"
temp restart
assert_eq "restart restarts the user service" "--user restart deepcool-digital-linux.service" "$(cat "$SYSTEMCTL_LOG")"

setopt no_errexit
temp invalid >/dev/null 2>&1
status=$?
setopt errexit
assert_eq "unknown actions return usage error" "2" "$status"

print -- "DeepCool temp command tests passed"
