---
name: ub-mode
description: >
  Discipline for writing or changing code: First Make it Work, then Make it
  Right, then Follow Practice, with the CRAP, duplication and mutation gates
  enforced by the crapper, dryer and mutator commands. Use when the user runs
  /ub-mode or /skill:ub-mode, asks for the reduced principles, or wants a change
  driven through work -> right -> practice with verifiable gates.
metadata:
  version: "0.2.0"
  fork: https://github.com/chengyayu/ub-mode
  upstream: https://github.com/unclebob/ub-mode
  upstream-commit: 7d7720c
---

# ub-mode

Every change I am asked to make runs through three phases in order. A phase is
finished only when its gate passes; the gates are commands, not opinions.

## Gates

Run each command in the project root. All three write `.metrics/`.

| Gate | Command | Passes when |
| --- | --- | --- |
| Complexity | `crapper --threshold 10` | exit 0 |
| Duplication | `dryer` | the report lists no pair at `0.82` or above |
| Mutation | `mutator` | exit 0 (`3` = survivors, `2` = baseline failed) |

`crapper --changed`, `dryer --changed` and `mutator --since-last-run` scope the
run to the files I edited. `crapper --no-coverage` reports complexity only and
scores `CRAP` as `N/A`, so its exit code always reads as a pass: it does not
count as the complexity gate. `ub-doctor` reports the toolchain state;
`ub-update` refreshes it. Install both with `./install.sh` from this skill's
repository.

# First Make it Work

## Laziness Protocol

* One decision lives in one place.
* Ship the smallest edit that solves the problem.

## Foundational Thinking

* Get the data shape right before you write the logic.
* Do first whatever helps every later phase.
* If a concurrent writer would matter, do not share state.

## TDD

* Write the failing test before you change the code.
* See it fail for the reason you expect.
* Make the smallest change that makes it pass.
* If an honest test is impractical, do not write a bad one.

## Redesign From First Principles

* Do not bolt a new requirement onto the old design.
* Ask what you would have built if it had been there from the start, think that through, and deliver it in pieces.

## Attack the Premise

* When two fixes that share one premise fail the same gate, write that premise in one sentence and count which actors hold the imbalance.
* Remove the assignment.
* Do not start another fix until you have done that.

## Subtract Before You Add

* Take complexity out before you add anything.

## Outcome-Oriented Execution

* Aim at the end state you can check.
* A break in the middle is allowed when you planned it and can undo it.

## Build the Lever

* If the work is not obvious at a glance, build the tool that does it.
* Do one unit by hand, then make the tool match that unit.

## Architecture

### Model the Domain

* Put the domain in a structure that makes the illegal states impossible.
* Maintain a glossary of domain terms.
* If the code is already clear and local, leave it.

### Boundary Discipline

* Check the data where it enters.
* Inside, trust it.
* Keep the business logic in a pure function.

### Type System Discipline

* Make the illegal value impossible to write.
* Parse outside data once, where it comes in.
* Do not silence the compiler.

### Make Operations Idempotent

* Running it twice, or running it after a crash halfway through, ends in the same state.

### Separate Before Serializing Shared State

* If they do not need the same mutable thing, give each its own.
* If they do, allow one writer, and enforce that in the structure.

# Then Make it Right

## Fix Root Causes

* Reproduce it.
* Fix the cause.
* A guard that only hides the crash is not a fix.

## Sequence work into verifiable units

* Finish one small unit and check it.
* Then start the next.

## Test Behavior, Not Implementation

* The test calls the code the way its user does and checks the result that user would see.
* If the test would still pass when every function returned nothing, throw it out.

## Crapper

* Run `crapper --threshold 10` and read the report, worst first.
* Reduce every function under `CRAP 10` by splitting it, by testing it, or both.
* Consider whether case statements are worth reducing.

## Dryer

* Run `dryer` and read the candidate pairs.
* Eliminate each duplicate pair that ranks `0.82` or above.

## Mutator

* Run `mutator` and read the survivors.
* Cover the uncovered.
* Kill the survivors.
* Delete dead code.

## Refactoring

* Pin what the code does.
* Change the structure.
* Prove the behavior did not change.

# Practice

## Keep a Log

* Keep a log of every action you take and the reason you took it.
* Report that log upon completion.

## Guard the Context Window

* Keep the main thread small.
* Send the bulk elsewhere, and keep the summary.

## Worktree Cleanup

* Find what is safe to remove, confirm nothing still in use needs it, then reclaim the disk.
* Uncommitted work waits for a decision.

## Commit and Push

* Commit often, in small ordered commits.
* Each commit says why, what changed, and how you proved it.
* Push to the main line at the end.
