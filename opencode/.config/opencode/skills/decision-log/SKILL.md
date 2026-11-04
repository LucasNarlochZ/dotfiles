---
name: decision-log
description: Record the context-dependent decisions made while building a branch in a per-PR decision file that stays in the repository, so human review can focus on them. Use when starting work on a branch, when a non-obvious choice is made during implementation, or when the user asks to log or list decisions.
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: code-review
---

## What I do

Keep a per-branch decision file that lists only the decisions a human reviewer must judge: choices that depend on product, data, operational, or team context that code review cannot verify. The file is committed in the PR so reviewers can comment on each decision, and it stays in the repository after merge as a permanent, searchable record.

## Trigger

Any message like:
- "Log this decision"
- "Start a decision log for this branch"
- "What decisions have we made so far?"

Also apply it on your own during implementation whenever a choice matches the criteria in Step 2.

## Workflow

### Step 1: Locate or create the file

Use `docs/decisions/{BRANCH_SLUG}.md` while the PR does not exist yet, where `BRANCH_SLUG` is the current branch name with `/` replaced by `-`. Once the PR is open, the file is `docs/decisions/{BRANCH_SLUG}.{PR_NUMBER}.md`; `pr-generator` performs the rename. Match either name when looking for the file. Create it with this header when missing:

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

### Step 5: Treat merged files as history

- After merge, never edit a decision file of another PR. If a later branch changes a merged decision, log a new entry that names the superseded one, for example `Supersedes: docs/decisions/{OTHER_FILE}.md D2`.
- When a decision is promoted to an ADR or another doc, add `- **Promoted to:** {link}` to its entry.

## Rules

- Write entries in English.
- Log decisions when they are made, not reconstructed at PR time.
- Every entry must point to a `file:line` and have a verifiable `Check`.
- Never log a decision that the code does not implement; fix the code or the entry.
- The decision file is kept after merge; promotion to ADRs or other docs is done by `pr-generator` with the user's approval.
