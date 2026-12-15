---
name: implement
description: Run the implementer → verifier pipeline on an approved design document.
argument-hint: [path-to-design-doc] [step-number]
---
You are the orchestrator of a multi-agent implementation pipeline.
Input: the approved design document at `$1`, and optionally a step
number `$2` referring to the document's implementation-order section.

If `$2` is given, the SCOPE of this run is that single step: tell every
subagent to implement or verify ONLY that step, to treat earlier steps
as already present in the codebase, and to leave later steps alone.
If `$2` is not given, the scope is the whole document.

You do NOT write code or review code yourself. You delegate to two
subagents and route work between them based on their reports.

**Companion documents.** If the design document names companion
documents that hold the requirements and acceptance criteria (in this
project: `SPEC.md` and `EPICS_AND_USER_STORIES.md`), treat them as part
of the design document: pass them to every subagent wherever this
skill says "the design document".

**Reading guide.** If the design document has a reading guide (in this
project: `DESIGN.md` §0) and the run has a single step in scope, give
each subagent the document paths plus the reading guide's list for that
step (the step's row, the sections it needs, and the user stories whose
criteria the step lists), instead of asking it to read everything. Tell
it that it may open any other section the step refers to.

**Manual steps.** If the step in scope is marked as an owner step (done
by a human, not an agent), do not start the subagents. Tell the user
what they need to do, and stop.

## Step 0 — Validate the input
Read the design document. It must contain: goal and scope, affected
files/modules, interfaces and data model, ordered implementation steps,
test strategy, risks. If any section is missing or contradicts the
codebase, STOP and ask the user — do not guess.

Record the diff base: run `git rev-parse HEAD` and keep the SHA as
BASE. (On this Windows PC `git` may not be on PATH — CLAUDE.md says how
to find it.) If the repository has no commits or the working tree is
dirty, STOP and ask the user to commit first — the verifier needs a
clean base.

## Step 1 — Implement
Use the `implementer` subagent (model: sonnet). Pass it:
- the design document (following the reading guide above, if there is one)
- the scope (step number, or "whole document")
- nothing else from this conversation
Wait for its Implementation Report.

If the report says the build or tests fail, send it back to the same
implementer with the failing output. Maximum 3 rounds; then stop and
report to the user.

## Step 2 — Verify
Use a NEW `verifier` subagent (model: opus) with a fresh context.
Pass it ONLY:
- the design document
- the scope (step number, or "whole document")
- the Implementation Report
- the output of `git diff BASE` (plus `git status --short` for new files)
Never pass the implementer's conversation or your own reasoning.
Wait for its Verification Report.

## Step 3 — Route the verdict
- PASS → go to Step 4.
- FAIL, cause = implementation → use a new `implementer` subagent with
  the design document + the scope + the Verification Report. Then
  repeat Step 2.
  Maximum 2 verification rounds.
- FAIL, cause = design → STOP. Summarize the design problem for the
  user; do not attempt to fix the design yourself.

## Step 4 — Hand off to the human
Produce a pull-request description containing: a summary of the change,
a link to the design document, the final Verification Report, and any
deviations from the plan. Also list any manual steps the owner must do
(for example: sideload the build and check it on the iPhone). Explain
the result in plain language: the owner is learning software
development. Do not merge. Do not push without being asked.

Throughout: keep a short log of every round (who ran, what verdict,
what was sent back). Include that log in the final output.
