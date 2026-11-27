# Desktop background workers

Run the installer as the desktop user from the live system source checkout.
It requires a running systemd user manager, cgroup v2, and Python 3.

```sh
"$REPO/base/bbp/install.sh"
```

The installer places the wrapper and memory controller in `~/.local/bin`,
installs the slice and service in the systemd user configuration, and starts
the controller. The controller adjusts the worker slice’s soft memory limit
as available RAM changes. The slice starts with a 3 GiB soft limit.

To restore the account’s Codex worker policy, add the following section to
`~/.codex/AGENTS.md`. Use one real executable as the first argument, for example
`~/.local/bin/codex-worker bash -c "make"`.

## Desktop-first worker policy

Run each fork’s local work through `~/.local/bin/codex-worker` once at the
outermost shell. Child processes inherit the shared BBP slice. Forks can run
concurrently and yield to the desktop. Keep internal build parallelism at one.
Leave interactive apps and the playable game outside the slice. Follow the
BBP instructions in `$REPO/agent/OP.md`.
