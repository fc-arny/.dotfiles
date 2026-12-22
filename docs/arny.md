# Arny client

Set an SSH alias in ~/.ssh/config and compare the host fingerprint through
a trusted channel. Use a separate key per device. Keep credentials outside Git.

```sshconfig
Host arny.mini
    HostName replace-with-private-address
    User replace-with-remote-user
    ForwardAgent no
```

Set ARNY_HOST for a different alias. Connect WireGuard when away from home.
Install the CLI with `mise run arny-install` and add ~/.local/bin to PATH.

```bash
arny status
arny project list
arny task list
arny host connect
```

Use the private IaaS runbook for recovery. An existing server profile must
remain on its previous checkout until the server migration is complete.
