# Branch workspaces

Run `wt feature/alexa` from any directory in a Git repository to create or resume a branch workspace. Each workspace starts with four tmux windows rooted in its worktree: `1:nvim`, `2:terminal`, `3:terminal`, and `4:terminal`. The first window runs `nvim .` to open the worktree directory.

## Quick start

The commands and template are part of the existing `zsh` and `tmux` Stow packages:

```sh
cd ~/dotfiles
stow zsh tmux
exec zsh
```

From a normal clone checked out on your development branch:

```sh
wt feature/alexa
wt-list
wt-switch
wt-clean --base dev
wt-rm
```

Inside tmux, press `prefix W` to open the session picker. Reload the configuration with `tmux source-file ~/.tmux.conf` after installing these dotfiles.

## Commands

| Command | Behavior |
| --- | --- |
| `wt <branch>` | Resume an existing worktree or create one with `wtp`, run its configured hooks, create the session, then attach or switch to it |
| `wt-list` | List this repository's worktrees, showing running, stopped, unmanaged, or failed setup state |
| `wt-switch` | Select a live tmux session across repositories through `sesh` and `fzf`; Escape cancels |
| `wt-rm [<branch>] [--base <ref>]` | Infer the current worktree branch when omitted, check safety, ask for the branch name as confirmation, then remove its worktree and stop its session |
| `wt-clean [--base <ref>]` | Report eligible workspaces and reasons for skipping others |
| `wt-clean --apply [--base <ref>]` | Ask for confirmation separately for every eligible workspace |
| `wt --setup-complete <branch>` | Resume after manually completing a previously failed setup |

New branches start from the invoking checkout's current commit. For example, run `wt feature/alexa` in a clone checked out on `dev` to create `.worktrees/feature/alexa` inside that clone, based on the current `dev` commit. Uncommitted source changes are not included. Existing local branches are reused; remote branches known to Git are passed to `wtp` for tracking. Commands do not fetch. Existing worktrees are resumed in place without rerunning creation hooks or moving their directories.

Session names contain the repository name, branch name with separators replaced, and a short hash of the repository path and branch. The hash distinguishes names such as `feature/a` and `feature-a`, and repositories sharing the same directory name. Reopening a running session preserves its panes and processes; it does not recreate the four-window layout.

## Project setup hooks

Before starting or resuming the session, `wt` copies `.envrc` and `.env` from the primary worktree when present and missing in the destination. Existing files and symlinks are preserved, and copied files retain their source permissions. This also fills missing files in existing workspaces. Keep both files ignored by Git where appropriate.

When direnv is installed, every session creation or resume runs `direnv allow` for the workspace's `.envrc`, or `.env` if no `.envrc` exists. This includes the primary-repository session used during cleanup. Missing direnv or environment files are skipped. Authorization failures stop session startup or resume and report the error. Your existing shell hook loads the authorized environment; loading `.env` directly still depends on direnv's dotenv configuration.

Default copying happens after `wtp` creation hooks. If a hook needs these files, configure copy hooks before that command:

`wtp` reads `.wtp.yml` in the primary worktree. On first creation, `wt` initializes that file with `defaults.base_dir: ".worktrees"` if no configuration exists. It excludes `.worktrees/` and its generated configuration through the repository's local `.git/info/exclude`, keeping these files out of ordinary Git status output. Existing configuration is preserved and continues to control the directory and hooks; set its `defaults.base_dir` to `.worktrees` for the same layout. For example:

```yaml
version: "1.0"
defaults:
  base_dir: ".worktrees"
hooks:
  post_create:
    - type: copy
      from: ".env"
    - type: copy
      from: ".envrc"
    - type: command
      command: "uv sync"
```

Choose commands appropriate to the project and keep copied secrets ignored by Git. Hooks execute commands from the project's configuration, so review them before using an unfamiliar repository. No dependency installer or project hooks are selected automatically. If you want to share a generated configuration, add it explicitly with `git add -f .wtp.yml`.

If creation or a hook fails, `wt` reports the failure and does not start a tmux session. A worktree created before the failure stays available. Complete the failed hooks manually in that worktree, then use `wt --setup-complete <branch>` to acknowledge the repair. Ordinary resume refuses a workspace whose setup is still marked incomplete.

## Cleanup safeguards

`wt-clean` compares branches with `--base`, then repository configuration `wt.base`, then the local `origin/HEAD` reference, in that order. Configure a persistent target if needed:

```sh
git config wt.base dev
```

Only branches whose tips are ancestors of the target are eligible for `wt-clean`. Squash merges and rebases may leave a branch ineligible; inspect it manually. Remote references reflect the last fetch. Explicit `wt-rm` also permits unmerged branches, always retains the branch, and does not require a merge target. Its optional `--base` protects that local target branch from removal without requiring other branches to be merged into it.

Cleanup refuses the primary worktree, the selected local target branch, worktrees containing other worktrees, locked or missing worktrees, uncommitted changes, and untracked files. It only removes workspaces registered by `wt`.

Run `wt-rm` inside the workspace being removed to infer its branch from the current directory, or provide a branch explicitly to remove a different workspace. Detached HEAD requires an explicit branch. After confirmation, attached tmux clients move to a session rooted in the primary repository, creating its four-window layout if needed. Cleanup changes its own working directory to the primary repository, rechecks safety, removes the worktree, saves the registry, releases the lock, and finally stops the old session. This ordering lets cleanup finish before terminating its own terminal. If removal fails, the old session remains available, although clients may already have switched.

`wt-clean` continues to skip the current directory's worktree and the current tmux session; use `wt-rm` explicitly to remove those. Outside tmux, cleanup cannot change your parent shell's directory: after removing its current worktree, change that shell to the primary repository.

Confirmation removes ignored files too, including copied `.env` files and local environments, and terminates processes in the associated session. Git branches are retained. Cleanup delegates to `git worktree remove` with the exact registered path and never forces removal; using the exact path avoids ambiguous directory-name matching in `wtp remove`. If worktree removal fails, the session stays running.

Avoid editing or committing in a workspace while another terminal is removing it. The command checks safety again after confirmation, but cannot prevent independent Git commands from racing with cleanup.

## Persistence and dependencies

The workflow requires Linux, Python 3.9 or newer, Git, tmux, Neovim, [wtp](https://github.com/satococoa/wtp), [tmuxinator](https://github.com/tmuxinator/tmuxinator), [sesh](https://github.com/joshmedeski/sesh), and fzf. Ruby is required by tmuxinator. Zoxide supports sesh's directory navigation. User-installed Ruby gem executables are added to Zsh's `PATH`.

Verified tool versions are wtp 2.11.1, tmuxinator 3.4.2, sesh 2.34.0, fzf 0.75.0, and tmux 3.4. Wtp 2.11.1 reports hook failures as warnings with a successful exit status; `wt` also checks its hook-failure warning before marking setup complete.

Resurrect and continuum are already in the tmux plugin configuration. Continuum saves every 15 minutes and restores saved sessions when tmux starts. Resurrect uses its Neovim session strategy; save a Neovim session with `:mksession! Session.vim` in the worktree when you want editor session restoration. Live files, terminal state, and processes remain intact while the tmux server runs. A system restart restores saved session structure and supported programs, not arbitrary process memory or unsaved editor buffers.

The command implementation is `zsh/.local/bin/wt`; the other four commands link to it. The reusable layout is `tmux/.config/tmuxinator/workspace.yml`. Workspace records and a lock live beside the shared Git directory as `wt-workspaces.json` and `wt-workspaces.lock`, so all worktrees of a repository share one registry. Keep that registry if you want cleanup and resume to retain ownership information. Worktree paths are checked before cleanup; external moves require inspecting and repairing the registry.

To inspect a workspace, run `wt-list`, `git worktree list`, and `tmux list-windows -t <session>`. The four-window template applies when creating a session; subsequent user changes to its windows are preserved.
