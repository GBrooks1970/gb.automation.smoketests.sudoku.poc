# BACKLOG-102 · Verified dependency repair on main

**Date:** 2026-12-12T21:00:34Z

**Session goal:** Integrate the approved [SUD-MAINT-01 v1](../.implementation-plans/2026-12-10-sud-maint-01-dependency-gates.md) repair and verify its dependency gates and published evidence.

**Outcome:** Completed on 12 December 2026. The [project backlog](../.planning/backlog.md) records BACKLOG-102 as resolved.

## Integration and CI

  - The project owner authorised [PR #146](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/pull/146). GitHub merged reviewed head `fc8c547` into `3ab8906` at 20:54:16 UTC. The [merge commit](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/commit/9be27ec610a5e1057b22cb8a12686e8eb0fc1a08) has the same tree as the reviewed head.
  - All seven [push CI jobs](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/49025055310) passed on the merge. These covered the three stacks, results parity, the combined gate, the static site build and Pages deployment.

| Main CI evidence | Verified result |
|---|---|
| TypeScript | 115 component tests, 12 OpenAPI tests and 55 BDD scenarios passed. |
| Python | 32 component tests passed. The full pytest run passed all 87 tests. |
| C# | 30 component tests and 55 Reqnroll scenarios passed. |
| Assertion controls | All three stacks detected all 28 mutations and restored the canonical features. |
| Results parity | Each stack passed the same 55 scenarios and 309 steps. All 21 parity tool tests passed. The page build exercised four negative checks. |

## Dependency audit

The [7 December scheduled audit](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/47893857900) established the failing baseline. The [manual main audit](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/49025077581) ran on the merge with event `workflow_dispatch`. All three jobs passed. The downloaded native and summary reports from both main CI and the manual audit agreed on the outcomes. Their archive hashes matched GitHub's SHA-256 digests.

| Stack | Baseline blocking findings | Verified main results |
|---|---:|---|
| TypeScript | 3 on cross-spawn | 0 blocking. Five distinct moderate advisories affect nine development package entries, matching the reviewed full npm audit. The reviewed production audit reported zero. |
| Python | 30 on filelock 4.2.1 | 0 findings. The report includes filelock 4.4.2. pip-audit skipped the local editable Sudoku distribution and scanned the other 40 distributions. |
| C# | 0 | 0 findings across the four NuGet projects scanned with transitive dependencies included. |

All six stack audit summaries recorded a successful native exit, zero exceptions and zero policy errors under DR-039.

## Published evidence

  - [Pages deployment 8501965353](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/49025055310/job/150797036421) succeeded at 20:59:25 UTC for `9be27ec610a5e1057b22cb8a12686e8eb0fc1a08`. At 21:00 UTC, all 12 live files returned HTTP 200 and matched the corresponding SHA-256 hashes in the Pages artefact. Its parity HTML also matched the separately uploaded parity page.
  - The [visualiser](https://gbrooks1970.github.io/gb.automation.smoketests.sudoku.poc/) offered five puzzles. In Chromium, Easy Scan Grid rendered 81 cells. The controls moved from step 0 to 1, jumped to 51 of 51 and returned to 0.
  - The [parity page](https://gbrooks1970.github.io/gb.automation.smoketests.sudoku.poc/parity/) linked to this exact CI run. Expanding the matrix showed 55 scenarios. Filtering for “Complete a row with only one missing value” returned one result and opened its step details. Neither page raised a JavaScript error.

## Records and follow-up

  - This log and the [log index](README.md) record integrated acceptance. The [implementation plan](../.implementation-plans/2026-12-10-sud-maint-01-dependency-gates.md), [plan index](../.implementation-plans/_index.md) and [backlog](../.planning/backlog.md) record delivery. The [original implementation log](2026-12-12_sud-maint-01-dependency-gates.md) preserves the pre-merge tests and production audit.
  - The next DR-048 weekly audit is due on 14 December 2026 at 06:00 UTC. Record its event, revision and result independently. A later failure reopens investigation.
  - The nine moderate development package entries remain listed in BACKLOG-102 for the owner's separate tooling decision. Portfolio workflow adoption retains its separate audit and registry prerequisites.
