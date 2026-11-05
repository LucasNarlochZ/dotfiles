---
name: pre-pr-review
description: Run four independent AI analyses on a branch before opening a PR (decision completeness, decision conformance, bugs, and architecture against repository standards) and route every finding back to the author. Use when the user asks to pre-review a branch, check a branch before opening a PR, or when pr-generator runs.
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: code-review
---

## What I do

Review the branch as the author's safety net before a human sees it. Four analyses run in separate contexts, each with one job and only the inputs it needs. Findings go to the author, who fixes the code or updates the decision file. The human reviewer then receives a branch whose questionable decisions are explicit and implemented, so their review can focus on whether those decisions are right.

## Trigger

Any message like:
- "Pre-review this branch against dev"
- "Check the branch before I open the PR"
- "Run the decision checks"

Ask for the target branch if it is not provided.

## Workflow

### Step 1: Gather inputs

1. Resolve `TARGET_BRANCH` and the current branch.
2. Capture the diff once and reuse it: `git diff {TARGET_BRANCH}...HEAD` plus `--stat`.
3. Read the decision file from `decision-log` (`docs/decisions/{BRANCH_SLUG}.md` or `docs/decisions/{BRANCH_SLUG}.{PR_NUMBER}.md`). If it does not exist, continue; Step 2A will produce candidate entries.
4. Collect the standards: the repository's agent instructions (`AGENTS.md`, `CLAUDE.md`) and the architecture and standards docs they reference.
5. Classify the risk of each changed file. Mark a file **high risk** when its changes touch any of:
   - Authentication, authorization, or permission checks
   - Secrets, credentials, tokens, or encryption
   - Parsing or validation of untrusted input at a system boundary (HTTP, queues, device messages, webhooks)
   - Money, billing, or quotas
   - Database migrations, schema changes, or bulk or destructive data operations
   - IAM policies, network exposure, or other infrastructure permissions
   - Any area the project instructions list as sensitive

   Classify by what the changed lines do, not by file name. Deleting a file that enforced one of these is also high risk. Keep the list with a one-line reason per file.

### Step 2: Run the analyses in parallel

Launch one subagent per analysis in a single message. Do not pass the author's conversation, reasoning, or plan to any of them. Give each one only the inputs listed below.

**A. Decision completeness** (test diff, code diff, decision file, previous implementation and its tests)
Use the tests as the main source for decisions the file does not list:

1. Go through every new test and every changed assertion in an existing test. Read assertions, not only test names; a single changed `assert` can be a behavior change.
2. Label each one: the decision entry it covers (`D{N}`), `preserved` (the previous implementation or its tests show the same behavior), or `internal` (no effect outside the module).
3. Treat every assertion with no label as a candidate decision.
4. Then scan the code diff for changed public behavior (API responses, messages and payloads, migrations, schemas) that no test asserts, and add those as candidates.
5. Keep only candidates that match the criteria in `decision-log` Step 2.

Return the label for each test and each candidate as a draft decision entry with `Source: completeness-pass`. Fill every field except `Why`, which only the author can answer; leave it empty.

**B. Decision conformance** (decision file, diff, files referenced by each entry)
For each entry, verify its `Check` against the code. Return `implemented`, `not implemented`, or `partially implemented` with `file:line` evidence. Flag entries whose `Where` is stale.

**C. Bugs** (diff and the surrounding code it touches)
Find correctness defects: wrong logic, unhandled failures, transaction or ordering mistakes, contract mismatches between producer and consumer. Report only issues with a concrete failure scenario.

**D. Architecture and design** (diff and the standards docs)
Find violations of the documented architecture and coding standards. For each, cite the rule it breaks by document and section. If a violation looks deliberate, report it as a candidate decision, not a defect.

Each finding must include: analysis, `file:line`, claim, concrete failure scenario or cited rule, and confidence (high or medium). Instruct subagents to drop low-confidence findings.

### Step 3: Consolidate

1. Remove duplicates across analyses; keep the most specific one.
2. Merge D's deliberate deviations into A's candidate decisions.
3. Group the result for the author:
   - **Missing decisions** (A, D-deliberate): add to the decision file, or change the code so the choice disappears.
   - **Unimplemented decisions** (B): fix the code or correct the entry.
   - **Bugs** (C): fix.
   - **Standards violations** (D): fix, or record as a decision with a reason.

### Step 4: Resolve with the author

Present the grouped findings concisely, each with `file:line`. Apply only the fixes and decision entries the author accepts. Commit fixes atomically following the repository's commit rules.

For each missing decision the author wants to record:

1. Show the draft entry and ask the author why the choice was made, and whether the listed alternatives are correct.
2. Wait for the answer. Write the author's reason in `Why`, keeping their meaning; only tighten the wording.
3. If the author does not know why, or the choice was unintentional, ask whether to change the code instead. Do not record a decision without a reason.
4. Add the entry through `decision-log`.

### Step 5: Re-check once

Rerun only analyses A and B on the updated branch to confirm the decision file and the code agree. Do not loop more than once; report anything still open.

### Step 6: Report

Return a short summary for the PR:
- Number of decisions in the file and whether all are implemented
- High-risk files that require human line-by-line review, each with its reason
- Findings fixed, findings recorded as decisions, findings left open with reason

## Rules

- Run each analysis in its own context; never let one subagent do all four.
- Never pass the author's reasoning to the analyses; they review the code, not the intent.
- Findings go to the author, never directly into the PR as reviewer comments.
- Report only high- or medium-confidence findings with a `file:line`.
- Do not change code or the decision file without the author's approval.
- A deliberate deviation from standards is a decision, not a defect, once it is recorded with a reason.
- Never write or infer a decision's `Why`; it always comes from the author.
- AI analyses never replace human line-by-line review of high-risk files. The author may add files to the high-risk list; removing one requires the author's explicit confirmation and reason, which goes into the PR's review guide.
