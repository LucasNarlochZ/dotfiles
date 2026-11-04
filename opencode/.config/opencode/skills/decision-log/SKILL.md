---
name: decision-log
description: Record the context-dependent decisions made while building a branch in a per-branch decision file, so human review can focus on them, and finalize the file before merge. Use when starting work on a branch, when a non-obvious choice is made during implementation, or when the user asks to log, list, or finalize decisions.
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: code-review
---

## What I do

Keep a per-branch decision file that lists only the decisions a human reviewer must judge: choices that depend on product, data, operational, or team context that code review cannot verify. The file is committed in the PR so reviewers can comment on each decision, and it is removed before merge after lasting decisions are promoted.

## Trigger

Any message like:
- "Log this decision"
- "Start a decision log for this branch"
- "What decisions have we made so far?"
- "Finalize the decision log before merge"

Also apply it on your own during implementation whenever a choice matches the criteria in Step 2.

## Workflow

### Step 1: Locate or create the file

Use `decisions/{BRANCH_SLUG}.md` at the repository root, where `BRANCH_SLUG` is the current branch name with `/` replaced by `-`. Create it with this header when missing:

```markdown
# Decisions: {BRANCH_NAME}

PR: pending
Spec: {link to the agreed spec or design doc, or "none"}
```

If the repository has a spec or design doc for this work, log only decisions that are missing from it or that change it.

### Step 2: Decide whether a choice belongs in the log

Log a choice when it is one of:
- A behavior change compared to the previous implementation
- A failure or error-handling policy (fail the batch, skip and log, retry, accept partial delivery)
- A default, feature flag, schedule, or per-environment infrastructure setting
- An assumption about production data (fields populated, invariants holding)
- An external contract (message shape, API payload, topic, shadow key)
- A deliberate deviation from the repository's documented standards
- A scope exclusion that a reviewer might expect to be included

Do not log naming, mechanical refactors, formatting, or anything enforced by lint, typecheck, or tests.

### Step 3: Write the entry

Append one entry per decision:

```markdown
## D{N}: {short title}

- **Decision:** {what was chosen}
- **Alternatives:** {what was rejected}
- **Why:** {reason, including context a reviewer may not have}
- **Risk if wrong:** {concrete consequence}
- **Where:** `{path}:{line}`
- **Tag:** behavior | data | ops | contract | architecture | scope
- **Check:** {a verifiable statement, ideally the name of a test that enforces it}
- **Source:** author | completeness-pass
```

Write `Check` as an assertion that another agent can verify against the code, such as "a device without coordinates is skipped and logged; the batch continues".

### Step 4: Keep it reviewable

- Keep at most 10 entries. If there are more, tell the user the branch is probably too large and suggest splitting it.
- Order entries by risk if wrong, highest first.
- Update an entry in place when the decision changes during review; do not append a contradicting one.
- Commit the file with `docs: update decision log` while working, following the repository's commit rules.

### Step 5: Finalize before merge

When the user says the PR is approved or asks to finalize:

1. For each entry with lasting impact (architecture, contracts, data model, operational policy), propose where it should live: an ADR through `adr-generator`, the repository architecture docs, or the team docs repository. Ask before writing.
2. Write the approved promotions.
3. Delete the decision file and commit with `chore: remove decision log for #{PR_NUMBER}`.

## Rules

- Write entries in English.
- Log decisions when they are made, not reconstructed at PR time.
- Every entry must point to a `file:line` and have a verifiable `Check`.
- Never log a decision that the code does not implement; fix the code or the entry.
- The decision file never reaches the target branch; it is removed before merge.
