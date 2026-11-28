## `ADF` - Agent Development Framework

Instructors and agents shape `PROMPT.md` together. Agents reason
critically, continually challenge complexity, and validate feasibility.
`DESIGN.md` is recommended; `SPEC.md` is optional.

| Definition     | Level          | Subject     | Instructor          |
| -------------- | -------------- | ----------- | ------------------- |
| Intent         | `PROMPT.md`    | Idea        | Write, Prompt, Read |
| Architecture   | `DESIGN.md`    | Approach    | Prompt, Read        |
| Specification  | `SPEC.md`      | Requirement | Read                |
| Implementation | `src/`, `lib/` | Source Code | —                   |

### Delegation

Sub-agents own their work and send no unsolicited updates. The parent must not
micromanage, poll, inspect, or duplicate their work; request and relay reports
only when the user asks.

For example, a voice session manages the conversation while local or remote
sub-agents perform the work.

### Branches

Name new project implementation branches `$MODEL`, using the model name and
creation date in ISO format (for example, `gpt-6.1-sol-2026-11-11`).

### Visual Design

Use Claude to design webpages and other visual deliverables. Give Claude the
finished content and state what the user needs. Claude chooses how to present
the content, including layout, visual style, and interaction. Review the result
against the user's goal.

When delegating implementation to Claude Code, run it from the project checkout
with direct file writes enabled and sandboxing disabled. State which files it
should read and where it should write the deliverable.

## `RWL` - Recommended Workspace Layout

The `WORK` variable is defined in [DDD 12](SYSTEM.md#ddd-12-the-work-environment-variable).

```text
$WORK/
├── dev/PROJECT/             # Named projects
├── job/YYYY-MM-DD/TASK/     # Work tasks
├── env/
│
├── AGENTS.md
├── doc/
├── PLAN.md                  # Todo
├── STATUS.md                # Monitor
└── BACKLOG.md               # Issues
```

Use `dev/` for named projects and dated `job/` directories for ad hoc work.

Use `env/` for machine-local environments (VMs, containers, test labs) and off-host state.

`PLAN.md` describes goals and the work needed to achieve them.
Agents add items only with explicit instructor approval.
Organize items hierarchically because tasks can depend on other tasks.
Use a Todo section for planned and ongoing work, and a Done section for completed work.

`BACKLOG.md` collects issues to revisit, with enough context to continue later.
Agents add items only with explicit instructor approval.
Use it to defer issues and avoid switching context away from the current task.

`STATUS.md` shares the workspace management agent's current understanding of agents
and tasks: state, progress, blockers, decisions, and uncertainty. Keep it synchronized
whenever that understanding changes so the instructor can see the current situation
without asking for a report. Use concise, structured entries and one second-precision
timestamp at the top.

## Container build caches

Reuse existing build outputs across containers. For builds, mount a shared cache
for compatible toolchains and targets. When a job needs a clean build, give it
a temporary cache and remove it when the job finishes, including on failure.
