---
version: 1
created: 2026-12-09T18:15Z
updated: 2026-12-15T08:14Z
local-edition-created: 2026-12-15T08:09Z
project: gb.automation.smoketests.sudoku.poc
type: implementation-plan
item: LIFECYCLE-P7-B3
status: in-progress
approved: "2026-12-10"
approved-by: project owner
merge-authority: owner
delivered: in-progress
language: en-GB
---

# Sudoku development workflow · LIFECYCLE-P7-B3 v1

**Goal.** Give an engineer or agent starting at the [README](../../README.md)
a local route from a proposed change through approval, verification and handover.
This is the Sudoku edition of the design presented on 9 December. The owner
approved v1 on 10 December and subsequently authorised this project to proceed
once the scheduled audit passed. The maintainer holds the original decision.

## Evidence gathered before planning

Read-only inspection and planning are exempt from implementation approval.
The checks below distinguish the original hold from the evidence for resuming it.

  - **Authority.** The [decision register](../../decision-register.md), including
    DR-019 and DR-020, governs the dot-prefixed paths and hyphenated filenames.
    Keep the existing [index](_index.md) and [template](../.templates/implementation-plan.template.md).
    The first index commit `fcd8cc6` confirms its existing creation timestamp.
  - **Scope.** The [backlog](../.planning/backlog.md) records 125 resolved
    items, including [BACKLOG-102](../.implementation-logs/2026-12-12_sud-maint-01-dependency-delivery.md).
    BACKLOG-103 to BACKLOG-106 are open candidates without implementation authority.
    The older closure handover predates them. No new product work is approved.
  - **Audit.** The [7 December failure](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/47893857900)
    led to [repair #146](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/pull/146).
    The [manual run](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/49025077581)
    verified the repair. The owner also required evidence from the DR-048
    weekly schedule before this work could start.
  - **Path.** The corrected plan lookup resolves the existing index at
    `DOCS/.implementation-plans/_index.md` (blob `25f607b` before this change).
    The external inventory treats hyphenated dates as historical. Check the
    local records directly and leave the inventory and layout unchanged.

### Scheduled audit evidence

[Dependency audit 49433066151](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/49433066151)
was the `schedule` event for Monday 14 December at 06:00 UTC. GitHub created
attempt 1 on 15 December at 00:52:14 UTC on [main at 76dd5c4](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/commit/76dd5c4a1a3d4b9ee946117f4805cc9dcdeef736).
All three jobs installed or restored their locked inputs, ran the audit and
uploaded evidence. Replaying each native report with the committed evaluator
and [policy](../../.github/dependency-audit-policy.json) reproduced its summary.

| Job | Native result | Policy result |
|---|---|---|
| [DEMOAPP001](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/49433066151/job/152162862769) | npm reported nine moderate package entries | Five moderate advisory IDs, three for glob and two for minimatch |
| [DEMOAPP002](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/49433066151/job/152162863323) | pip-audit checked 40 distributions and skipped the editable project | Zero findings |
| [DEMOAPP003](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/49433066151/job/152162863560) | NuGet included transitive dependencies for four projects | Zero findings |

All native exits were zero. The high threshold, 14-day maximum exception
period and empty exception list were unchanged. There were no blocking
findings, exceptions, policy errors or tool errors. The moderate findings
remain a separate owner decision. The [main build](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/49342029681)
passed all seven jobs. The weekly audit itself does not deploy.

## Steps

1. Check the authority order and specifications in [CLAUDE.md](../../CLAUDE.md).
   Preserve the architecture, canonical features, Stack commands, version pins,
   audit policy, CI, releases and backlog. Commit this approved local plan
   and its index row before changing guidance.
2. Add five questions to `README.md` and a pointer in `CLAUDE.md`. Cover
   authoritative decisions, exemptions, approval on start and resume,
   verification and evidence. Keep the existing authority order.
3. Update `DOCS/.templates/implementation-plan.template.md` in place. Keep its
   evidence, specification-first steps, owner decisions and failure controls.
   Separate approval from delivery and link material revisions in both directions.
4. Append the results and limitations to Outcome. Update the index through
   review and keep delivery in progress until integrated acceptance.

## Verification

  - Export the exact tree alone. Check paths and anchors with exact case,
    metadata, privacy, unchanged implementation hashes and `git diff --check`.
    Remove the heading and break the plan-index link separately in disposable
    copies. Each must fail and recover. Rehearse proposal, approval, supersession
    and a broken reverse link. Missing, withdrawn or superseded authority must
    stop starts, resumes, loops and delegation before edits.
  - Follow [CI](../../.github/workflows/ci.yml) in the three Stack directories
    on Node 24, Python 3.13 and .NET 10. Require locked installs, build, lint,
    formatting, API and OpenAPI checks, component coverage, assertion mutations,
    acceptance results, native audits and evidence validation. Run
    `./.batch/run-parity-checks.ps1` from the root and exercise the parity
    tools, negative controls and site build. Require all three Stack jobs,
    results parity and the combined gate on the draft and integrated revisions.
  - Verify the current visualiser and parity page. After owner integration,
    verify the merged tree, CI, Pages revision and both published pages before
    recording delivery. Preserve failures, skips and unavailable checks.

## Delivery and rollback

Use `codex/lifecycle-p7-b3` and publish a Sudoku-only draft. The project
owner decides each merge and any material change. Leave external registration
for separate review. Withdraw an unsuccessful draft. After integration propose
a reviewed revert of the guidance, retain decision history and useful links,
and repeat the affected checks before correcting any adoption record.

## Decisions put to the owner

The project owner accepted the following recommendations on 10 December 2026.

  - **Timing.** Wait for the path and scheduled audit evidence before resuming.
  - **Layout.** Reuse the existing planning records and maintain their history.
  - **Scope.** Deliver only documentation. Refer repairs and waivers separately.
  - **Publication.** Permit scoped commits, push and draft review. Retain all
    merge decisions and require fresh approval for a changed design.

## Owner authorisation

> Public decision summary. The project owner approved LIFECYCLE-P7-B3 v1
> on 10 December 2026 for this documentation change, subject to the path
> and scheduled audit checks. The owner retains each merge decision.

## Outcome

The scheduled prerequisite is verified. Implementation and integration evidence
will be appended separately.
