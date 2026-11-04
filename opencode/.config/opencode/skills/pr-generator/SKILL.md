---
name: pr-generator
description: Create GitHub pull requests from the current branch using a target-branch diff, documentation and changelog preparation, optional MCP task context, and GitHub CLI verification. Use whenever the user asks to create, open, or make a PR to another branch.
---

# PR Generator

Create a GitHub pull request from the current branch to a user-provided target branch. Use one branch diff as the primary source of truth across documentation, changelog, and PR generation.

## Workflow

### 1. Resolve the branches

Run:

```bash
git branch --show-current
```

Use the result as `SOURCE_BRANCH` and the branch named by the user as `TARGET_BRANCH`. If the user did not provide a target branch, ask for one before proceeding.

### 2. Ask about a related task

Ask whether a relevant task is related to the pull request unless the user already provided a task ID or explicitly said there is no task.

If the user provides a task ID:

- Use the connected task-management MCP tools to retrieve the task. Prefer an exact-ID lookup; use MCP search when the provider does not support direct lookup.
- If multiple task providers are available and the ID does not identify one clearly, ask which provider contains the task.
- Retrieve the task ID, title, URL, and the description, acceptance criteria, or status needed to explain its relationship to the pull request.
- If the task cannot be found, ask the user to verify the ID. Never invent task details.
- Use the task only as supporting context. The git diff remains the source of truth for claims about the implementation.

If there is no related task, continue without a task section.

### 3. Capture the full branch diff once

If the current session already captured the branch diff for the same target branch, reuse it. Otherwise, run:

```bash
git log --oneline {TARGET_BRANCH}..HEAD
git diff {TARGET_BRANCH}...HEAD --stat
git diff {TARGET_BRANCH}...HEAD
```

Read the complete output and reuse it across every remaining step. Do not switch to `gh pr diff` as the primary analysis source.

### 4. Run the pre-PR review

Invoke `pre-pr-review` with `TARGET_BRANCH` and the captured diff. Resolve its findings with the user before continuing. If it changed code, recapture the diff.

### 5. Prepare repository documentation

- Invoke `update-docs` with the captured diff before generating the pull request.
- Let `update-docs` invoke `write-doc` when documentation changes are needed.
- If the repository uses a `CHANGELOG.md` workflow, invoke `changelog-generator` with the same diff.
- If a decision file from `decision-log` exists, promote its lasting decisions as described below.
- Run these preparations in this order: `update-docs`, decision promotion, `changelog-generator` when applicable, then PR generation.

Promote decisions with lasting impact (architecture, external contracts, data model, operational policy) to permanent documentation:

1. For each candidate, choose the destination: an ADR through `adr-generator`, the repository's architecture or module docs through `write-doc`, or the team documentation repository when the project instructions or memory name one. Skip decisions that only matter for this PR.
2. Before creating anything, show the user each proposal: the decision, destination repository, file path, document type, and a short outline of the content. Ask for permission per document and wait for an explicit answer.
3. Create only the approved documents, following the destination repository's own conventions (language, format, build commands) from its agent instructions or README.
4. Commit in each repository following its commit rules. Ask before pushing a repository other than the current one.
5. Add `- **Promoted to:** {path or link}` to each promoted entry in the decision file.

*OBS:* If the repository uses a different version system(like towncrier), search for the related docs and use the repository version system.

### 6. Draft the pull request

Analyze the captured diff and prepare the final title and body before calling GitHub.

Build the `How this fits` section from the repository's architecture docs and the diff, so a reviewer unfamiliar with the area understands where the change sits before reading the decisions:

- Name the flow the change takes part in as a chain of components, from trigger to final effect.
- Mark which components the PR adds, changes, or removes.
- Link the architecture or module docs a reviewer should read for more context.
- Keep it to three to six lines. Describe only flows the diff touches; never invent components or flows the docs and code do not show.
- Omit the section for changes confined to one module with no effect on any flow, such as local refactors, typo fixes, or test-only changes.

Build the `Review guide` section from the diff and the `pre-pr-review` report, so the reviewer knows where to spend attention:

- **Start here:** one to three files that hold the core of the change, each with a few words on why.
- **Line review required:** every high-risk file from the `pre-pr-review` report, with its reason. Never drop a file from this list; if the author removed one during the pre-PR review, state that and the author's reason.
- **Skim:** generated files, lockfiles, renames, mechanical deletions such as removed legacy code or bundled datasets, and tests that mirror the implementation.
- **Out of scope:** what the PR intentionally does not cover, and where that work will happen when known.
- Omit an item when it has no content. Omit the whole section when fewer than three files changed and none is high risk.

Use this title format:

`[type]: [brief description]`

| Type | When to use |
|------|-------------|
| `feat` | New feature |
| `fix` | Bug fix |
| `refactor` | Code restructuring without behavior changes |
| `docs` | Documentation only |
| `chore` | Tooling, dependencies, or configuration |
| `perf` | Performance improvement |

Use the following body structure, including only sections with real content:

```markdown
## Summary
[Explain what the pull request does and why in one or two sentences.]

## Related task
[TASK-123: Task title](task URL)

[Summarize the relevant task context and explain how this pull request relates to it.]

## How this fits
[Trigger] → [component (changed)] → [component (new)] → [effect]

[One or two sentences on the role of the changed components in that flow.]

Context: [architecture doc](link)

## Decisions for human review
Full log: [`docs/decisions/{BRANCH_SLUG}.{PR_NUMBER}.md`](link to the file in the PR). Comment on the file to discuss a decision.

- **D1: [title]** ([tag]): [one-line decision and risk if wrong]
- **D2: [title]** ([tag]): [one-line decision and risk if wrong]

## Review guide
- **Start here:** `[path]` ([why])
- **Line review required:** `[path]` ([risk reason])
- **Skim:** `[path or pattern]` ([why it is safe to skim])
- **Out of scope:** [excluded work and where it will happen]

## Changes
- [Key change]
- [Key change]

## Implementation notes
[Explain non-obvious decisions, trade-offs, or alternatives.]

## Testing
- [Verification actually performed]
- [Edge cases actually covered]

## Notes for reviewers
[Call out uncertainties or anything a reviewer should know that the sections above do not cover.]
```

Include `Closes TASK-123` only when the retrieved task context and the diff show that the pull request completes the task. Otherwise, use a neutral task reference.

### 7. Create the pull request

Ask for the user's permission immediately before running the non-read-only GitHub command. After approval, run:

```bash
gh pr create --base {TARGET_BRANCH} --title "{TYPE}: {brief description}" --body "$(cat <<'EOF'
{DESCRIPTION}
EOF
)"
```

Save the PR URL from the output.

### 8. Verify the created pull request

```bash
gh pr view --json number,url,headRefName,baseRefName,changedFiles,additions,deletions
```

Use the response to confirm the PR was created against the intended target branch.

If a decision file exists:

1. Rename it with `git mv docs/decisions/{BRANCH_SLUG}.md docs/decisions/{BRANCH_SLUG}.{PR_NUMBER}.md`.
2. Replace `PR: pending` with the PR number.
3. Commit with `docs: link decision log to #{PR_NUMBER}`.
4. Ask for permission, then push.
5. Update the decision link in the PR body with `gh pr edit` after asking for permission.

## Rules

- Always write titles and descriptions in English.
- Base implementation claims on the actual git diff, not assumptions or task descriptions.
- Reuse the same captured diff across documentation, changelog, and PR generation.
- Never use `gh pr diff` as the primary analysis source when the branch diff is available.
- Omit placeholders and sections without real content.
- Skip `Added`, `Modified`, or `Removed` subsections when they have no content.
- Skip the `Files Changed` table when fewer than three files changed.
- Never invent tests, validation criteria, task details, or task relationships.
- Summarize decisions in the PR body only from the decision file; the file stays the source of truth.
- Base `How this fits` on the architecture docs and the diff; if the docs do not describe the flow, say so in the section instead of guessing.
- List high-risk files under `Line review required` even when the decision review covers them; decision review does not replace reading sensitive code.
