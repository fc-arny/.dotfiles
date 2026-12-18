# 🟣 Dotfiles

macOS profiles managed with chezmoi, mise and Homebrew.

## Installation

Clone this repository to ~/.dotfiles and run one command from that folder.
On a fresh Mac you can copy the repository over SSH before Git is installed.
The installer checks for Apple developer tools before using Git or Homebrew.
If prompted, confirm installation on the target Mac (Screen Sharing works),
wait for it to finish, then press Return in the terminal. For piped input,
rerun the same bootstrap command after installation.

The installer provisions Homebrew, chezmoi and mise. Run ./install without
arguments for an interactive profile prompt.

| Command | Profile |
| --- | --- |
| `./install client` | MacBook with Obsidian, Dashlane and the arny client |
| `./install host` | Agent host with Node 24 via mise, Git, tmux, ripgrep, Codex, Claude Code, OpenCode and Obsidian |
| `./install workstation` | Full legacy Brewfile, shell, Git identities, tmux, bat, VS Code and arny |

On a new client, sign in to the Mac App Store before installation. If the
store requires you to get [Dashlane](https://apps.apple.com/app/id517914548)
first, do so and rerun `./install client`. Sign in to Dashlane manually.
The installer skips Dashlane when /Applications/Dashlane.app exists.

The selected profile lives in ~/.config/chezmoi/chezmoi.toml under [data].
To switch, edit profile there, review `mise run diff`, then run `mise run update`.
Files and packages from the previous profile may remain. Back up existing
files before adopting workstation symlinks. For a fresh host use a separate
Git identity and keep SSH, credentials, MCP secrets and vault contents local.

```bash
mise tasks
mise run todo       # list outstanding tasks in the checkout
mise run diff       # preview managed files
mise run apply      # apply only files
mise run doctor     # verify files and package requirements
mise run update     # reconcile the selected role after git pull
mise run opencode   # standalone install on another profile
```

Add ~/.local/bin to your client PATH.

## WireGuard access from outside home

On a Mac allowed to use a personal VPN, run `mise run wg` from this checkout
after bootstrap. This optional task installs the WireGuard app via the Mac
App Store and the `wg` and `wg-quick` tools via Homebrew. Sign in to the App
Store first. If prompted to acquire the app, get [WireGuard](https://apps.apple.com/app/id1451685025)
there once and rerun the task. Check the CLI with `wg --version`.

The [Keenetic router](https://support.keenetic.com/titan/kn-1811/en/51599-wireguard-vpn-server.html)
runs the VPN server. The mini needs no WireGuard package. Create a separate
peer per device. Keep configuration files, private keys and QR codes outside
this repository. Import the Mac peer into WireGuard and approve the VPN
configuration. Use the app to manage that tunnel. Do not start a second
copy with `wg-quick`.

For split tunneling, set the client peer's `AllowedIPs` to the mini's reserved
LAN IPv4 address with a `/32` suffix. Restrict access on the router as well.
Use that same address as `HostName` for `arny.mini` in ~/.ssh/config because
`.local` discovery may fail across the VPN. Test from a mobile hotspot with
the tunnel active using `ssh arny.mini hostname`, then connect with `arny`.
Keep SSH and Screen Sharing ports closed to the public internet.

## Operations

See the [host runbook](docs/arny.md) for VPN recovery, optional packages,
worktrees, service setup and backup checks. Run `mise run test` before rollout.

## Remote sessions

Run `arny` to open an SSH shell. Keep the connection details in ~/.ssh/config on the client, before
any Host * defaults. Example for an account and local hostname named arny:

```sshconfig
Host arny.mini
  HostName arny.local
  User arny
```

1. Enable Remote Login on the host for your account. Set up a local SSH
   alias `arny.mini` on the client (or export ARNY_HOST with another alias).
   Compare the SSH fingerprint with `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`
   on the host before trusting it. Verify with `ssh arny.mini hostname`.
2. Run `arny codex` or `arny claude` and sign in on the host. Each
   uses a separate tmux session in ~/AgentWorkspace. With default tmux keys,
   detach with Ctrl+B then D and run the same command to return. Reboot ends
   these sessions. For another agent add its package and update both allowlists.
3. Only sync approved notes to the host. Set ARNY_VAULT in ~/.zshenv to
   the absolute path of a separate, approved notes folder before running
   `arny claude vault` or `arny codex vault`. A working directory does not
   restrict filesystem permissions. Use a separate account or sandbox for
   untrusted work. Never sync restricted content onto the agent host.
4. For a one-time summary, use `arny review < excerpt.txt` on the client.
   Only pipe approved plain text. SSH streams it to Claude Code on the host,
   which submits it to the configured model. Tools, MCP, slash commands and
   session persistence are disabled for this mode. Output goes to stdout.
   The script creates no document copy. OS buffers, logs and provider
   retention can still apply. Keep restricted material outside synced folders.

## Models and projects

Run `mise run update` in the updated checkout on both machines. The host
installs OpenCode through Homebrew. These shortcuts require OpenCode 2 with
`opencode mini --model`. Run `arny login` from the client once per provider
and choose DeepSeek, Z.AI (GLM), or Moonshot AI (Kimi). Select the matching
coding plan if applicable. Credentials belong on the host. A provider may
require a separately billed API account. Keep keys out of Git and arguments.

```bash
arny models              # OpenCode catalog for this host
arny deepseek            # numbered menu in ~/AgentWorkspace
arny glm backend         # existing ~/AgentWorkspace/backend
arny kimi docs           # existing ~/AgentWorkspace/docs
arny opencode            # full OpenCode interface
arny codex backend
arny claude docs
```

Use a subfolder name in ~/AgentWorkspace or a path printed by `arny projects`.
Use letters, digits, underscores, dots and hyphens in project names.
Reserve `workspace` for the workspace root and `vault` for approved notes.
To skip the menu, pass an exact ID from `arny models` after the directory,
for example `arny glm backend zai/glm-5.3` if listed. The three shortcuts
filter direct providers. Use `arny opencode backend provider/model` for
other integrations. Check the destination before sending any project data.
The catalog alone cannot verify billing or model access.

Repeat the same command and selection to attach to the same live tmux
session. Different models or projects start separate sessions. They share
the host user and filesystem. Use separate Git worktrees under AgentWorkspace
for concurrent edits to the same repository. The launcher does not send
one task to multiple providers automatically.

## 👤 Git Profiles

Git is configured with two identities using `includeIf`:

| Context | Email | Name |
|---------|-------|------|
| **Default (personal)** | `arthur.shcheglov@gmail.com` | Arthur Shcheglov |
| **Work** (`~/Development/avito/`) | `arshcheglov@avito.ru` | Artur Scheglov |

Any repo cloned under `~/Development/avito/` automatically uses the work profile. Everything else uses the personal profile. Profiles are defined in `git/.gitconfig-personal` and `git/.gitconfig-work`.

## 🧰 How to Use Utilities

### Shell Aliases (`zsh/.aliases.zsh`)

| Alias | Command | Description |
|-------|---------|-------------|
| `cat` | `bat` | Syntax-highlighted file viewer |
| `vim` | `nvim` | Neovim as default editor |
| `rm` | `trash` | Safe delete (moves to Trash instead of permanent removal) |
| `ls` | `ls -al --color` | Colored detailed file listing |
| `gcob` | `git branch \| fzf \| xargs git checkout` | Fuzzy-find and checkout a git branch |
| `yless` | `jless --yaml` | Browse YAML files interactively |
| `cwd` | `pwd \| pbcopy` | Copy current working directory to clipboard |
| `dotfiles` | `cd ~/.dotfiles` | Jump to dotfiles directory |
| `..` / `...` | `cd ../` / `cd ../../` | Quick directory navigation |
| `vimrc` | Open `~/.config/nvim/init.vim` | Edit Neovim config |
| `dots` | `ls .*` | List hidden (dot) files |
| `update-antidote` | Rebundle plugins | Refresh Antidote zsh plugin cache |
| `md5`, `sha1`, `sha256`, `sha512` | `openssl <algo>` | Quick hash computation |

### PATH Utility (`bin/lib/env.bash`)

```bash
path                     # print all PATH entries, one per line
path check               # verify each PATH entry exists on disk
path has /opt/homebrew    # check if a specific path is in PATH
```

### Docker Helpers (`bin/lib/docker.bash`)

```bash
container <name>         # shell into a running container
containers               # list running containers
containers all           # list all containers (including stopped)

images                   # list Docker images (excluding <none>)
images all               # list all images
images clean             # remove dangling images and prune
images pull              # pull latest versions of all images

volume <path>            # mount a volume in an Alpine container for inspection
volumes                  # list named volumes
volumes all              # list all volumes
volumes clean            # remove anonymous (hash-named) volumes

truncate_docker_logs <id>  # clear logs for a container
```

### Git Aliases (`git/.gitconfig`)

**Everyday workflow:**

| Alias | Description |
|-------|-------------|
| `git st` | `status` |
| `git co <branch>` | `checkout` |
| `git br` | `branch` |
| `git ci` | `commit` |
| `git df` | `diff` |
| `git ds` | `diff --staged` |
| `git up` | `pull --rebase --autostash` |
| `git put` | `push origin HEAD` |
| `git pu` | `push --force-with-lease` |
| `git unstage` | `reset HEAD` |

**Log & history:**

| Alias | Description |
|-------|-------------|
| `git lg` | Pretty graph log with colors |
| `git lol` | Oneline graph log |
| `git lola` | Oneline graph log (all branches) |
| `git state` | Show remotes, status, stash, and latest release |

**Commit helpers:**

| Alias | Description |
|-------|-------------|
| `git commend` | Amend last commit (keep message) |
| `git progress <msg>` | Commit with auto-prefixed Jira ticket from branch name |
| `git issue` | Open current branch's Jira ticket in browser |
| `git nah` | Hard reset + clean + deinit submodules (nuclear option) |

**Stash shortcuts:**

| Alias | Description |
|-------|-------------|
| `git stsh` | Stash staged changes only |
| `git stst` | Stash with status |
| `git staash` | Stash including untracked files |
| `git staaash` | Stash everything including ignored files |

### Git Diff with Delta

Diffs are rendered via [delta](https://github.com/dandavies/delta) with side-by-side view, line numbers, and gruvbox-dark theme. This applies automatically to `git diff`, `git log -p`, `git show`, etc.

## 📦 What's Managed

| Directory | Contents |
|-----------|----------|
| `bat/` | bat configuration (theme, syntax mappings) |
| `bin/` | Shell utilities and libraries (added to PATH) |
| `git/` | `.gitconfig`, work/personal profiles, global `.gitignore` |
| `home/dot_local/bin/` | chezmoi scripts for the client (`arny`) and host (`agent-session`) |
| `tmux/` | tmux config (Ctrl+A prefix, mouse, 256-color) |
| `toolset/` | Homebrew Brewfile (formulae, casks, Mac App Store apps) |
| `vscode/` | VS Code settings and keybindings |
| `zsh/` | `.zshrc`, aliases, Antidote plugins, Powerlevel10k prompt |

## ➕ Adding a New Package

1. Edit the appropriate Brewfile in toolset/.
2. Add targets under home/ using chezmoi names. Scope them in home/.chezmoiignore.
3. Preview with `mise run diff`, then reconcile with `mise run update`.

## ✨ Articles

Inspired by @dreamsofautonomy.
- [Быстрый старт с Zsh и Powerlevel10k: двигаемся к терминалу мечты](https://habr.com/ru/articles/739376/)
- [Advanced Bash-Scripting Guide](https://tldp.org/LDP/abs/html/index.html)
- [Managing commit signature verification](https://docs.github.com/en/authentication/managing-commit-signature-verification)

## 📋 TODO
- Research https://www.youtube.com/watch?v=Z8BL8mdzWHI
- Research https://github.com/sobolevn/dotfiles/tree/master
