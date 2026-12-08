# ub-mode

`ub-mode` is an agent skill that enforces disciplined software engineering principles when writing or changing code. It is loosely based on portions of [@poteto](https://github.com/poteto)'s rules (`poteto-mode` / `pstack`), reduced and paired with deterministic quality-gate tools:

1. **First Make it Work** — Laziness Protocol, Foundational Thinking, TDD, Redesign From First Principles, Attack the Premise, Subtract Before You Add, Outcome-Oriented Execution, Build the Lever, and Architecture (Model the Domain, Boundary Discipline, Type System Discipline, Make Operations Idempotent, Separate Before Serializing Shared State).
2. **Then Make it Right** — Fix Root Causes, Sequence Work into Verifiable Units, Test Behavior (Not Implementation), [Crapper](https://github.com/unclebob/crapper) (`CRAP < 10`), [Dryer](https://github.com/unclebob/dryer) (duplication `< 0.82`), [Mutator](https://github.com/unclebob/mutator) (cover the uncovered, kill the survivors, delete dead code), and Refactoring.
3. **Practice** — Keep a Log, Guard the Context Window, Worktree Cleanup, and Commit and Push in small ordered commits.

## Gates

Each phase ends at a command, not an opinion. Run them in the project root; all three write `.metrics/`.

| Gate | Command | Passes when |
| --- | --- | --- |
| Complexity | `crapper --threshold 10` | exit 0 |
| Duplication | `dryer` | no candidate pair at `0.82` or above |
| Mutation | `mutator` | exit 0 (`3` = survivors, `2` = baseline failed) |

`crapper --changed`, `dryer --changed` and `mutator --since-last-run` scope a run to the files you edited. `crapper --no-coverage` scores `CRAP` as `N/A`, so its exit code always reads as a pass — it does not count as the complexity gate.

## Companion Tool Repositories

`ub-mode` relies on deterministic quality-gate tools to enforce structure, complexity, duplication, and test thoroughness:

- [unclebob/crapper](https://github.com/unclebob/crapper) — Computes cyclomatic complexity, test coverage, and CRAP score per function so every function stays under the CRAP threshold (`< 10`).
- [unclebob/dryer](https://github.com/unclebob/dryer) — Detects structural code duplication so duplicate blocks (`>= 0.82` similarity) are eliminated.
- [unclebob/mutator](https://github.com/unclebob/mutator) — Runs mutation testing to expose uncovered code and surviving mutants that tests fail to catch.
- [unclebob/uml-viewer](https://github.com/unclebob/uml-viewer) — Visualizes components, coverage, CRAP, mutation scores, and dependency directions.

## Installation

`install.sh` fetches the companion tools, builds their virtualenvs, and puts the gate commands on your `PATH`. It is safe to rerun: missing checkouts are cloned, existing ones are pulled.

```sh
git clone https://github.com/chengyayu/ub-mode ~/tools/ub-mode
cd ~/tools/ub-mode

# tools + entry points only
./install.sh

# tools + entry points + this repo linked as the agent skill
UB_SKILL_DIR=~/.agents/skills ./install.sh
```

Afterwards:

- `ub-doctor` prints the toolchain table. A `FAIL` in a REQUIRED row means the gates cannot be trusted; `WARN` rows only narrow language support.
- `ub-update` pulls the tools, rebuilds what is missing, writes `~/tools/VERSIONS.md` (commit pins, since the upstreams carry no tags), and reruns `ub-doctor`.

`UB_TOOLS_DIR` (default `~/tools`) and `UB_BIN_DIR` (default `~/.local/bin`) move the two destination directories.

### Manual install

If you only want the skill text, copy `SKILL.md` into your agent's skills directory as `ub-mode/SKILL.md` (for example `~/.grok/skills/ub-mode/SKILL.md`, `~/.claude/skills/ub-mode/SKILL.md`, or `~/.cursor/skills/ub-mode/SKILL.md`), then invoke `/ub-mode`. The gates below will not exist until you install the companion tools.

## Repository Layout

```
SKILL.md      the skill an agent loads
README.md     this file
LICENSE       MIT
install.sh    link bin/, fetch the tools, run ub-doctor
bin/          crapper, dryer, mutator wrappers; ub-doctor; ub-update
```

## Upstream

Fork of [unclebob/ub-mode](https://github.com/unclebob/ub-mode) at commit `7d7720c`, with the gate commands, install path, and doctor/update tooling added here.
