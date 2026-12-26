# Sudoku Solver - Tech-Agnostic Design Specification

[![CI](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/workflows/ci.yml/badge.svg)](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/workflows/ci.yml)

> **A pedagogical project demonstrating clean architecture, test automation, and multi-stack implementations of the same design specification.**

**Platform specification:** v1.1 (authoritative) — see [sudoku-solver-platform-specification.md](DOCS/.design/sudoku-solver-platform-specification.md)
**Core solver baseline:** v1.0 — see [sudoku-solver-specification.md](DOCS/.design/sudoku-solver-specification.md)
**Date:** 2026-01-30T20:00Z (core baseline); platform v1.1 accepted 2026-06-12 (DR-034)

## Repository status

This repository is public. The
[2026-07-14 public-readiness audit](DOCS/.implementation-logs/2026-07-14_p07-public-readiness-audit.md)
records the technical evidence and owner decisions that preceded publication. Repository visibility
remains an owner-controlled GitHub setting; documentation changes do not change it.

## Development Workflow

  - **What is authoritative now?** Start with the [backlog](DOCS/.planning/backlog.md)
    for work status and the [plan index](DOCS/.implementation-plans/_index.md)
    for decisions. Resolve conflicts in the order below. Follow the
    [platform specification](DOCS/.design/sudoku-solver-platform-specification.md)
    and [shared features](features-shared/) before changing a Stack.
    A candidate, old worklist or previous handover grants no authority.
  - **Does the change need a plan?** For read-only investigation, planning,
    factual record updates, handovers or corrections that preserve meaning,
    record the exemption and reason. Existing checks still apply. For substantive
    work, copy the [plan template](DOCS/.templates/implementation-plan.template.md)
    to `DOCS/.implementation-plans/YYYY-MM-DD-short-title.md`, add a row to
    the existing index and present the full proposal. Stop for explicit
    owner approval of that version.
  - **May work start or continue?** Record the owner, version, scope, date
    and merge authority. Commit the approved plan and index before implementation.
    Check the latest decision on start, resume, each loop and before delegation.
    Stop on missing, stale, conflicting or withdrawn authority. If unattended,
    record the hold and the decision needed. For a material change, keep the
    original, link a new `-v2.md` plan in both directions and seek fresh approval.
  - **What proves delivery?** Run the [checks below](#workflow-checks).
    Show that a relevant failure is detected and that recovery passes.
    Record commands, counts, skips, limitations and rollback. Open a draft,
    inspect CI on that revision and obtain a separate owner decision for
    each merge. Verify the integrated revision and any deployment before
    dating delivery.
  - **What remains?** Append results and outstanding decisions to the plan's
    Outcome. Update its index row, link the [implementation logs](DOCS/.implementation-logs/)
    and leave a handover with the next check. See the
    [dependency repair handover](DOCS/.implementation-logs/2026-12-12_sud-maint-01-dependency-delivery.md)
    for an example. Ask the maintainer for private decision evidence when needed.

### Authority and plan status

In descending order, use the [decision register](decision-register.md),
[reference architecture v1.16](DOCS/reference-architecture.md),
[alignment analysis](DOCS/.analysis/ref-arch-alignment_2026-05-15.md),
[Stack documentation](demo-apps/demoapp001-typescript-cypress/docs/)
and [agent guide](CLAUDE.md#authority-order). DR-019 and DR-020 govern
layout and naming. Keep the existing `_index.md` and dot-prefixed folders.
Backlog items use only `Open`, `In Progress` or `Resolved`.

Track plan fields `approved` and `delivered` independently. Use `pending`
before each milestone starts, `in-progress` during review or delivery and
a quoted UTC date when achieved. Stop on `blocked`, `deferred`, `rejected`,
`cancelled` or `superseded`. Preserve earned dates and the reason for stopping.
Recheck authority before continuing.

### Workflow checks

Use PowerShell 7 and follow [CI](.github/workflows/ci.yml) for exact arguments,
coverage floors and report paths. Run Stack commands in their own directories.

  - [TypeScript](demo-apps/demoapp001-typescript-cypress/) uses Node 24.
    Run `npm ci`, then `npm run` for `build`, `lint`, `format:check`, `test:api`,
    `verify:openapi`, `test:coverage:ci` and `test:ci`. The Cypress-named
    directory runs the shared scenarios through Cucumber.js and Serenity/JS.
  - [Python](demo-apps/demoapp002-python-pytest/) uses a clean Python 3.13
    environment. Run `python -m pip install -c requirements-test.lock -e ".[test]"`,
    `python -m coverage run -m pytest tests/component`, the coverage reports
    and `python -m pytest` with CI's JUnit and Cucumber outputs.
  - [C#](demo-apps/demoapp003-csharp-specflow/) uses .NET SDK 10.
    Run `dotnet restore --locked-mode` and `dotnet test --no-restore` for
    the component and Reqnroll projects with CI's coverage and results options.

From the repository root, run `./.batch/run-parity-checks.ps1`. For each Stack,
use the CI sequence for `test-then-assertion-mutations.ps1`,
`invoke-dependency-audit.ps1` and `check-ci-evidence.ps1` under `.batch/`.
Keep the native results. Run `node --test tools/parity-page/tests/*.test.mjs`,
`node tools/parity-page/check-parity.mjs` and
`node tools/parity-page/build-page.mjs --out parity-page-dist`. Require the
three Stack jobs, results parity and the combined gate. The [weekly audit](.github/workflows/dependency-audit.yml)
is a separate check under DR-039 and DR-048.

Pull requests skip Pages publication. On main, check the deployed SHA,
[visualiser](https://gbrooks1970.github.io/gb.automation.smoketests.sudoku.poc/)
[parity page](https://gbrooks1970.github.io/gb.automation.smoketests.sudoku.poc/parity/)
and [Kanban board](https://gbrooks1970.github.io/gb.automation.smoketests.sudoku.poc/kanban/).
Withdraw a failing draft or propose a reviewed revert after integration.
Preserve the evidence and repeat affected checks.

### Kanban board

The board is generated from `DOCS/.planning/backlog.md` (DR-054). After changing an item's
status or the Summary counts, regenerate it from the repository root and commit it:

```bash
npx --yes portfolio-kanban-generator@1.3.0 --project gb.automation.smoketests.sudoku.poc --dialect status-table --backlog DOCS/.planning/backlog.md
```

Add `--check` to compare without writing. The `kanban` CI job runs that check.

## Overview

This repository contains:
1. **A comprehensive, tech-agnostic design specification** for a Sudoku solver
2. **Multiple implementations** of the same specification in different technology stacks
3. **Design documents** for extended features (audit trails, REST APIs)
4. **Test specifications** using Gherkin/BDD for behavior verification

The solver implements five deterministic Sudoku solving techniques:
- **Unit Completion** - Fills cells in rows/columns/blocks with only one empty space
- **Hidden Singles** - Finds where a digit must go within a unit
- **Naked Singles** - Finds cells that can only contain one digit
- **Naked Pairs** - Eliminates pair candidates in rows/columns/blocks
- **X-Wing** - Eliminates parallel line candidates in rows/columns

## Design-First Approach

This project follows a **specification-driven development** model:

```
    ┌──────────────────────────────────────┐
    │  Tech-Agnostic Design Specification  │  ← Single source of truth
    └────────────────┬─────────────────────┘
                 │
        ┌────────┴────────┬─────────────────┐
        ▼                 ▼                 ▼
   ┌──────────┐      ┌────────────┐      ┌──────────┐
   │TypeScript│      │   Python   │      │    C#    │  ← Multiple implementations
   │+ Cucumber│      │+ pytest-bdd│      │+ Reqnroll│
   └──────────┘      └────────────┘      └──────────┘
```

All implementations follow the same:
- Architecture patterns (SRP, clean architecture)
- Algorithm specifications (deterministic, logic-based)
- Component responsibilities (Solver, Orchestrator, Loader, Display)
- Behavior expectations (testable via Gherkin scenarios)

## Repository Structure

```
gb.automation.smoketests.sudoku.poc/
├── .batch/                                  # Parity and orchestration scripts
├── features-shared/                         # Canonical Gherkin feature store
├── DOCS/                                    # Tech-agnostic documentation
│   ├── .algorithm/                          # Algorithm specifications
│   ├── .architecture/                       # Cross-stack contracts
│   ├── .design/                             # Product and platform designs
│   ├── .planning/                           # Authoritative project backlog
│   ├── .review/                             # Historical review evidence
│   └── reference-architecture.md            # Multi-stack governance baseline
├── demo-apps/                               # Technology-specific implementations
│   ├── demoapp001-typescript-cypress/       # TypeScript + Node.js (Cucumber.js + Serenity/JS; stable legacy path)
│   │   ├── README.md                        # Implementation-specific guide
│   │   ├── app_src/                         # TypeScript source code
│   │   ├── tests/                           # Test specifications
│   │   └── puzzles.json                     # Test puzzle data
│   │
│   ├── demoapp002-python-pytest/            # Python + pytest-bdd implementation
│   └── demoapp003-csharp-specflow/          # C# + Reqnroll (stable legacy path)
├── decision-register.md                     # Structural/process decisions
└── README.md                                # This file
```

## Documentation

### Core Specifications

| Document | Purpose | Audience |
|----------|---------|----------|
| [sudoku-solver-platform-specification.md](DOCS/.design/sudoku-solver-platform-specification.md) | **Authoritative platform specification (v1.1)** — classifies the core contract, deliberate extensions, parity rules, and staged surfaces | Maintainers, reviewers, new stack authors |
| [sudoku-solver-specification.md](DOCS/.design/sudoku-solver-specification.md) | Core solver baseline (v1.0) — language-agnostic algorithmic specification | Developers implementing the core solver in any language |
| [sudoku-basic-solver.md](DOCS/.algorithm/sudoku-basic-solver.md) | Detailed algorithm descriptions with examples | Developers & educators |
| [BasicSudokuSolverLogic.feature](demo-apps/demoapp001-typescript-cypress/tests/features/BasicSudokuSolverLogic.feature) | BDD test scenarios (Gherkin) | QA & developers |

### Extended Feature Designs

| Document | Purpose | Status |
|----------|---------|--------|
| [audit-trail-feature.md](DOCS/.design/audit-trail-feature.md) | Audit trail logging system | Implemented across all three Stacks |
| [orchestration-attempt-events.md](DOCS/.design/orchestration-attempt-events.md) | Cross-stack attempt-event evidence contract (DR-037) | Implemented by SUD-22 |
| [rest-api-wrapper.md](DOCS/.design/rest-api-wrapper.md) | Historical REST API design proposal | Superseded as implementation authority by [OpenAPI](demo-apps/demoapp001-typescript-cypress/docs/openapi.yaml) (DR-035) |

## Demo Applications

> **Note on directory naming:** Directory names are stable legacy IDs: DEMOAPP001 uses Cucumber.js + Serenity/JS (no Cypress); DEMOAPP003 uses Reqnroll. See [naming-conventions.md](DOCS/.design/naming-conventions.md).

### DEMOAPP001: TypeScript + Node.js

**Status:** ✅ Implemented

**Tech Stack:** TypeScript, Node.js, ts-node, Express.js

**Quick Start:**
```bash
cd demo-apps/demoapp001-typescript-cypress
npm ci
npm start
```

**Features:**
- ✅ Five deterministic solving algorithms (Unit Completion, Hidden Singles, Naked Singles, Naked Pairs, X-Wing)
- ✅ CLI interface with grid visualization
- ✅ JSON-based puzzle loading
- ✅ Comprehensive test scenarios (Gherkin)
- ✅ Audit trail feature
- ✅ REST API wrapper with OpenAPI 3.0 contract
- ✅ Interactive Sudoku Tutor & Solve Visualiser Web UI

See [DEMOAPP001 README](demo-apps/demoapp001-typescript-cypress/README.md) for implementation details.

### DEMOAPP002: Python + pytest-bdd

**Status:** ✅ Implemented

**Tech Stack:** Python 3.13, pytest, pytest-bdd

**Quick Start:**
```bash
cd demo-apps/demoapp002-python-pytest
python -m pip install -c requirements-test.lock -e ".[test]"
python -m pytest
```

**Features:**
- ✅ Python solver implementation for the shared `@util` surface
- ✅ JSON-based puzzle loading
- ✅ Screenplay-style abilities, tasks, questions, and actor memory
- ✅ Shared canonical Gherkin scenarios via pytest-bdd

### DEMOAPP003: C# + Reqnroll

**Status:** ✅ Implemented

**Tech Stack:** C#, .NET 10 LTS, Reqnroll, NUnit

**Quick Start:**
```bash
cd demo-apps/demoapp003-csharp-specflow
dotnet restore --locked-mode
dotnet test --no-restore
```

**Features:**
- ✅ C# solver implementation for the shared `@util` surface
- ✅ JSON-based puzzle loading
- ✅ Screenplay-style abilities, tasks, questions, and actor memory
- ✅ Shared canonical Gherkin scenarios via Reqnroll

### Stack Capability Matrix

Core solver and BDD/Screenplay parity are **required** for every stack. Operational surfaces (REST
API, web UI) are **staged capability**: DEMOAPP001 (TypeScript) is the pioneer stack, and API/web
capability is on the **roadmap** for DEMOAPP002 (Python) and DEMOAPP003 (C#) — their current absence
is a staging decision, not a parity failure. See the authoritative matrix in the
[platform specification §6.1](DOCS/.design/sudoku-solver-platform-specification.md#61-stack-capability-matrix).

| Capability | DEMOAPP001 (TS) | DEMOAPP002 (Py) | DEMOAPP003 (C#) | Parity status |
|------------|:---------------:|:---------------:|:---------------:|---------------|
| Core solver | ✅ | ✅ | ✅ | Required |
| BDD/Screenplay parity (55 scenarios) | ✅ | ✅ | ✅ | Required |
| Audit trail | ✅ | ✅ | ✅ | Extension (all stacks) |
| CLI / grid display | ✅ | ➖ | ➖ | Staged (DEMOAPP001) |
| REST API | ✅ | 🛣️ | 🛣️ | Staged; roadmap for Py/C# |
| Web UI visualisation | ✅ | 🛣️ | 🛣️ | Staged; roadmap for Py/C# |
| Interactive Tutor | ✅ | 🛣️ | 🛣️ | Staged; roadmap for Py/C# |
| Puzzle Generator | ✅ | 🛣️ | 🛣️ | Staged; roadmap for Py/C# |
| Performance tooling | ✅ | ✅ | ✅ | Extension (all stacks) |

Legend: ✅ present · 🛣️ roadmap · ➖ not carried (no roadmap commitment).

### Repository-Level Commands

```powershell
.\.batch\run-parity-checks.ps1
.\.batch\run-performance-benchmarks.ps1
docker compose config
docker compose run --rm demoapp001-tests
docker compose run --rm demoapp002-tests
docker compose run --rm demoapp003-tests
docker compose run --rm parity-checks
docker compose --profile api up demoapp001-api
docker compose --profile benchmark run --rm performance-benchmarks
```

Performance results are reporting-only and are written to `.results/performance/`.
Docker runtime commands require Docker Desktop or another Docker Engine with Compose v2.

## Key Design Principles

### 1. Tech-Agnostic Specification
The [core design specification](DOCS/.design/sudoku-solver-specification.md) uses pseudocode and conceptual descriptions, allowing implementation in any language.

### 2. Clean Architecture (Simple, SOLID, Testable)

All implementations follow established software engineering principles:

**SOLID Principles:**
- **Single Responsibility Principle (SRP)** - Each component has one clear purpose
- **Open/Closed Principle** - Algorithms can be extended without modifying core logic
- **Dependency Inversion** - Components depend on abstractions, not implementations
- **Separation of Concerns** - Solver, Orchestrator, Loader, Display are independent

**Design Philosophy:**
- **KISS (Keep It Simple, Stupid)** - Straightforward implementations, no over-engineering
- **YAGNI (You Aren't Gonna Need It)** - Only implement what's specified, no premature features
- **Measured Test Pyramid** - Focused component contracts protect production seams, API/OpenAPI
  integration protects the pioneer HTTP surface, and BDD protects shared behaviour across all Stacks
- **REST/OpenAPI Alignment** - API designs follow RESTful conventions and OpenAPI standards

**Testing Approach:**
- **ISTQB Techniques** - Boundary value analysis, equivalence partitioning where valuable
- **BDD (Gherkin)** - Behavior-driven test scenarios for acceptance criteria
- **Unit Testability** - Each algorithm callable independently with deterministic results

The [current execution inventory (2026-10-07)](DOCS/.analysis/2026-10-07-component-execution-inventory.json)
records native test results: DEMOAPP001 has 117 component tests and 12 OpenAPI contract tests,
DEMOAPP002 has 34 component tests, and DEMOAPP003 has 32 component tests. Each Stack also runs the
canonical 55-scenario behaviour contract. Component coverage is enforced against deliberately
selected production scope using conservative floors. The retained percentages below are
historical measured baselines, with their capture dates beside each observation:

| Stack | Historical measured baseline | CI floor |
|---|---:|---:|
| TypeScript / Node 24 | 2026-07-27: 73.23% lines / 87.67% branches / 79.59% functions | 70% / 85% / 75% |
| Python 3.13 | 2026-07-27: 87.81% combined with branch collection | 85% combined |
| C# / .NET 10 | 2026-07-28: 86.03% lines / 84.91% branches | 80% / 80% |

Historical mutation observation (2026-07-28): the focused Node 24 trial killed all 10
loader/orchestrator mutations, including removal and reordering of the three original technique
calls. This is dated evidence, not a fresh mutation result. See
[coverage-and-mutation-policy-20260728.md](DOCS/.analysis/coverage-and-mutation-policy-20260728.md)
and DR-038 for scope, exclusions and threshold governance.

CI retains equivalent diagnostic evidence for seven days, even when a Stack fails:

| Artefact | Test results | Component coverage | Dependency audit |
|---|---|---|---|
| `demoapp001-ci-evidence` | Cucumber JSON + JUnit | LCOV + text summary | Node 24 lock-aware npm native output + common summary |
| `demoapp002-ci-evidence` | pytest JUnit + Cucumber JSON | Cobertura XML + text summary | Python 3.13 governed `pip-audit` native output + common summary |
| `demoapp003-ci-evidence` | NUnit component + Reqnroll TRX + Cucumber Messages NDJSON | Cobertura XML + text summary | .NET 10 locked NuGet native output + common summary |

Each job verifies its required files before upload, and `if-no-files-found: error` prevents an
empty evidence publication from appearing successful. The checker requires 19 evidence paths across
the three Stacks (6 TypeScript, 6 Python and 7 C#). `.batch/test-ci-evidence-contract.ps1` rejects
missing, empty, and malformed inputs across all 19 paths plus malformed Cucumber Messages controls
(59 distinct negative controls), without relying on a live Actions run.

DR-039 blocks each Stack for unexcepted high/critical findings, findings whose severity is unknown,
and audit-tool or registry outages. Temporary vulnerability/outage exceptions live only in
`.github/dependency-audit-policy.json`; exact scope, owner, reason, approver and dates are mandatory,
the maximum window is 14 days, and stale/expired policy fails closed. Historical remediation
(2026-07-28): `brace-expansion` GHSA-mh99-v99m-4gvg was patched at version 5.0.8 rather than excepted.
Current findings and exceptions are reported by the governed audit and its policy. The audit-only
[Dependency audit](.github/workflows/dependency-audit.yml) workflow (DR-048) also runs all three
Stack audits every Monday at 06:00 UTC, so an expired exception or a new advisory fails within a week
without waiting for a pull request; it cannot deploy Pages. GitHub disables scheduled workflows in a
public repository after 60 days without activity. See
[orchestration-design.md](DOCS/.architecture/orchestration-design.md) for commands and policy details.

**Code Quality:**
- **Minimal Comments** - Code should be self-documenting through clear naming
- **Pedagogical Comments** - Concise explanations only where algorithms or logic need clarity
- **Simple Design** - Avoid complexity; prioritize readability and maintainability

### 3. Testability
- **BDD scenarios** in Gherkin for behavior verification
- **Unit testable** algorithms (each can be called independently)
- **Deterministic** solving (same input always produces same moves)

### 4. Pedagogical Value (Learning and Teaching Effectiveness)

**Primary Audience:**
- **Mid-level QA Automation Testers** - Learning test automation patterns and BDD
- **Mid-level Software Engineers** - Implementing clean architecture and SOLID principles
- **Technical Educators** - Teaching algorithmic problem-solving and testing practices

**Documentation Approach:**
- **Comprehensive Design Specs** - Tech-agnostic specifications serve as learning blueprints
- **Pedagogical Code Comments** - Inline documentation explains *why*, not just *what*
- **Visual Diagrams** - Architecture diagrams, data flows, and algorithm examples
- **Technique Progression** - The orchestration order is Unit Completion, Hidden Singles, Naked Singles, Naked Pairs, then X-Wing

**Testing Patterns:**
- **AAA Pattern Consistency** - All tests follow Arrange-Act-Assert structure
- **BDD Scenarios** - Given-When-Then format for clear behavior specification
- **Gherkin Examples** - 55 scenarios per Stack (165 across all three; DEMOAPP001 = 55 scenarios / 309 steps) demonstrating comprehensive coverage
- **Test Pyramid** - Measured component contracts (fast), API/OpenAPI integration (medium), and
  cross-Stack BDD acceptance tests (broad behaviour evidence)

**Cross-References and Traceability:**
- **Canonical Source** - [sudoku-solver-platform-specification.md](DOCS/.design/sudoku-solver-platform-specification.md) (v1.1) is the authoritative platform specification; [sudoku-solver-specification.md](DOCS/.design/sudoku-solver-specification.md) (v1.0) remains the core solver baseline
- **Algorithm Details** - [sudoku-basic-solver.md](DOCS/.algorithm/sudoku-basic-solver.md) provides pseudocode and examples
- **Implementation Links** - Code comments reference specification sections for traceability
- **Test-to-Spec Mapping** - Each Gherkin scenario maps to specification requirements

**Transparency and Reasoning:**
- **Deterministic Logic** - Same input always produces same solving sequence
- **Audit Capability** - Each move has a logical justification (implemented across all three Stacks)
- **Step-by-Step Visibility** - Clear progression through solving techniques

## Solving Capabilities

The core solver applies Unit Completion, Hidden Singles, Naked Singles, Naked Pairs and X-Wing
in a repeatable order until no technique makes further progress. It returns `SOLVED` when the
grid is full. It returns `STUCK_ON_ADVANCED_LOGIC` when empty cells remain and none of the five
techniques makes further progress. A puzzle's difficulty label does not guarantee either outcome.

The core solver uses no backtracking or brute-force search. Techniques beyond those five, such as
Swordfish, XY-Wing and forcing chains, are outside its implemented scope. The generator's separate
solution-construction and uniqueness search do not extend the deterministic core solver.

## Contributing

When implementing in a new technology stack:

1. **Follow the specification** in [sudoku-solver-specification.md](DOCS/.design/sudoku-solver-specification.md)
2. **Create a new demo app folder** following the documented `demoappNNN-language-framework` convention
3. **Include a README** specific to that implementation
4. **Implement the Gherkin scenarios** from the test specification
5. **Maintain the same behavior** across all implementations

**Prerequisite for local parity gates:** the `.batch/*.ps1` parity and governance scripts (including `check-ra-header-currency.ps1`, `check-memory-key-parity.ps1`, `generate-feature-parity-report.ps1`, `check-step-text-parity.ps1`, `check-puzzles-parity.ps1`, `test-documentation-currency.ps1`, and `test-p15-verdict-controls.ps1`) run via PowerShell. To reproduce these gates locally you need [PowerShell (`pwsh`) 7+](https://github.com/PowerShell/PowerShell) installed; CI runs them on `ubuntu-latest` with `pwsh` preinstalled. A pure Node/Python/C# toolchain alone is not sufficient to run the parity checks.

## License

[ISC](LICENSE) — © 2026 Gary Brooks.

The root licence covers the original specifications, implementations, tests, tooling, and
documentation across all three technology stacks. Third-party packages and container images retain
their respective licence terms.

## Questions or Feedback?

- 📖 Start with the [Design Specification](DOCS/.design/sudoku-solver-specification.md)
- 🧩 See [Algorithm Details](DOCS/.algorithm/sudoku-basic-solver.md) for technique explanations
- 💻 Check [DEMOAPP001 README](demo-apps/demoapp001-typescript-cypress/README.md) for implementation example
