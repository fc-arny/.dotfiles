#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
unset XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME XDG_CACHE_HOME CHEZMOI_CONFIG_FILE
for profile in client host workstation; do
  (
    export HOME="$tmp/$profile" DOTFILES_PROFILE="$profile"
    mkdir "$HOME"
    chezmoi init --source "$root" --config "$HOME/.config/chezmoi/chezmoi.toml"
    chezmoi apply
    chezmoi verify
    if [[ $profile == host ]]; then
      test ! -e "$HOME/.local/bin/arny"
      test -x "$HOME/.local/bin/agent-session"
    else
      test -x "$HOME/.local/bin/arny"
      test ! -e "$HOME/.local/bin/agent-session"
    fi
    if [[ $profile == workstation ]]; then
      test -L "$HOME/.zshrc"
    else
      test ! -e "$HOME/.zshrc"
      test ! -e "$HOME/.gitconfig"
    fi
    echo "$profile OK"
  )
done
export HOME="$tmp/host"
client="$tmp/client/.local/bin/arny"
host="$HOME/.local/bin/agent-session"
export ARNY_HOST=example.invalid
unset ARNY_VAULT
mkdir -p "$HOME/AgentWorkspace" "$HOME/Development/personal/demo" "$HOME/Worktrees/demo/task"
touch "$HOME/Worktrees/demo/task/.git"
for program in ssh mise tmux opencode claude codex; do
  cat > "$HOME/.local/bin/$program" <<'STUB'
#!/bin/bash
case "${0##*/}" in
  mise) echo "$HOME/.local" ;;
  opencode) printf '%s\n' deepseek/example zai/glm-demo moonshotai/kimi-demo ;;
  *) echo "$*" ;;
esac
STUB
  chmod +x "$HOME/.local/bin/$program"
done
export PATH="$HOME/.local/bin:$PATH"
reject() { if "$@" >/dev/null 2>&1; then echo "Unexpected success: $*" >&2; exit 1; fi; }
[[ $("$client") == '-a example.invalid' ]] || { echo "Check failed at line $LINENO" >&2; exit 1; }
[[ $("$client" codex demo) == '-a -t example.invalid exec ~/.local/bin/agent-session codex demo' ]] || { echo "Check failed at line $LINENO" >&2; exit 1; }
reject "$client" codex 'a;id'
reject "$client" status extra
reject "$host" claude vault
reject "$host" claude ../outside
reject "$host" codex Worktrees/../task
reject "$host" glm workspace deepseek/example
[[ $("$host" projects) == 'Worktrees/demo/task' ]] || { echo "Check failed at line $LINENO" >&2; exit 1; }
[[ $("$host" claude Development/personal/demo) == *'/Development/personal/demo '* ]] || { echo "Check failed at line $LINENO" >&2; exit 1; }
[[ $("$host" codex Worktrees/demo/task) == *'/Worktrees/demo/task '* ]] || { echo "Check failed at line $LINENO" >&2; exit 1; }
for model in deepseek/example zai/glm-demo moonshotai/kimi-demo; do
  case $model in deepseek/*) agent=deepseek;; zai/*) agent=glm;; *) agent=kimi;; esac
  [[ $("$host" "$agent" workspace "$model") == *"opencode mini --model $model" ]] || { echo "Check failed at line $LINENO" >&2; exit 1; }
done
echo "Routing OK"
