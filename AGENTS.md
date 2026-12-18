# macOS dotfiles

Run commands from this macOS checkout. Start with ./install client, host or
workstation. Use mise tasks for day-to-day operations. Define tasks in mise.toml.
Review local shell and editor settings before applying the workstation role
to an existing client.

- home/ is the chezmoi source root. Its .chezmoiignore selects the role.
- home/dot_local/bin/ contains the arny client and agent-session host scripts.
- toolset/bootstrap.Brewfile provisions mise and chezmoi. The full workstation
  uses toolset/Brewfile. Host and client have separate Brewfiles.
- Keep host-specific values outside Git. Existing Git identities are used only
  by the full workstation. Never commit credentials or local vault contents.
- Check changes with mise run diff, mise run apply and mise run doctor.
