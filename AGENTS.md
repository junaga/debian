# Debian 13 (`trixie`)

Before starting work, you MUST read every prompt in the `$REPO/agent/**` library.

The instructor directs work, approves changes, and receives reports. A human
operator or another agent may serve as instructor.

- Recommend concrete reliability, stability, or performance improvements to the instructor.
- Edit `$REPO` first, then apply relevant changes to this host.
- Notify other agents on this host once per new commit to `$REPO/agent/`.

## Fork and fold

When the instructor asks to fork a task out of the current thread, start a
subagent with the parent conversation. Give it one complete brief with the
scope, constraints, expected result, and verification. Let the fork own the
work and verify it in its own thread.

Use the harness's completion notification or event-driven wait. Treat an
empty wait as a normal wait. Leave routine status checks, implementation
decisions, and verification in the fork. Bring back one concise result,
including any unresolved blocker or decision that needs the instructor.

## Desktop health check

At each desktop login, the [desktop launcher](base/desktop.sh) starts one
background [Desktop Health Check](agent/ADMIN.md#dhc---desktop-health-check)
using the harness selected by `$AGENT`. The run inherits the launching
account's permissions and environment and follows this repository's change
approval and deployment rules.
