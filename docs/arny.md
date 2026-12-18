# Arny host runbook

## First start

Connect over a trusted LAN and compare the host key fingerprint on the host
before connecting. Register a separate SSH key per client and keep a local
recovery administrator. From a fresh Mac, install the Apple command line tools,
then clone the public repo over HTTPS and inspect the installer before use.

```bash
git clone https://github.com/fc-arny/.dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install host
eval "$(/opt/homebrew/bin/brew shellenv)"  # Apple silicon
mise trust
mise run doctor
mise run test
```

The installer can also request Apple tools if you copied the checkout first.
Run interactively as the target user. Confirm Homebrew prompts locally.
Review local changes and use git pull --ff-only before mise run update.
Keep local SSH configuration, passwords, recovery codes and VPN files out of Git.

## Remote access and recovery

Reserve the mini's LAN address on the router. Back up the router configuration.
Create one WireGuard peer per device, restrict forwarded traffic to SSH and
optionally Screen Sharing on the host, and check both IPv4 and IPv6 exposure.
Do not publish those services on the WAN. Use only approved clients. Avoid
forwarding corporate networks or routing general traffic through this tunnel.

From mobile data check the handshake, then run `ssh arny.mini hostname` and
`arny screen`. On supported Apple silicon Macs with Remote Login and macOS 26+
[FileVault can be unlocked over SSH](https://support.apple.com/en-ph/guide/security/sec8447f5049/web).
Enter the password interactively, wait for startup and reconnect. Verify with a
local fallback available before relying on remote recovery. SSH keys alone
cannot unlock the disk. User LaunchAgents require login. Check sleep and
power settings with `pmset -g custom`. After replacing a device, test the new
peer and SSH key first, then revoke the old peer and public key.

## Projects

```bash
# On the host, from a repository with at least one commit
cd ~/Development/personal/demo
mkdir -p ~/Worktrees/demo
git worktree add -b task ~/Worktrees/demo/task HEAD
# On the client
arny status
arny doctor
arny projects
arny codex Worktrees/demo/task
arny sessions
```

Use one worktree per concurrent change. Inspect git status and diffs before
publishing or removing any checkout. Worktrees share credentials and access.
A terminal disconnect preserves tmux jobs. A reboot ends them.

## Opt-in tools

| Task on the host | Follow-up |
|---|---|
| `mise run development` | Select Python via mise per project, use uv for environments and gh auth login for approved repos. Pin pnpm and Playwright in the project. |
| `mise run containers` | Start Colima, verify docker info and docker-compose version. Bind development services to loopback and forward ports over SSH. |
| `mise run monitoring` | Inspect memory and disk usage with btop and ncdu. Check ~/Library/Logs/Arny for service logs. |
| `mise run backup` | Configure restic with an independent encrypted destination and protected password. Test a restore into a fresh directory. |
| `mise run hermes` | Review the [official installer](https://hermesagent.com/docs/getting-started/installation), configure credentials interactively, then use `arny hermes`. |

Installing tools does not create a backup, authorize providers or enable
background services. Before scheduling work, test one disposable project,
provider costs and cancellation. Limit messaging to the verified owner.
Require review before publishing, deleting data or modifying infrastructure.
Keep work files and private vaults off the host. Never expose a whole home
directory to a task that needs only one project.

## Recovery notes for Apple silicon

If the official Hermes installer stalls downloading FFmpeg, stop it before
running `mise run hermes-uv`. This opt-in fallback uses a clean, pinned
Hermes v1.0.7 checkout, its frozen dependencies, Python 3.14 in an isolated
environment, the Telegram extra and Homebrew FFmpeg. It skips existing
installations. It does not configure a bot, providers, gateway or login
service. Review and update the pinned release before upgrading this path.

For interactive shells, add ~/.local/bin and /opt/homebrew/bin to PATH
and activate mise in ~/.zshrc. Choose the default tools on a new host with
`mise use -g node@24 python@3.13`. Keep project overrides in each repository.

On a new mini, start Colima once with `colima start --cpu 2 --memory 4 --disk 40 --vm-type vz`.
After testing, stop the idle VM and run `brew services start colima` for
user login startup. Check `docker context ls` and `docker info` afterwards.
If the context disappeared, create one for the local socket and select it:

```bash
docker context create arny-local --docker "host=unix://$HOME/.colima/default/docker.sock"
docker context use arny-local
docker run --rm hello-world
```

If only the standalone `docker-compose` command works, link the plugin once:

```bash
mkdir -p ~/.docker/cli-plugins
ln -s /opt/homebrew/bin/docker-compose ~/.docker/cli-plugins/docker-compose
docker compose version
```
