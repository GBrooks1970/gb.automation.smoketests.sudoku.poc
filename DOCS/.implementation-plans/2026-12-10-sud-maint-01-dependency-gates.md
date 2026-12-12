---
version: 1
created: 2026-12-10T20:02Z
updated: 2026-12-12T21:01Z
project: gb.automation.smoketests.sudoku.poc
type: implementation-plan
item: SUD-MAINT-01
status: implemented
approved: "2026-12-12"
approved-by: project owner
merge-authority: owner
delivered: "2026-12-12"
delivered-by: project maintainer
pull-request: https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/pull/146
merge-commit: 9be27ec610a5e1057b22cb8a12686e8eb0fc1a08
language: en-GB
---

# Restore the Sudoku dependency gates

**Recommendation.** Use a single review with separate TypeScript and Python
commits so the combined gate can pass on the same revision. Keep the existing
security threshold, evidence requirements and three implementations intact.
The goal is zero blocking or unexcepted findings in every stack.

## Evidence and authority

  - Main `3ab8906` is closed under the [backlog](../.planning/backlog.md).
    Reopen maintenance only. Follow the [decision register](../../decision-register.md),
    [architecture v1.16](../reference-architecture.md),
    [alignment analysis](../.analysis/ref-arch-alignment_2026-05-15.md),
    stack documentation and [local guide](../../CLAUDE.md) in that order.
    Preserve DR-019 and DR-020 paths and naming. The
    [platform specification](../.design/sudoku-solver-platform-specification.md)
    and canonical feature copies remain unchanged.
  - The [7 December scheduled audit](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/47893857900)
    reported three unexcepted TypeScript advisories on cross-spawn, 30
    blocking Python findings on filelock and a passing C# audit. The
    [workflow PR audit](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/48037614008)
    failed the same two stacks. The DR-039 [policy](../../.github/dependency-audit-policy.json)
    blocks at high severity and treats unknown Python severity conservatively.
    Its exception list is empty. Keep it empty.
  - On 10 December the full TypeScript lock audit returned one critical
    and nine moderate affected package entries. Production returned zero.
    Three advisories can affect a single entry. Moderate findings include
    ESLint, glob and minimatch paths. Compare package names and advisory
    IDs so an unchanged count cannot hide a new issue. List them explicitly in the backlog
    for separate review. Clearing the policy gate leaves this residual risk.
  - The hashed scheduled Python report identifies only filelock 4.2.1.
    Its advisory fixes name 4.2.12 or 4.3.0. PyPI listed 30 advisories for
    [4.2.1](https://pypi.org/pypi/filelock/4.2.1/json) and none for
    [4.4.2](https://pypi.org/pypi/filelock/4.4.2/json) on the review date.
    Version 4.4.2 provides a non-yanked universal wheel and supports Python
    3.11 onwards. Verify actual resolution with Python 3.13.
  - [Dependabot 144](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/pull/144)
    already proposes cross-spawn 7.1.2. Its [CI run](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/48429715736)
    passed TypeScript and C#. Python still reported 30 blocking findings and the
    combined checks could not finish. PRs 123, 124, 125 and 143 concern
    workflow actions. Leave them independent.

## Design and alternatives

  - In the [TypeScript lock](../../demo-apps/demoapp001-typescript-cypress/package-lock.json)
    reuse the reviewed 7.0.6 to 7.1.2 change from PR 144 at
    `5ae0ea97e794de1c2af1c0cdcad6cf2c262f3412`. Verify the diff, npm
    integrity, compatible ESLint range and any changed child records.
    Preserve attribution. If main already contains the fix, verify and
    omit the duplicate commit. Reassess if the PR changes.
  - In [Python test constraints](../../demo-apps/demoapp002-python-pytest/requirements-test.lock)
    change only `filelock==4.2.1` to `filelock==4.4.2`. Rebuild the
    environment from scratch and compare the installed set to constraints.
    Preserve `pyproject.toml`, pip-audit 2.10.1, all other pins and C# locks.
  - Independent single-stack merges would each start with a failing sibling.
    A combined PR avoids requiring a bypass. A wider tooling refresh adds
    unrelated changes. Stop for separate approval if either fix needs
    broader resolution, a decision amendment or an exception. No automatic
    merge, closure or retargeting of Dependabot PRs is authorised.

## Reproducible baseline

  - **Git lock blob** `d5f7690b765067b4d3244af5200f07b16a95c36d` in `demo-apps/demoapp001-typescript-cypress/package-lock.json`.
  - **Full scan.** On 10 December, `npm audit --package-lock-only --json`
    exited 1. The report contained 8 distinct advisory links. Affected
    package counts and advisory counts use different units.
  - **Production scan.** Adding `--omit=dev` returned exit 0 and zero
    findings. Repeat both commands on the same baseline before changing it.
  - **Python constraint blob** `5c9b6180ab5f84924ebd557d2c8f91987861122e`.
    The planning counts come from the hashed scheduled artefact and PyPI.
    A fresh Python environment and scan remain implementation checks.

## Ordered work after approval

1. Recheck current main, open PRs, DR-039, DR-048 and the
   [earlier repair](2026-11-06-backlog-082-dependency-audit-green.md).
   Check the local [naming rules](../.design/naming-conventions.md). Record
   approval and commit this plan and index first. Allocate the next free
   backlog number and cross-reference SUD-MAINT-01. Update summary counts
   using the existing status vocabulary.
2. Reproduce both failures on the original locks. Save native, summary and
   exit evidence separately for each stack. Check that C# is green. Run
   `.batch/test-dependency-audit-policy.ps1` and the evidence contract
   tests. In a disposable copy remove a required audit artefact and require
   evidence validation to fail. Restore the file and repeat on clean results.
3. Apply the bounded changes above in separate commits. Check actual
   dependency paths, clean installs and integrity. Confirm no canonical
   feature, solver behaviour, API, diagram, manifest or threshold changed.
4. Follow the complete [CI sequence](../../.github/workflows/ci.yml) below.
   Use fresh evidence directories. Record remaining moderate findings
   and their paths and ask the owner about a separate tooling repair.
5. Record changes under Unreleased in [CHANGELOG.md](../../CHANGELOG.md),
   the backlog, this plan, the adjacent index and a dated implementation
   log in `DOCS/.implementation-logs/`. Preserve prior decisions. Reconcile
   PR 144 with the owner only after verified integration.

## Verification and acceptance

Run stack commands in their respective `demo-apps` directories. Run root
PowerShell checks from the repository root. Use CI paths and flags for
all evidence. Require actual test counts, no unexplained skips and unchanged
coverage floors. Compare with the last verified main and execution inventory.

  - **TypeScript, Node 24.** Run `npm ci`, `npm ls --all`, the build, lint,
    format check, API tests, OpenAPI verification, component coverage and
    Cypress `npm run test:ci`. Verify the resolved cross-spawn version.
    Require the high-threshold audit and production audit to pass. Reject
    any new finding. Report all remaining moderate entries individually.
  - **Python 3.13.** Use an empty environment. Run
    `python -m pip install -c requirements-test.lock -e ".[test]"`,
    `python -m pip check` and inspect the resolved filelock version.
    Run component coverage and full pytest with JUnit and Cucumber output.
    Run `python -m pip_audit --local --skip-editable --format=json`.
    Require the native report to clear all 30 findings. Reject any new one.
  - **C# and .NET 10.** Run `dotnet restore --locked-mode`, component and
    Reqnroll tests with coverage and TRX output. Require unchanged locks
    and a clean transitive NuGet audit.
  - **Per stack.** Run the assertion mutation checks,
    `.batch/invoke-dependency-audit.ps1` and `.batch/check-ci-evidence.ps1`
    with each stack's own output root. Distinguish a failed tool or missing
    evidence from a valid scan. Keep every raw report and summary.
  - **Together.** Run `.batch/run-parity-checks.ps1`, documentation currency,
    architecture, feature copy, memory key, step and puzzle checks. Verify
    mutation results, evidence contracts and all eight parity gates. Run
    parity-page tests, `check-parity.mjs` and `build-page.mjs` under
    `tools/parity-page/` as in CI. Require all three stack jobs, results
    parity and the combined gate on the reviewed revision. The site build
    skips PRs. Require it on main, including the visualiser drift check.
  - **Integration.** After an authorised merge verify main and both live
    outputs, the [visualiser](https://gbrooks1970.github.io/gb.automation.smoketests.sudoku.poc/)
    and [parity page](https://gbrooks1970.github.io/gb.automation.smoketests.sudoku.poc/parity/).
    Match the deployment SHA. Run the [audit workflow](../../.github/workflows/dependency-audit.yml)
    manually on main if authorised. Record its event and each result.
    Track the next actual scheduled result separately. A dispatch cannot
    establish that the schedule fired. Hold adoption until the required
    audit evidence is green and the separate registry path issue is resolved.
    Treat a failed later schedule as a fresh hold and investigate it.
    Until the registry mapping is corrected, use this exact local directory.

## Decisions for the owner

  - **Scope.** Approve a combined repair using the reviewed PR 144 change and filelock 4.4.2, with no action on open dependency PRs?
  - **Residual risk.** Keep DR-039 intact and track the nine existing moderate npm entries separately, or request a broader zero-finding plan?
  - **Evidence.** Require all stack, parity and publication checks and authorise a main audit dispatch, recording the next scheduled result separately?
  - **Publication.** Authorise scoped commits and a draft review after approval, retaining every merge decision?

## Rollback

Withdraw a failing draft. After integration request a reviewed revert of the
affected lock changes. Preserve earlier independent fixes, record the restored
exposure, reopen the backlog item and repeat all gates. If publication is
blocked, identify the last live revision and retain the hold. Do not weaken
policy to force publication. This proposal grants no workflow adoption,
registry correction or exception renewal.

## Authority and review sequence

  - **Before edits.** Recheck the latest owner decision on start, resume,
    each loop and delegation. Stop if missing, withdrawn or conflicting.
    After explicit approval of this version, record scope, date, owner and
    merge authority. Keep private wording with the maintainer. Publish
    only an authorised role summary. Commit this plan and its
    [index](_index.md) first on `codex/sud-maint-01` from reconciled main.
  - **Audit evidence.** Repeat the original failing checks in disposable
    exports. Capture `npm audit --json` and `npm audit --omit=dev --json`
    for the npm tree. Save commands, tool versions, lock hashes, raw reports and
    exits. Reject empty, malformed or unavailable responses. Compare like
    severity counts and advisory identities. If the feed changes, retain
    the dated baseline and demonstrate rejection with the saved failing
    report. Verify clean installs leave the selected locks unchanged.
  - **Review.** Check exact diffs, links, privacy, metadata and whitespace.
    Publish one scoped draft after verification. The owner decides each
    merge separately. Inspect hosted jobs, artefacts, skips and failures.
    Repeat acceptance on the integrated revision. Date delivery only after
    verification. Append evidence, limitations and the handover here and
    update the index through review.
  - **Changes.** Stop for unresolved findings outside the agreed bounds,
    compatibility losses or material scope changes. Keep the original plan,
    link a replacement both ways and seek fresh approval.

## Owner authorisation

The maintainer retains the original decision. Public decision by role follows.

> On 12 December 2026 the project owner approved SUD-MAINT-01 version 1 in full.

  - Reopen dependency maintenance and prepare one combined draft with the
    reviewed cross-spawn repair and the filelock pin specified above.
  - Apply DR-039, record residual moderate findings and run the named checks.
  - The owner decides each merge. After authorised integration, verify
    main and publication, dispatch the main audit and record the next
    scheduled audit independently.

## Outcome

Proposal only. The planning exemption covers read-only evidence gathering,
this file and its index entry. The version targets are candidates. No repair
has been installed, tested, committed or published.

### 12 December 2026 · Approval

The owner approved the indexed design on main baseline `3ab8906`. PR 144
still points to `5ae0ea9`. PR 145 proposes a wider TypeScript update.
The approved repair uses the bounded PR 144 change. Commit this decision
and the index before work on either lock.

### 12 December 2026 · Repair ready for draft review

The [implementation log](../.implementation-logs/2026-12-12_sud-maint-01-dependency-gates.md)
records the baseline, native reports, package identities, test counts,
negative controls and residual findings.

  - Commit `849427f` carries the reviewed cross-spawn change with Dependabot
    attribution. Commit `549894c` pins filelock 4.4.2. Clean installs and
    scans reproduced all three TypeScript blockers and 30 Python blockers
    on the original revision and cleared them on the combined repair.
  - Nine moderate npm package entries remained across five distinct
    advisory IDs. All matched the original report. Production remained at
    zero. [BACKLOG-102](../.planning/backlog.md) lists the affected paths
    for the owner's separate tooling decision.
  - All three local suites and assertion controls passed, with 55 scenarios
    and 309 steps per Stack. The parity page and visualiser built locally.
    Final acceptance requires review, owner integration, main publication
    and the audit evidence in this plan.

### 12 December 2026 · Verified delivery on main

  - The project owner authorised [PR #146](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/pull/146) for integration. The merge at `9be27ec610a5e1057b22cb8a12686e8eb0fc1a08` has the same tree as reviewed head `fc8c547`.
  - All seven [main CI jobs](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/49025055310) and all three [manually dispatched audit jobs](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/49025077581) passed. Each stack had zero blocking findings and used zero exceptions. The nine moderate npm development entries remain for separate owner review.
  - The [Pages deployment](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/49025055310/job/150797036421) published the merge. Chromium exercised puzzle playback and the scenario filter. All 12 live files matched the published artefact. See the [BACKLOG-102 delivery log](../.implementation-logs/2026-12-12_sud-maint-01-dependency-delivery.md) for counts, provenance and follow-up.
  - The next weekly audit is due on 14 December at 06:00 UTC. Record its actual scheduled event separately. Portfolio workflow adoption remains subject to the integration conditions above.
