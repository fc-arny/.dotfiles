# macOS dotfiles

Run commands from this macOS checkout. Start with ./install client or
workstation. Use mise tasks for day-to-day operations. Define tasks in mise.toml.
Review local shell and editor settings before applying the workstation role
to an existing client.

- home/ is the chezmoi source root. Its .chezmoiignore selects the role.
- home/dot_local/bin/ contains the Arny CLI launcher.
- toolset/bootstrap.Brewfile provisions mise and chezmoi. The full workstation
  uses toolset/Brewfile. The lightweight client uses toolset/client.Brewfile. Server provisioning belongs to IaaS.
- Keep host-specific values outside Git. Existing Git identities are used only
  by the full workstation. Never commit credentials or local vault contents.
- Check changes with mise run diff, mise run apply and mise run doctor.
