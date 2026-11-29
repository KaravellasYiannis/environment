# Neovim on Windows

This branch tracks a LazyVim configuration for Windows Neovim and Neovide.

## Link the configuration

Use Neovim 0.12 or newer. Run this from the repository root in PowerShell:

```powershell
.\install.ps1
```

The installer links `%LOCALAPPDATA%\nvim` to `home/.config/nvim` and links each
[shared agent skill](home/.agents/skills) into `$HOME\.agents\skills`. It skips
correct links and stops if a destination already contains another file, directory,
or link. Back up or move any conflicting path before rerunning the installer.

Open Neovim to let Lazy install the plugins. See the
[workspace guide](home/.config/nvim/README.md#workspaces) for Windows and WSL
project roots, the picker shortcuts, and Neovide requirements.
