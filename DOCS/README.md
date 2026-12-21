# DOCS — Documentation Index

**Last Updated:** 2026-12-20
**Maintainer:** Project Lead / Development Team

> This is the master index for project documentation. Active governed docs and canonical templates are
> cross-referenced here. If you add a new document, update this index.

---

## Directory Structure

```
DOCS/
├── README.md                               <- This file (master index)
├── reference-architecture.md              <- Screenplay-BDD Reference Architecture v1.16
│
├── .analysis/                              <- Analysis and report-style documents
│   ├── README.md
│   ├── documentation-review-20260514T1100Z.md
│   ├── ref-arch-alignment_2026-05-14.md
│   ├── ref-arch-alignment_2026-05-15.md
│   ├── analysis-directory-naming-kebab-case-2026-05-16.md
│   ├── analysis-docs-subdirectory-cleanup-20260516.md
│   └── analysis-document-naming-kebab-case-20260516.md
│
├── .architecture/                          <- Cross-cutting architecture specs
│   ├── logging-design.md
│   ├── orchestration-design.md
│   ├── screenplay-parity-contract.md
│   ├── subject-app-contract.md
│   └── validation-boundaries.md            <- NEW (2026-06-13, DR-035)
│
├── .templates/                             <- Canonical template store (RA §10.5)
│   ├── decision-record.template.md        <- For decision-register.md entries
│   ├── changelog.template.md              <- For root CHANGELOG.md
│   ├── backlog.template.md                <- For DOCS/.planning/backlog.md
│   └── naming-conventions.template.md     <- For naming-conventions.md
│
├── .algorithm/                             <- Language-agnostic algorithm pseudocode
│   ├── README.md                           <- Algorithm directory guide
│   ├── sudoku-basic-solver.md    <- Core algorithm pseudocode + complexity
│   ├── naked-pairs.md            <- Naked Pairs algorithm spec (DR-041)
│   ├── x-wing.md                 <- X-Wing algorithm spec (DR-041)
│   └── sudoku-advanced-solver.md <- Advanced techniques reference
│
├── .design/                                <- Design & specification documents
│   ├── README.md                           <- Design directory guide
│   ├── advanced-solving-techniques.md <- Advanced techniques design & roadmap (DR-041)
│   ├── sudoku-solver-specification.md
│   ├── sudoku-solver-platform-specification.md
│   ├── audit-trail-feature.md
│   ├── orchestration-attempt-events.md
│   ├── rest-api-wrapper.md
│   ├── web-ui-solver-visualisation.md
│   ├── naming-conventions-design.md
│   └── screenplay-migration.md      <- NEW (2026-05-14)
│
├── .planning/                              <- Backlog, TODOs, prompt playbooks
│   ├── README.md
│   ├── backlog.md
│   ├── todo-audit-trail-feature.md
│   ├── todo-rest-api-wrapper.md
│   ├── todo-web-ui-solver-visualisation.md
│   ├── todo-hidden-singles-implementation.md
│   └── prompt-playbook-20260330T1645Z.md
│
├── .implementation-logs/                   <- Session implementation logs
│   ├── README.md
│   ├── 2026-01-30_initial-project-creation.md
│   ├── 2026-05-14_naming-conventions-and-testing.md
│   └── 2026-05-20_analysis-folder-migration.md
│
├── .howto/                                 <- Practical how-to guides
│   ├── README.md
│   └── debug-sudoku-solver.md
│
└── .review/                                <- Code review outputs and template
    ├── README.md
    ├── code-review-template.md
    ├── CODE_REVIEW_*/                         <- Every bundle is indexed below
    ├── 2026-05-18_reference-architecture-structural-review.md
    └── 2026-05-18_repository-structural-review.md
```

---

## Templates

Canonical template store — all document templates live here. Use a template before creating any new document of the corresponding type. Source of truth: `DOCS/.templates/`.

| Template | Governs | Phase |
|----------|---------|-------|
| [decision-record.template.md](.templates/decision-record.template.md) | `decision-register.md` entries | 0 |
| [changelog.template.md](.templates/changelog.template.md) | Root `CHANGELOG.md` | 0 |
| [backlog.template.md](.templates/backlog.template.md) | `DOCS/.planning/backlog.md` | 0 |
| [naming-conventions.template.md](.templates/naming-conventions.template.md) | `DOCS/.design/naming-conventions.md` | 0 |
| [readme.template.md](.templates/readme.template.md) | Root `README.md` | 0 |
| [stack-architecture.template.md](.templates/stack-architecture.template.md) | `[STACK]/docs/architecture.md` | 5 |
| [screenplay-guide.template.md](.templates/screenplay-guide.template.md) | `[STACK]/docs/screenplay-guide.md` | 5 |
| [qa-strategy.template.md](.templates/qa-strategy.template.md) | `[STACK]/docs/qa-strategy.md` | 5 |
| [stack-readme.template.md](.templates/stack-readme.template.md) | `[STACK]/docs/README.md` | 5 |
| [parity-contract.template.md](.templates/parity-contract.template.md) | `DOCS/.architecture/screenplay-parity-contract.md` | 6 |
| [subject-app-contract.template.md](.templates/subject-app-contract.template.md) | `DOCS/.architecture/subject-app-contract.md` | 6 |
| [algorithm.template.md](.templates/algorithm.template.md) | `DOCS/.algorithm/` algorithm docs | — |
| [implementation-log.template.md](.templates/implementation-log.template.md) | `DOCS/.implementation-logs/YYYY-MM-DD_*.md` | — |
| [code-review.template.md](.templates/code-review.template.md) | `DOCS/.review/CODE_REVIEW_*/` | — |
| [design-document.template.md](.templates/design-document.template.md) | `DOCS/.design/` design documents | — |
| [howto.template.md](.templates/howto.template.md) | `DOCS/.howto/` how-to guides | — |

> Legacy convenience copies may exist in dot-prefixed subdirectories, but the canonical templates are the lowercase files in `DOCS/.templates/`.

---

## Root-Level Governance Documents

The following documents MUST exist at the repository root per the Reference Architecture §10.1, §10.6, §10.9.

| Document | Purpose |
|----------|---------|
| [README.md](../README.md) | Project overview, quick-start |
| [CHANGELOG.md](../CHANGELOG.md) | Version history, notable changes |
| [decision-register.md](../decision-register.md) | Structural and process decisions (DR-001 onwards) |
| [naming-conventions.md](.design/naming-conventions.md) | Authoritative naming conventions for all code and docs (DR-001 + DR-019: stored in `.design/`) |

---

## Algorithm Documentation

Stored in [.algorithm/](.algorithm/) — language-agnostic pseudocode for every algorithm in the project.

| File | Purpose | Version |
|------|---------|---------|
| [sudoku-basic-solver.md](.algorithm/sudoku-basic-solver.md) | Unit Completion, Hidden Singles, Naked Singles pseudocode | v1.0 |
| [naked-pairs.md](.algorithm/naked-pairs.md) | Naked Pairs (Row, Column, Block subset elimination) | v1.0 (Approved, DR-041) |
| [x-wing.md](.algorithm/x-wing.md) | X-Wing (Row-based & Column-based 2D fish elimination) | v1.0 (Approved, DR-041) |
| [sudoku-advanced-solver.md](.algorithm/sudoku-advanced-solver.md) | Advanced techniques overview and higher-order reference | Reference |

---

## Design Documents

| Document | Purpose | Status | Version |
|----------|---------|--------|---------|
| [puzzle-generator.md](.design/puzzle-generator.md) | Sudoku puzzle generator, uniqueness oracle, difficulty grading, and API contract | Approved (DR-043) | v1.0 |
| [interactive-sudoku-tutor.md](.design/interactive-sudoku-tutor.md) | Interactive Sudoku Tutor surface and hint contract | Approved (DR-042) | v1.0 |
| [advanced-solving-techniques.md](.design/advanced-solving-techniques.md) | Advanced solving techniques design, ordering, and rollout | Approved (DR-041) | v1.0 |
| [sudoku-solver-specification.md](.design/sudoku-solver-specification.md) | Tech-agnostic solver spec (original core baseline) | Implemented | v1.0 |
| [sudoku-solver-platform-specification.md](.design/sudoku-solver-platform-specification.md) | Platform spec — core contract, deliberate extensions, parity rules, staged surfaces | Accepted (DR-034; merged via PR #18) | v1.1 |
| [audit-trail-feature.md](.design/audit-trail-feature.md) | Audit logging system | Implemented | v1.1 |
| [orchestration-attempt-events.md](.design/orchestration-attempt-events.md) | Cross-stack attempt-event contract and SUD-22 implementation plan | Approved (DR-037) | v1.0 |
| [rest-api-wrapper.md](.design/rest-api-wrapper.md) | Original REST API design | Historical proposal; implemented authority is OpenAPI | v1.0 |
| [openapi.yaml](../demo-apps/demoapp001-typescript-cypress/docs/openapi.yaml) | DEMOAPP001 endpoints, schemas and status codes | Implemented and executable (DR-035) | OpenAPI 3.0.3 |
| [web-ui-solver-visualisation.md](.design/web-ui-solver-visualisation.md) | Browser step-by-step visualisation | Implemented | v1.2 |
| [naming-conventions-design.md](.design/naming-conventions-design.md) | TypeScript naming standards | Adopted | v1.0 |
| [screenplay-migration.md](.design/screenplay-migration.md) | Screenplay pattern migration for tests | Approved | v1.0 |

---

## Planning & Backlog

| Document | Purpose |
|----------|---------|
| [backlog.md](.planning/backlog.md) | Product backlog, sprint tracking |
| [todo-csharp-screenplay-stack.md](.planning/todo-csharp-screenplay-stack.md) | C# Screenplay Stack implementation task list (COMPLETED) |
| [todo-docker-compose-local-development.md](.planning/todo-docker-compose-local-development.md) | Docker Compose local development task list (COMPLETED) |
| [todo-performance-benchmarking-suite.md](.planning/todo-performance-benchmarking-suite.md) | Performance benchmarking suite task list (COMPLETED) |
| [todo-advanced-solving-techniques.md](.planning/todo-advanced-solving-techniques.md) | Advanced solving techniques task list |
| [todo-puzzle-generator.md](.planning/todo-puzzle-generator.md) | Puzzle generator task list |
| [todo-interactive-sudoku-tutor.md](.planning/todo-interactive-sudoku-tutor.md) | Interactive Sudoku tutor task list |
| [todo-audit-trail-feature.md](.planning/todo-audit-trail-feature.md) | Audit Trail implementation task list (ARCHIVED) |
| [todo-rest-api-wrapper.md](.planning/todo-rest-api-wrapper.md) | REST API implementation task list (ARCHIVED) |
| [todo-web-ui-solver-visualisation.md](.planning/todo-web-ui-solver-visualisation.md) | Web UI implementation task list (ARCHIVED) |
| [todo-hidden-singles-implementation.md](.planning/todo-hidden-singles-implementation.md) | Hidden Singles implementation (COMPLETED) |
| [prompt-playbook-20260330T1645Z.md](.planning/prompt-playbook-20260330T1645Z.md) | AI session reproducibility guide |

---

## Implementation Logs

Chronological record of every development session.

| Log | Date | Scope |
|-----|------|-------|
| [2026-01-30_initial-project-creation.md](.implementation-logs/2026-01-30_initial-project-creation.md) | 2026-01-30 | Initial setup, solver algorithms |
| [2026-05-14_naming-conventions-and-testing.md](.implementation-logs/2026-05-14_naming-conventions-and-testing.md) | 2026-05-14 | Naming, constants, Cucumber test runner |
| [2026-05-20_review-output-location-migration.md](.implementation-logs/2026-05-20_review-output-location-migration.md) | 2026-05-20 | Review output location migration to `DOCS/.review/` |
| [2026-05-20_analysis-folder-migration.md](.implementation-logs/2026-05-20_analysis-folder-migration.md) | 2026-05-20 | Analysis/report documents grouped under `DOCS/.analysis/` |
| [2026-05-24_web-ui-visualisation-cleanup.md](.implementation-logs/2026-05-24_web-ui-visualisation-cleanup.md) | 2026-05-24 | Web UI visualisation cleanup |
| [2026-05-28_backlog-to-todo-plan-implementation.md](.implementation-logs/2026-05-28_backlog-to-todo-plan-implementation.md) | 2026-05-28 | Backlog-to-todo plan implementation |
| [2026-12-20_sud-maint-02-tranche-1-maintenance.md](.implementation-logs/2026-12-20_sud-maint-02-tranche-1-maintenance.md) | 2026-12-20 | `SUD-MAINT-02` Tranche 1 maintenance (WS-1 through WS-6; `BACKLOG-103`..`BACKLOG-111`, `DR-053`) |

---

## How-To Guides

| Guide | Topic | Difficulty | Time |
|-------|-------|-----------|------|
| [debug-sudoku-solver.md](.howto/debug-sudoku-solver.md) | VS Code debugging setup | Beginner | 15 min |

---

## Code Reviews

Reviews are snapshots: timestamped, immutable once written. The authoritative
review directory is `DOCS/.review/`; repository-root `.review/` is not used.

| Review | Reviewer | Date | Grade |
|--------|---------|------|-------|
| [CODE_REVIEW_CLAUDE_Sonnet_4_5__20260130T2040Z](.review/CODE_REVIEW_CLAUDE_Sonnet_4_5__20260130T2040Z/) | CLAUDE Sonnet 4.5 | 2026-01-30 | A- |
| [CODE_REVIEW_GPT_5_3_Codex__20260330T0000Z](.review/CODE_REVIEW_GPT_5_3_Codex__20260330T0000Z/) | GPT-5.3 Codex | 2026-03-30 | — |
| [CODE_REVIEW_CLAUDE_Opus_4_6__20260330T1630Z](.review/CODE_REVIEW_CLAUDE_Opus_4_6__20260330T1630Z/) | CLAUDE Opus 4.6 | 2026-03-30 | B+ |
| [CODE_REVIEW_CLAUDE_Sonnet_4_6__20260513T2217Z](.review/CODE_REVIEW_CLAUDE_Sonnet_4_6__20260513T2217Z/) | CLAUDE Sonnet 4.6 | 2026-05-13 | A- |
| [2026-05-18_reference-architecture-structural-review.md](.review/2026-05-18_reference-architecture-structural-review.md) | Codex | 2026-05-18 | — |
| [2026-05-18_repository-structural-review.md](.review/2026-05-18_repository-structural-review.md) | Codex | 2026-05-18 | — |
| [CODE_REVIEW_CLAUDE_v1_20260519T1948Z](.review/CODE_REVIEW_CLAUDE_v1_20260519T1948Z/) | CLAUDE | 2026-05-19 | A- |
| [CODE_REVIEW_COPILOT_v1_20260529T1610Z](.review/CODE_REVIEW_COPILOT_v1_20260529T1610Z/) | GitHub Copilot | 2026-05-29 | A+ |
| [CODE_REVIEW_GPT_5_3_Codex_v1_20260530T0823Z](.review/CODE_REVIEW_GPT_5_3_Codex_v1_20260530T0823Z/) | GPT-5.3 Codex | 2026-05-30 | — |
| [CODE_REVIEW_CLAUDE_Opus_4_8_v1_20260616T1546Z](.review/CODE_REVIEW_CLAUDE_Opus_4_8_v1_20260616T1546Z/) | CLAUDE Opus 4.8 | 2026-06-16 | — |
| [CODE_REVIEW_CLAUDE_Fable_5_v1_20260706T1048Z](.review/CODE_REVIEW_CLAUDE_Fable_5_v1_20260706T1048Z/) | CLAUDE Fable 5 | 2026-07-06 | A- |
| [CODE_REVIEW_CLAUDE_Fable_5_v2_20260718T0609Z](.review/CODE_REVIEW_CLAUDE_Fable_5_v2_20260718T0609Z/) | CLAUDE Fable 5 | 2026-07-18 | A |
| [CODE_REVIEW_CODEX_v1_20260723T2351Z](.review/CODE_REVIEW_CODEX_v1_20260723T2351Z/) | Codex | 2026-07-23 | B+ |
| [CODE_REVIEW_GEMINI_v1_20260807T1409Z](.review/CODE_REVIEW_GEMINI_v1_20260807T1409Z/) | Gemini | 2026-08-07 | A |
| [CODE_REVIEW_CODEX_v2_20260929T0633Z](.review/CODE_REVIEW_CODEX_v2_20260929T0633Z/00_CODE_REVIEW_CODEX_v2_20260929T0633Z.md) | Codex GPT-6 | 2026-09-29 | B |
| [CODE_REVIEW_CODEX_v3_20261105T0858Z](.review/CODE_REVIEW_CODEX_v3_20261105T0858Z/00_CODE_REVIEW_CODEX_v3_20261105T0858Z.md) | Codex GPT-6 | 2026-11-05 | B |
| [CODE_REVIEW_Claude_v2_20261105T1425Z](.review/CODE_REVIEW_Claude_v2_20261105T1425Z/00_CODE_REVIEW_Claude_v2_20261105T1425Z.md) | Claude Opus 5.5 | 2026-11-05 | Not graded |
| [CODE_REVIEW_Antigravity_Gemini_4_v1_20261213T1451Z](.review/CODE_REVIEW_Antigravity_Gemini_4_v1_20261213T1451Z/00_CODE_REVIEW_Antigravity_Gemini_4_v1_20261213T1451Z.md) | Antigravity Gemini 4 | 2026-12-13 | B+ |

---

## Analysis Reports

Stored in [.analysis/](.analysis/) — one-time assessments and alignment reports that are not code reviews or implementation logs.

| Report | Date | Topic |
|--------|------|-------|
| [documentation-review-20260514T1100Z.md](.analysis/documentation-review-20260514T1100Z.md) | 2026-05-14 | Documentation ecosystem review |
| [ref-arch-alignment_2026-05-14.md](.analysis/ref-arch-alignment_2026-05-14.md) | 2026-05-14 | Reference Architecture v1.1 alignment and migration report |
| [ref-arch-alignment_2026-05-15.md](.analysis/ref-arch-alignment_2026-05-15.md) | 2026-05-15 | Historical Reference Architecture v1.3 re-baseline report |
| [analysis-directory-naming-kebab-case-2026-05-16.md](.analysis/analysis-directory-naming-kebab-case-2026-05-16.md) | 2026-05-16 | Stack directory naming analysis |
| [analysis-docs-subdirectory-cleanup-20260516.md](.analysis/analysis-docs-subdirectory-cleanup-20260516.md) | 2026-05-16 | DOCS subdirectory cleanup analysis |
| [analysis-document-naming-kebab-case-20260516.md](.analysis/analysis-document-naming-kebab-case-20260516.md) | 2026-05-16 | Document naming migration analysis |

---

## Maintenance Notes

- When adding a document, update this index **in the same commit**
- Before creating any new document type, check `DOCS/.templates/` for a template first
- All algorithm docs must also be listed in [.algorithm/README.md](.algorithm/README.md)
- All analysis reports must also be listed in [.analysis/README.md](.analysis/README.md)
- All design docs must also be listed in [.design/README.md](.design/README.md)
- All code reviews must also be listed in [.review/README.md](.review/README.md)
- Implementation logs are append-only — never modify a completed log
- Any structural decision (new folder, new doc type, naming deviation) MUST produce a `decision-register.md` entry
