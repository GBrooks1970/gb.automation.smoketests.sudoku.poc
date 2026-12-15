---
version: 1
created: YYYY-MM-DDTHH:MMZ
updated: YYYY-MM-DDTHH:MMZ
project: gb.automation.smoketests.sudoku.poc
type: implementation-plan
item: item-reference
status: proposed
approved: in-progress
delivered: pending
language: en-GB
---

<!--
For the owner, engineers and agents. Read the [development workflow](../../README.md#development-workflow).
Use the existing DOCS/.implementation-plans/_index.md and the DR-019 and DR-020
paths. Save the full proposal as DOCS/.implementation-plans/YYYY-MM-DD-short-title.md.
Replace the example fields and prompts. Use a stable item or backlog ID. Keep
the original UTC presentation time in `created`. Refresh `updated` and bump
the index version at each transition. Use the table below for plan status.
Backlog vocabulary remains Open, In Progress or Resolved.

| Event | status | approved | delivered |
|---|---|---|---|
| Draft | draft | pending | pending |
| Presented for review | proposed | in-progress | pending |
| Explicit owner approval | approved | "YYYY-MM-DD" | pending |
| Work after approval commit | in-progress | "YYYY-MM-DD" | in-progress |
| Verified integrated delivery | implemented | "YYYY-MM-DD" | "YYYY-MM-DD" |

Add approved-by and merge-authority when approved. Record the exact decision
with the maintainer and a role-based summary here. Commit this plan and index
before implementation. Verify authority on start, resume, each loop and before
delegation. Stop if evidence is missing, stale, withdrawn or conflicting.
Record unattended holds and the next decision. On blocked, deferred, rejected,
cancelled or superseded keep earned dates and explain the stop.

Preserve the approved body. Append evidence to Outcome. For a material change
increment version, save a new -v2.md file, add Changes in v2, and index both.
Set supersedes in the new plan to the original filename and superseded-by in
the old plan to the new filename. Add reciprocal Markdown links. Obtain fresh
approval and commit the replacement first. Keep each merge owner-controlled.
After verification add delivered-by, pull-request and merge-commit where
applicable. Keep language last. Delete this comment from the written plan.
-->

# [Item and title]

**Goal.** [Describe the result and the rule or gate it serves.]

  - What is in scope and what is excluded?
  - What observable result will establish acceptance?

## Evidence gathered before planning

[Record the revision, environment and read-only checks, surveys or experiments.
State what each showed and confirm that planning did not alter the implementation.]

| Finding | Consequence for the plan |
|---|---|
| [Finding] | [Design constraint] |

## Proposed design

[Describe current and intended behaviour, affected Stacks, interfaces, data flow,
alternatives, risks and mitigations. Follow the local authority order. Identify
any structural decision required in the decision register before closure.]

## Steps

1. [Start with the specifications and canonical features. Identify affected
   copies or explain why they remain unchanged.]
2. [List each file, pin, ordered action and check, including evidence paths.]

## Verification

Use the [workflow checks](../../README.md#workflow-checks).
[Specify prerequisites, commands and directories, expected results, a control
that must fail and proof of recovery. Cover Stack evidence, audits, parity,
CI and publication as applicable.]

## Delivery

[Identify the branch, draft PR, owner merge decision, integration and deployment
checks, record updates and any separately authorised follow-up.]

## Rollback

[How will the change be withdrawn or reverted, and how will recovery be verified?]

## Decisions put to the owner

  - Which version and scope may proceed?
  - Which checks and risks are accepted?
  - Who may implement, publish and approve each merge?

| Decision | Options | Recommended | Owner's answer and UTC date |
|---|---|---|---|
| [Choice] | [Alternatives] | [Recommendation] | [Pending or decision] |

## Owner authorisation

[After approval, replace this prompt with a blockquoted public summary.
Identify the owner by role, UTC date, approved version, scope, conditions
and who may merge. Keep the original decision with the maintainer.]

## Outcome

[Append the actual changes, deviations, commands, counts, failures, skips and
limitations. Link the implementation log, PRs, commits, CI, deployment evidence
and handover. State unresolved decisions and the next check. Update the index.]
