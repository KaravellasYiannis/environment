---
name: sync-dotfiles
description: Sync the current Omarchy branch in the environment dotfiles repo from origin/omarchy, then pull and rebuild the native tools deployed through its existing symlinks. Use when asked to bring over Omarchy branch changes or refresh the dotfiles and their binaries together.
---

# Sync dotfiles

Work in `~/devel/environment`. Keep the current branch checked out. Read `AGENTS.md` and load the Omarchy skill when handling desktop configuration.

## Bring over Omarchy changes

1. Inspect the current branch, staged and unstaged diffs, and tracked files under `home/`. Fetch `origin`, then compare the current branch and `origin/omarchy` from their merge base. If the current branch already contains the upstream changes, continue with the tool refresh.
2. Resolve incoming changes in a temporary worktree when the live checkout is dirty or the branches conflict. Back up affected files before updating live symlink targets. Preserve existing local edits, staged work, and branch-specific settings such as the ARM Markdown preview host and remote clipboard integration. Keep the Ghostty theme include and shader configuration. Resolve binary conflicts with native builds rather than taking the upstream binary.
3. Keep the incoming behavior when adapting machine-specific paths. Check the actual plugin checkouts before relying on them. If the Neovim config uses `scope.fallback` from `KaravellasYiannis/indent-blankline.nvim`, use the `feat/active-indent-fallback` branch, which implements it. Preserve any edits in existing plugin checkouts.
4. Apply the resolved changes to the current checkout. Leave them uncommitted unless the user asks for a commit. Never push unless asked.

## Refresh the native binaries

Pull the configured upstream with `git pull --ff-only` in each relevant source checkout. Inspect its status and build instructions first. Preserve local changes and report any repository that cannot fast-forward; continue with the others.

| Tool | Usual source | Build and check |
| --- | --- | --- |
| Aimux | `~/devel/aimux` | Run `go test ./...` and the Antigravity hook test if present. Build with `go build -trimpath -o <output>/aimux .`. |
| Allmux | `~/devel/allmux` | Build a native CMake Release binary. Use the `release` preset with Ninja when available, or configure a separate build directory with `-G "Unix Makefiles" -DCMAKE_BUILD_TYPE=Release`. Smoke-test `allmux path "$PWD"`. |
| Bashline | `~/devel/bashline` | Run `make`, then smoke-test `./bashline 0`. |
| cfetch | Confirm the source checkout or remote URL | Build using that project's instructions. If several projects match and the intended source is unclear, ask for the URL after finishing the other work. |

Use the host architecture (`uname -m`) and build separately from the live targets. Check each resulting executable with `file` and a smoke test. Put successful builds in `home/.local/bin/` under their command names. Skip byte-identical replacements; otherwise replace each executable atomically and verify its existing `~/.local/bin/` symlink resolves to the new binary. Do not install directly into the live home or replace its symlinks.

## Validate and report

- Check `git diff --check` and review `git status`, including new files. Run `bash -n install` and `bash -n home/.bashrc` after shell edits. Validate any changed hook scripts and JSON.
- Test Stow in a temporary home. Verify any newly added files there and note if they have no live symlink yet.
- If Neovim changed, run an isolated headless startup and check for plugin configuration errors. If tmux changed, test with a separate server, then reload the running server with `tmux source-file ~/.config/tmux/tmux.conf`. If Hyprland changed, run `hyprctl reload` and `hyprctl configerrors`.
- Report the Omarchy revision brought over, the tool revisions and build results, any local settings kept through conflicts, and anything blocked or still missing.
