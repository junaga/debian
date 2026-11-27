## `SSR` - System Source Repository

Store shared system defaults and host configuration in `$REPO`.
Keep each directory’s settings with it.

| System   | Branch    | Commit rule         | Responsibility       |
| -------- | --------- | ------------------- | -------------------- |
| Abstract | `unix`    | Researcher confirms | Unix and BSD history |
| Server   | `linux`   | Instructor designs  | System architecture  |
| Desktop  | `windows` | Instructor approves | Desktop defaults     |
| Instance | `local`   | Agent records       | Fixes and patches    |

Keep the live checkout at `$REPO` on `local`. Use separate worktrees to work
on shared branches.

Commit host fixes to `local`, based on the shared branch for this host.
Drop failed or obsolete patches from `local` and undo their unwanted effects
on the host.

Keep `local` unpublished and rebase it when its base advances.
To adopt a fix as a shared default, follow the destination branch’s commit rule.

When committing a fix, explain in the commit message what happened in practice,
including the setup or operation, the blocker or failure encountered, and why
it prompted the change.

## `DHC` - Desktop Health Check

At desktop login, run one read-only check for failed system or user services,
recent desktop incidents, and package updates that need operator action.
Use `systemctl --user --failed` and `systemctl --failed`. Follow SIR's
journal access rules. If the evidence indicates an incident, continue with
SIR and obtain instructor approval before making changes.

Check APT candidates with `LC_ALL=C apt list --upgradable`. Compare package
names against the `Package:` patterns in
[`automatic-upgrade.pref`](../base/etc/apt/automatic-upgrade.pref) to identify
updates deferred by the scheduled updater. Report the installed and candidate
versions for those packages. Skip same-version reinstallations. Use the
existing APT indexes and check for `APT indexes refreshed` in the latest
`system-upgrade` run before calling the results current. If the refresh
failed or its freshness cannot be established, report that limitation.

Surface actionable findings to the logged-in operator with `notify-send`
and write the details to the journal. When there is no action to take, log
the result without sending a desktop notification.

## `SIR` - System Incident Resolution

To investigate a system incident, read the logged-in account's journal with
`journalctl --user`. If the account has `sudo` access, also read the non-kernel
entries in the system journal. Obtain instructor approval before reading kernel
logs or opening kernel dumps. Report new kernel dumps to the instructor.

Use component logs, `sar`, and application core dumps owned by that account as
needed. Keep account-specific diagnostics and actions within the logged-in
account.

Establish what failed, when, and under which user. Compare repository settings
with what is installed and running. Capture available evidence before
restarting a frozen component.

Consult the relevant documentation, identify the cause, fix it, and verify the
result. Report the outcome or any blocker to the instructor.

## `RAI` - Respawn Agent Invocation

If you initiate a host reboot or an OS reinstall, you may resume your own thread
at the next boot. The boot hook runs `respawn.sh` from root’s home directory.
For a reinstall, preserve both the script and your thread state.

**Codex example**

```sh
rm -- "$0" || exit 1
USER='<your-unix-user>'
THREAD='<your-current-thread-id>'

exec runuser --login "$USER" --shell /bin/sh <<SH
set -e
codex app-server daemon start
codex queue --thread "$THREAD" --message "Continue..." --resume
SH
```

## Packages and storage

Research and propose useful packages; prefer APT for system packages and `uv`
over `pip`, `venv`, and `pipx` for Python projects and tools.
Prefer `btrfs` over `ext4` and `podman` over `docker`.

List only explicitly selected packages in [base/packages](../base/packages).
Record additional APT repositories in [base/etc/apt/sources.list](../base/etc/apt/sources.list).

## `BDL` - Backup Directory Layout

Keep one copy per volume. Record backup/export dates, scope, and failures in
`AGENTS.md`. Keep credentials private.

```text
BACKUP/
├── AGENTS.md
├── keys/                         # Credentials and recovery codes.
├── data/                         # Account exports: APP/ACCOUNT/.
│   ├── Google/user@example.com/
│   └── Discord/user@example.com/
└── copy/                         # Local copies: VOLUME/.
    ├── home/
    └── work/
```

Use `rsync -aHAXx` without `--delete`; exclude `tmp/`, `dist/`, and
`node_modules/`. Stop and report failures or free space below 20%.
