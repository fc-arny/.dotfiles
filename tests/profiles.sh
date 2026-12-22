#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
unset XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME XDG_CACHE_HOME CHEZMOI_CONFIG_FILE
for profile in client workstation; do
  (
    export HOME="$tmp/$profile" DOTFILES_PROFILE="$profile"
    mkdir "$HOME"
    chezmoi init --source "$root" --config "$HOME/.config/chezmoi/chezmoi.toml"
    chezmoi apply
    chezmoi verify
    grep -q "ARNY_MODE=client" "$HOME/.local/bin/arny"
    test ! -e "$HOME/.hermes"
    test ! -e "$HOME/AgentWorkspace"
    test ! -e "$HOME/.local/bin/agent-session"
    if [[ $profile == workstation ]]; then
      test -L "$HOME/.zshrc"
    else
      test ! -e "$HOME/.zshrc"
      test ! -e "$HOME/.gitconfig"
    fi
    test -x "$HOME/.local/bin/arny"
    mkdir -p "$HOME/.local/lib/arny"
    printf '%s\n' '#!/bin/bash' 'echo "$ARNY_MODE $1 $2"' > "$HOME/.local/lib/arny/arny"
    chmod +x "$HOME/.local/lib/arny/arny"
    mode=client
    [[ $("$HOME/.local/bin/arny" task list) == "$mode task list" ]]
    echo "$profile OK"
  )
done

if HOME="$tmp" bash ./install host >"$tmp/error" 2>&1; then exit 1; fi
grep -q 'Unknown profile' "$tmp/error"
printf 'sourceDir = "%s"\n[data]\nprofile = "host"\n' "$root" > "$tmp/old.toml"
if HOME="$tmp" chezmoi --config "$tmp/old.toml" apply >"$tmp/error" 2>&1; then exit 1; fi
grep -q 'Unsupported client profile' "$tmp/error"
test ! -e "$tmp/.local/bin/arny"
