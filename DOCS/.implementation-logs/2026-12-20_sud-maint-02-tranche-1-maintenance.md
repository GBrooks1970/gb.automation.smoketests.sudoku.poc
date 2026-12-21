# Implementation Log: SUD-MAINT-02 Tranche 1 Consolidated Maintenance

**Date:** 2026-12-20T21:45:00Z
**Session goal:** Implement all six workstreams (`WS-1` through `WS-6`) of the owner-approved `SUD-MAINT-02 v1` child maintenance plan (`BACKLOG-103` to `BACKLOG-111`, `DR-053`) cleanly on branch `maint/sud-maint-02-tranche-1` and prepare one consolidated, unmerged PR targeting `main`.
**Outcome:** Completed locally and prepared for PR verification (awaiting hosted CI verification and owner merge authority).

---

## 1. Primary Request and Intent

**What was asked:** Execute owner-approved Tranche 1 child plan [`SUD-MAINT-02 v1`](../.implementation-plans/2026-12-15-sud-maint-02-tranche-1-maintenance.md) (approved by Gary Brooks on `2026-12-16`: `Approve REVIEWS-INDEX-RULE v1 and all 7 Tranche 1 child plans`, `SD-1`..`SD-4` all `(a)`, `merge-authority: owner`) across `gb.automation.smoketests.sudoku.poc`, reconciling concurrent `origin/main` PR `#152` (`972a4cb`, `LIFECYCLE-P7-B3`) before branching.

**Scope that emerged:**
- During WS-5 verification on Windows, Cucumber 13's stricter `splitFormatDescriptor` rejected unquoted Windows drive-letter colons in `.batch/test-then-assertion-mutations.ps1` (`json:F:\...`). Fixed by invoking `node node_modules/@cucumber/cucumber/bin/cucumber.js` directly with quoted target `"json:\"$resultPath\""` (compatible on both Windows and Linux).
- During WS-5 npm audit verification, newly published moderate advisory `GHSA-rfgr-cjwv-66j6` on `semver` (`>=7.0.0 <7.8.6`) surfaced via `@cucumber/cucumber` and `@serenity-js/core` exact `7.8.5` pins; adding `"semver": "^7.8.6"` to `package.json` `overrides` resolved all npm advisories to `0` total across all severities.
- Local Windows host `DESKTOP-SDT5U6B` had Docker Desktop Linux engine stopped (`npipe:////./pipe/dockerDesktopLinuxEngine` unavailable) and Python 3.13.1's bundled `ensurepip` shipped `pip 24.3.1` (whereas CI's Python 3.13.18 ships `pip 26.3`). Upgraded local `.venv` `pip` to `26.3` for parity with CI's Python 3.13.18 environment, validated `docker compose config --quiet` locally, and added a dedicated `compose-verification` job in `.github/workflows/ci.yml` to verify all container builds, runs, and DR-038 negative coverage floors live on hosted Linux CI.

---

## 2. Key Technical Decisions Made This Session

| Decision | Rationale | DR created? |
|----------|-----------|------------|
| Reword canonical feature line 343 (`Handle grid with invalid dimensions`) to `When attempting to load the puzzle via PuzzleLoader` while preserving DR-035 validation boundaries | Aligns canonical BDD narrative with real structural validation at `PuzzleLoader` without violating DR-035 by moving structural checks into `SudokuSolver` | DR-053 (Accepted) |
| Incremental peer candidate invalidation + `isValidPlacement` guards inside `xWing()` and `nakedPairs()` across all 3 Stacks | Eliminates stale-candidate over-placement without altering DR-041's transient candidate model | No (implements DR-041 soundness) |
| Zero-dependency .NET 10 file-based `CheckCoverage.cs` + LF `verify.sh` for `DEMOAPP003` container coverage parity | Enforces DR-038 `80%/80%` Cobertura floors inside the `.NET 10` SDK container without installing `pwsh` | No (enforces DR-038) |
| Switch `tooling/cucumber.js` to Cucumber 13 built-in `'pretty'` formatter and drop direct `@cucumber/pretty-formatter@^3.3.0`; add `"semver": "^7.8.6"` override | Eliminates `glob`, clears all `minimatch`/`glob`/`semver` advisories (`0` total npm audit findings) | No (approved under `SD-1`) |
| Keep Dependabot PRs `#123, #124, #125, #143, #145, #148` open during this PR | Per `SD-4`, close superseded Dependabot PRs only after owner merge and verified green `main` CI | No (`SD-4`) |

---

## 3. Files Created or Significantly Modified

### Created
| File | Purpose |
|------|---------|
| `demo-apps/demoapp003-csharp-specflow/tooling/coverage/CheckCoverage.cs` | Zero-dependency .NET 10 Cobertura coverage floor checker (`>= 80%` line / `>= 80%` branch) |
| `demo-apps/demoapp003-csharp-specflow/tooling/verify.sh` | LF-enforced Linux container entrypoint running `dotnet test --no-restore`, Cobertura collection, and `CheckCoverage.cs` |
| `demo-apps/demoapp001-typescript-cypress/tests/screenplay/tasks/LoadPuzzleFile.ts` | Temp-file real `PuzzleLoader` Screenplay Task replacing `SimulateError.ts` |
| `.batch/test-p15-verdict-controls.ps1` | Isolated process-exit-code bad-input test suite covering `BACKLOG-103`..`BACKLOG-106` |
| `DOCS/.implementation-logs/2026-12-20_sud-maint-02-tranche-1-maintenance.md` | This immutable session implementation log |

### Modified
| File | Change summary |
|------|---------------|
| `DOCS/.implementation-plans/2026-12-15-sud-maint-02-tranche-1-maintenance.md` & `_index.md` | Recorded owner approval (`2026-12-16`, Gary Brooks), `SD-1..SD-4` answers, concurrent `972a4cb` reconciliation, and delivery status |
| `decision-register.md` | Added `DR-053` (`Next ID: DR-054`) |
| `demo-apps/demoapp001-typescript-cypress/app_src/SudokuSolver.ts`, `demo-apps/demoapp002-python-pytest/app_src/sudoku_solver.py`, `demo-apps/demoapp003-csharp-specflow/app_src/SudokuSolver.cs` | Added incremental peer candidate invalidation, `isValidPlacement` guards, immutable pair digit snapshots, and active-line/pair rechecks in `xWing()` and `nakedPairs()` |
| `tests/component/solver-techniques.contract.test.ts`, `test_solver_techniques.py`, `SolverTechniqueContractTests.cs` | Added 2 regressions per Stack (phantom X-Wing + multi-pair `nakedPairs`, proven must-fail pre-fix) |
| `demo-apps/demoapp003-csharp-specflow/Dockerfile`, `demo-apps/demoapp002-python-pytest/Dockerfile`, `demo-apps/demoapp002-python-pytest/tooling/verify.py`, `tooling/performance/Dockerfile`, `docker-compose.yml`, `.gitattributes`, `.dockerignore`s | Repaired C# Dockerfile, enforced DR-038 coverage in Compose/verify, failed closed in `verify.py` when `coverage` absent, digest-pinned and hardened `performance/Dockerfile` |
| `features-shared/.../BasicSudokuSolverLogic.feature` + 3 Stack copies | Byte-identical `DR-053` rewording on line 343 (`55` scenarios / `309` steps unchanged) |
| Screenplay Tasks/Questions/Abilities/Steps across all 3 Stacks | Retired `SimulateError` (`0` hits), replaced with temp-file `LoadPuzzleFile`, bound `GridCell.allEmpty()` and exact case-insensitive difficulty filtering |
| `.batch/test-then-assertion-mutations.ps1` | Added `puzzles-difficulty-mismatch` and `empty-grid-no-cells-filled` (`30/30` kills per Stack); fixed Cucumber 13 quoted Windows `--format` target |
| `tools/parity-page/{adapters.mjs,check-parity.mjs,tests/*.test.mjs}` | Hardened C# Cucumber Messages completeness (`S-04`) and rejected `expected.executions <= 0`; expanded to 27 passing tests |
| `.batch/{check-memory-key-parity.ps1,generate-feature-parity-report.ps1,check-step-text-parity.ps1,check-puzzles-parity.ps1,check-ra-header-currency.ps1,test-ci-evidence-contract.ps1,test-dependency-audit-policy.ps1,test-documentation-currency.ps1,run-parity-checks.ps1}`, `Write-CoverageSummary.ps1`, `scripts/check-pages.cjs`, `scripts/precompute-visualise.cjs` | Closed `BACKLOG-103`..`BACKLOG-106`, expanded negative controls (`59/59` CI evidence, `21/21` audit policy, `46/46` doc currency, `37/37` P-15 verdict controls), added backlog Summary/sprint-focus and platform-spec currency guards |
| `demo-apps/demoapp001-typescript-cypress/{package.json,package-lock.json,tooling/cucumber.js}` | Upgraded to `@cucumber/cucumber@^13.3.0` (built-in `'pretty'`), `eslint@^10.16.0`, `@typescript-eslint/*@^8.75.0`, `minimatch@11.0.19`, `semver@7.8.6` (`0` npm audit findings, zero `glob`) |
| `.github/workflows/{ci.yml,dependency-audit.yml}`, `.github/dependabot.yml` | Applied 4 verified 40-char Actions SHA pins (`#123..125`, `#143`), added `compose-verification` job, wired `test-documentation-currency.ps1` and `test-p15-verdict-controls.ps1` into CI |
| `DOCS/.analysis/2026-10-07-component-execution-inventory.json`, `DOCS/.planning/backlog.md`, `DOCS/.design/sudoku-solver-platform-specification.md`, `README.md`, `CLAUDE.md`, `DOCS/README.md`, `DOCS/.implementation-logs/README.md`, Stack READMEs/QA strategies, `SudokuOrchestrator.ts` JSDoc, `CHANGELOG.md` | Re-measured all 4 native suites (`117/12/34/32`), reconciled Risk 9 documentation while preserving PR `#152` (`972a4cb`) additions |

### Deleted
| File | Reason |
|------|--------|
| `demo-apps/demoapp001-typescript-cypress/tests/screenplay/tasks/SimulateError.ts` | Retired under `BACKLOG-109` / `DR-053` in favour of real temp-file `LoadPuzzleFile.ts` |

---

## 4. Bugs and Errors Encountered

### Multi-pair `nakedPairs` regression initially passed on unpatched solver
**Symptom:** First draft of the multi-pair `nakedPairs` test placed Pair 2 in the same 3x3 block `(0, 1)`, so the block pass recomputed fresh candidates and masked the stale-candidate defect from the row pass.
**Root cause:** Block pass ran immediately after the row pass with fresh `getCellCandidates()`.
**Fix:** Placed Pair 2 across two blocks (`(0, 3)` and `(0, 6)`) so it exists solely in Row 0. Both new tests then failed cleanly pre-fix across all 3 Stacks (`after[6][3] == 9` and `after[0][7] == 0`) and passed post-fix.

### Cucumber 13 rejected unquoted Windows drive-letter colons in `--format`
**Symptom:** `.batch/test-then-assertion-mutations.ps1 -Stack demoapp001` threw `Could not parse "json:F:\..."; wrap each part in double quotes if it contains a colon`.
**Root cause:** Cucumber 13's `splitFormatDescriptor` splits on unquoted colons.
**Fix:** Updated `.batch/test-then-assertion-mutations.ps1` to invoke `node node_modules/@cucumber/cucumber/bin/cucumber.js` directly with `"json:\"$resultPath\""` (tested on Windows; cross-platform safe on Linux).

### Local Python 3.13.1 `ensurepip` bundled `pip 24.3.1` with 7 CVEs
**Symptom:** Rebuilding `demoapp002/.venv` locally left `pip 24.3.1`, causing local `pip-audit` to report 7 advisories on `pip` itself while CI (Python 3.13.18 with `pip 26.3`) reported `0`.
**Root cause:** Local Windows Python 3.13.1 ships `pip 24.3.1` in `ensurepip`.
**Fix:** Upgraded local untracked `.venv` `pip` to `26.3` matching CI's Python 3.13.18 environment; `pip-audit` then reported `0` findings across 42 distributions.

### Local Windows `node_modules/@types/node` partial install corruption
**Symptom:** After incremental `npm install`, `npm run test:openapi` failed with `Cannot find module 'node:assert/strict'` because `node_modules/@types/node` had only 38 files (`test.d.ts` missing).
**Root cause:** Earlier interrupted `npm` operation left `node_modules/` incomplete.
**Fix:** Clean `npm ci` restored all 395 packages cleanly (`0` vulnerabilities, `12/12` OpenAPI contract tests passing).

---

## 5. Lessons Learned

- Running `.batch/test-then-assertion-mutations.ps1` locally on Windows after upgrading to Cucumber 13 caught a real platform-specific CLI breaking change (`splitFormatDescriptor`) that Linux CI alone would never have detected.
- Avoiding `Remove-Item package-lock.json` when upgrading npm devDependencies preserved prior `SUD-MAINT-01` lock resolutions and avoided introducing transitive drift.
- Keeping `test-p15-verdict-controls.ps1` container-aware (skipping `node`/`dotnet` sub-checks only when those tools are absent unless `-RequireNode` / `-RequireDotnet` is passed) lets the PowerShell-only `parity-checks` Compose service run cleanly while CI still enforces every Node and .NET control strictly.

---

## 6. Current State at End of Session

**Completed this session:**
- ✅ Concurrent `origin/main` (`972a4cb`, PR `#152`) sync preserved without regression.
- ✅ Approval record committed first (`5b11168`), `DR-053` recorded (`653f2cd`).
- ✅ WS-1 (`27fe9b9`), WS-2 (`b42f35a`), WS-3 (`03317e7`), WS-4 (`380d9e0`), WS-5 (`ee276eb`), and WS-6 implemented in isolated per-workstream commits.
- ✅ Native component/OpenAPI inventory refreshed (`117` TS / `12` OpenAPI / `34` Python / `32` C#); `0` vulnerabilities across npm, `pip-audit`, and NuGet.

**Left incomplete / deferred:**
- ⏸️ PR merge awaits explicit owner authority (`merge-authority: owner`).
- ⏸️ Closing superseded Dependabot PRs `#123, #124, #125, #143, #145, #148` deferred until after owner merge and verified green `main` CI (`SD-4`).
- ⏸️ Pre-existing Layer-2 Screenplay refactor bounded as `BACKLOG-112` / `SUD-MAINT-03` (`SD-2`); Low Risks 8 and 10 parked unallocated (`SD-3`).

**New backlog items generated:**
- `BACKLOG-107` to `BACKLOG-111` (allocated & resolved under `SUD-MAINT-02`), `BACKLOG-112` (`Open`, bounded follow-up `SUD-MAINT-03`).

---

## 7. Next Steps

1. Run full local verification suite (all 3 Stacks, 30/30 mutation kills per Stack, parity gates, P-15 controls, dependency audits, CI evidence checks, parity-page build/checks).
2. Push `maint/sud-maint-02-tranche-1` and open one consolidated unmerged PR targeting `main`.
3. Watch hosted GitHub Actions `ci.yml` (including `compose-verification`) and `dependency-audit.yml` until 100% green; then hand off to project owner for review and merge decision.

---

*End of Implementation Log*
