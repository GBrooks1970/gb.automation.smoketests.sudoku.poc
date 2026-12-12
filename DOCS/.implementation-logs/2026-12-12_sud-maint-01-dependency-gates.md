# Implementation log · BACKLOG-102 dependency audit repair

**Date:** 2026-12-12T14:37Z

**Session goal:** Restore the Sudoku audit gates under the approved
[SUD-MAINT-01 v1 plan](../.implementation-plans/2026-12-10-sud-maint-01-dependency-gates.md).

**Outcome:** Local acceptance passed. BACKLOG-102 is In Progress for review
and integrated acceptance.

## Changes and decision

The owner approved the bounded repair on 12 December 2026. Plan commit
`91b863e` preceded the implementation. The [backlog](../.planning/backlog.md)
and [changelog](../../CHANGELOG.md) record its scope and residual risk.

  - TypeScript commit `849427f` carries the author and source SHA from
    [Dependabot PR 144](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/pull/144).
    The only changed package entry is cross-spawn. The tarball URL and
    SHA-512 for 7.1.2 matched npm. ESLint 10.7.0 requests `^7.0.6`.
  - Python commit `549894c` changes the filelock constraint from 4.2.1
    to 4.4.2. The installed universal wheel matched PyPI SHA-256
    `6387bd4d45630542a034e393a66e014c9b65a31c5f384b8bdbe383084d9ff55d`.
    The two fresh environments differed in that version alone. All 40
    constraints matched. The two additional entries were pip and the
    editable project.

## Audit evidence

Clean exports used Node 24.21.0, npm 11.19.1, Python 3.13.18, pip-audit
2.10.1 and .NET SDK 10.0.405. Each canonical audit produced its native
report and a successful tool status. The table counts distinct findings
in the policy summaries. Native reports and exits were retained separately.

| Stack | Original findings / blocking | Repaired findings / blocking | Native exit, original → repaired |
|---|---|---|---|
| TypeScript | 8 / 3 | 5 / 0 | 1 → 0 |
| Python | 30 / 30 | 0 / 0 | 1 → 0 |
| C# | 0 / 0 | 0 / 0 | 0 → 0 |

  - Run `npm ci`, `npm ls --all` and `npm explain cross-spawn` inside
    DEMOAPP001. Repeat `npm audit --json` and `npm audit --omit=dev --json`
    against both the installation and `--package-lock-only`. After repair
    both full reports exited 1 with nine moderate affected package entries.
    The full baseline also contained one critical entry. The nine remaining
    entries, locations and advisory identities matched exactly. Both
    production reports returned zero. The high-threshold audit passed.
  - In an empty Python 3.13 environment install `-c requirements-test.lock
    -e ".[test]"` with pip and run `python -m pip check`. The original
    filelock pin accounted for all 30 reported findings. The repaired
    native pip-audit report contained zero. A shorter temporary wheel
    build path resolved a Windows path-length error on the original install.
  - The locked C# restore and transitive NuGet scan passed before and
    after the repair. Each Stack ran `.batch/invoke-dependency-audit.ps1`
    and verified its own evidence directory. DR-039 accepted the repaired
    reports with zero exceptions.

## Test and parity results

The [last green main run](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/42987684747)
and the [execution inventory](../.analysis/2026-10-07-component-execution-inventory.json)
provided the comparison counts. On Windows, a clean export of `549894c`
produced these results.

| Stack | Native verification | Component coverage | Mutation controls |
|---|---|---|---|
| TypeScript | Build, lint, format and API passed. 12 OpenAPI tests, 115 component tests and 55 Cucumber scenarios passed. | 80.01% lines, 92.01% branches, 80.17% functions | 28 killed |
| Python | 32 component tests and 87 full pytest tests passed. The full run includes 55 BDD scenarios. | 88.75% combined, reported by coverage.py | 28 killed |
| C# | 30 component tests and 55 Reqnroll scenarios passed. | 87.05% lines, 85.76% branches | 28 killed |

  - The Python suite reported one Gherkin deprecation warning about positional
    `maxsplit`. All three native suites matched the verified main counts.
  - All eight repository parity checks passed. The results gate compared
    55 scenarios and 309 steps per Stack. The 21 parity tool tests passed
    and the parity page built with four negative checks. The visualiser
    drift check and local five-puzzle build passed.
  - The policy suite passed 15 controls. The evidence contract rejected
    21 mutations. Independently, hiding the real Python native audit report
    in a disposable evidence copy changed validation from exit 0 to 1.
    Restoring that same file returned exit 0.
  - All 555 tracked inputs in the tested export were byte-identical after
    execution. The [backlog](../.planning/backlog.md) lists each remaining
    moderate npm entry and its reported dependency or advisory.

## Handover

Inspect the combined PR checks and artefacts. The owner decides the merge.
After integration verify main CI, the deployed revision, the live visualiser
and parity page, and the authorised main audit dispatch. Record the next
scheduled audit as a distinct event. Then reconcile PR 144 with the owner
and review the residual development dependencies. For rollback use the
reviewed revert procedure in the plan.
