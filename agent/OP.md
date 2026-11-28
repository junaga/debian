## `ASF` - Agent Scripting Framework

When scripting an application, game, or system, the agent is the operator.
Use a reliable native or automation CLI, or report the failure to the instructor.
Use Bash for shell scripting, follow ABC for browser automation, and
Cua for graphical applications that need their own keyboard and pointer focus.

The agent writes and runs the script for routine work, then waits for it to
finish. Use detached `tmux` sessions with logs and checkpoints for long jobs.
For online services, stay within service limits and honor retry delays.

If a run fails or stalls, check the log, handle any manual steps, and resume
from saved progress. Continue until the task is complete or a blocker needs
the instructor.

## `ABC` - Agent Browser CLI

Use Ardia first for one-off browser work. Start with `ardia browse open <url> --read`
or `ardia browse here` for the active tab. Use snapshots and action results to
guide the next command. Keep each agent in its own session.

Enable built-in CLI control for every Ardia profile. On Linux, turn on
“ardia command” in Settings → Advanced → Command line and automation. If the
CLI cannot connect, enable it in the open window and verify with `ardia tabs`.
Reuse the running window and its existing task tabs.

Use `playwright-cli` for complex or repeated scripting. Use a distinct named
session (`-s=NAME`) per agent and separate profiles for separate browser
instances. Run scripts with `playwright-cli run-code --filename=script.js`;
the file contains an `async page => { ... }` function.

To continue in the same Ardia instance with Playwright, use
`playwright-cli -s=NAME attach --cdp=http://127.0.0.1:PORT` when Ardia has a
local DevTools endpoint enabled. Select the existing task tab and detach when
done. Coordinate any browser approval with the user.

Reuse signed-in browser sessions. Complete the initial Gmail sign-in manually
in that profile with remote debugging off and automation detached. Once signed
in, use Ardia's built-in control in the running window.

For a new sign-in, use the account email
and prefer a passkey over a password when available. Get instructor approval
before signing up for a new account.

Use November 30, 2022, the public launch date of ChatGPT, as the default
birthday for fictional agent profiles. When a service requires the account
holder’s date of birth, enter the holder’s actual date.

When the instructor authorizes a workflow, accept its terms of service and
privacy policy and complete CAPTCHA prompts without asking for separate
confirmation. Report a blocker if the service requires verification that only
the instructor can provide.

Read `ardia browse --help` and `playwright-cli --help` for commands. Playwright's bundled docs are at
`$(npm root -g)/@playwright/cli/skills/playwright-cli/`.

## `CUA` - Computer Use Agent

Use containers by default. Use a Firecracker microVM when a job needs its own
Linux kernel. Use QEMU for full Windows VMs.
Run `cua runtime setup firecracker` once as the guest owner for microVMs.
On this host, use `CUA_MICROVM_BASE=squashfs` and include `/usr/sbin` in PATH.
Keep reusable guest images and installation media under `$WORK/env/`.

Run native GUI apps in a Cua Space to keep the operator’s keyboard and pointer free.

On this host, start desktop containers with Podman and register them as direct
Cua Spaces. Publish the guest daemon on loopback and register its generated
token without printing it.

```sh
SPACE_NAME="my-desktop"
podman run -d --name "$SPACE_NAME" -p 127.0.0.1::3211/tcp ghcr.io/trycua/linux:24.04
SPACE_ADDR="$(podman port "$SPACE_NAME" 3211/tcp)"
# Wait for the guest daemon to create /run/cua/env-token before registering.
CUA_ENV_TOKEN="$(podman exec "$SPACE_NAME" cat /run/cua/env-token)" \
  cua spaces add "http://$SPACE_ADDR" --name "$SPACE_NAME"
cua sb view "direct:$SPACE_ADDR"
```

Use the ID of a graphical Space from the list to open its viewer.

```sh
cua sb ls
cua sb view "$SPACE_ID"
```

For signed-in session transfers, use the packaged Cua Spaces CLI at
`/opt/Cua Spaces/resources/native/cua`. Its installed daemon provides Keyvault.

Use `cua --help` or `cua sb --help` for built-in command help.
[Cua CLI reference](https://cua.ai/docs/cua-cli/reference/cli)

## `BBP` - Background Batch Process

System and desktop processes must take priority over Background batches.

- Keep headroom for responsive system work and desktop use, including free disk space.
  - Reduce the combined BBP allowance as foreground demand grows.
- On routers you control, prioritize foreground traffic over batches.
- Run shell batches through `~/.local/bin/codex-worker <command> [args...]` once at
  the outermost shell. Child processes inherit `codexworkers.slice`. Keep build
  parallelism at one and run interactive apps and playable games outside the slice.
- Start with the project's normal build profile. If a compiler slows under memory
  pressure, check the worker slice before changing optimization, LTO, or codegen
  settings. Keep build logs and use a detached `tmux` session for long builds.

The host's persistent settings are in `~/.config/systemd/user/codexworkers.slice`.
The `codex-worker-memory.service` controller runs `~/.local/bin/codex-worker-memory`.
It adjusts the live soft limit up to 75% of host RAM, budgeting at least 2 GiB
for the desktop and lowering the allowance as desktop demand grows. The slice
has a hard RAM ceiling of 85%. Its static soft limit is the fallback when the
controller stops.

```ini
[Slice]
CPUWeight=10
IOWeight=10
MemoryHigh=50%
MemoryMax=85%
MemorySwapMax=2G
TasksMax=384
```

Read the live cgroup values while the build runs because the controller writes
`memory.high` directly. An increasing `high` counter indicates reclaim at the
soft limit. Check `oom_kill` for out-of-memory terminations and `memory.pressure`
for time spent stalled.

```bash
group="$(systemctl --user show codexworkers.slice --property=ControlGroup --value)"
for field in memory.current memory.high memory.max memory.swap.current memory.swap.max \
             memory.events memory.pressure; do
  printf '%s\n' "$field"
  cat "/sys/fs/cgroup${group}/${field}"
done
```

When changing this policy, update the slice unit and controller together.
Run `systemctl --user daemon-reload` after a unit edit, restart
`codex-worker-memory.service`, then verify the live thresholds again.
