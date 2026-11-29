# Windows Neovim configuration

This branch manages the LazyVim configuration in `home/.config/nvim` and stores
shared agent skills in `home/.agents/skills`.
On Windows, `%LOCALAPPDATA%\nvim` can be a junction pointing to that directory.
Treat edits as live when the junction is installed. Keep the repository path
stable, and back up existing machine configuration before replacing a link.

- Use LazyVim extension points and keep `lazy-lock.json` and `lazyvim.json` tracked.
- Preserve Windows and WSL workspace support, including named-pipe discovery,
  WSL interop, `workspace-roots`, and reconnecting Neovide or the terminal UI.
  Retain Windows clipboard, Nerd Font, and PowerShell terminal behavior.
- When bringing in Omarchy updates, adapt shared Neovim changes for Windows.
  Keep Linux-only plugins and commands guarded by platform or availability.
- Keep generated files, caches, credentials, and machine-local theme specs out of Git.
- Validate startup in an isolated Windows Neovim profile. For workspace changes,
  also check discovery and reconnect behavior without stopping existing editors.
