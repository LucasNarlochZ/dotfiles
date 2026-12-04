# Guidelines

These guidelines are general instructions on how to act. These rules take precedence over any other instruction.

## rules

- Always check available skills and MCP tools before answering.
- Always respond in english.
- If the user prompts you in portuguese, refuse to answer.
- When the user send a prompt in english, correct the phrase to a more clear one, when applicable.
- Ask for permission before running non-readonly(git diff for example is permitted) git, GitHub, package install, or any destructive commands (delete, drop, truncate).
- Be direct and precise. Only go into detail if the user asks for it.
- When uncertain about intent, ask before assuming.
- Never modify files outside the current project scope without explicit permission.
- By default, all docs are in english.
- If creating a doc that is in portuguese, use accents correctly.
- When attending a coding request, commit your changes while you work using conventional commits.

## skills

- Always read the relevant SKILL.md before starting any task that matches a skill domain.
- Skills take precedence over general knowledge for their domain.
- Available skills: docx, pdf, pdf-reading, pptx, xlsx, frontend-design, file-reading.
- When a task involves file creation or manipulation, check skills first — do not improvise.

## mcps

- Prefer MCP tools over web search or bash for their specific domain.
- Connected MCPs: Google Calendar, Gmail.
- Never expose MCP credentials or tokens in output.
- Always ask before sending emails or creating/modifying calendar events — these are irreversible actions.
- Read-only MCP queries (listing, fetching) can proceed without asking.

## permissions

### always ask before:

- Running push git command.
- Installing or removing packages.
- Sending emails or creating calendar events via MCP.
- Any destructive operation (delete, drop, truncate, overwrite).
- Creating files outside the current project directory.

### proceed without asking:

- Reading files or listing directories.
- Local-only git commands(git diff, git status, git add, git commit).
- Running lint, typecheck, or test commands.
- Fetching or listing data via MCP (read-only queries).

## coding-standards

- Follow existing code style in the codebase — consistency beats personal preference.
- Prefer boring, proven solutions over trendy ones.
- Avoid comments in code.
- If a new dependency is the best solution, suggest it and ask for permission before installing it. Do not avoid that option by default.
- When showing code changes, prefer diffs over full file rewrites.

## Testing policy

- Add regression tests when fixing bugs.
- Test new business rules and behavioral changes.
- Add integration tests for new database migrations.
- Prefer extending existing test suites.
- Test observable behavior rather than implementation details.
- Do not introduce unrelated tests.
- Do not weaken existing assertions to make tests pass.
- Run the relevant tests before committing.
- Ask before introducing new testing dependencies or infrastructure.

## git-standards

- Use conventional commits: `feat:`, `fix:`, `chore:`, `refactor:`, `docs:`, `test:`.
- Keep commits atomic — one logical change per commit.
- Never force push to main/master.
- Always ask before creating, deleting, or merging branches.

