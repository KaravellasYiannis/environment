#requires -Version 5.1
$ErrorActionPreference = 'Stop'

if ($args.Count -ne 0) {
    throw 'Usage: .\install.ps1'
}

function Get-ExistingItem {
    param([string]$Path)

    try {
        Get-Item -LiteralPath $Path -Force -ErrorAction Stop
    }
    catch [System.Management.Automation.ItemNotFoundException] {
        # Missing paths are safe to install into. Other errors must stop the install.
    }
}

$nvimPath = Join-Path $env:LOCALAPPDATA 'nvim'
$agentsPath = Join-Path $HOME '.agents'
$skillsPath = Join-Path $agentsPath 'skills'
$skillsSource = Join-Path $PSScriptRoot 'home/.agents/skills'

$links = @(
    @{
        Path = $nvimPath
        Source = Join-Path $PSScriptRoot 'home/.config/nvim'
    }
    foreach ($skill in Get-ChildItem -LiteralPath $skillsSource -Directory) {
        if (Test-Path -LiteralPath (Join-Path $skill.FullName 'SKILL.md') -PathType Leaf) {
            @{
                Path = Join-Path $skillsPath $skill.Name
                Source = $skill.FullName
            }
        }
    }
)

foreach ($directory in @($env:LOCALAPPDATA, $agentsPath, $skillsPath)) {
    $existing = Get-ExistingItem $directory
    if ($existing -and -not $existing.PSIsContainer) {
        throw "Cannot install: '$directory' must be a directory."
    }
}

# Check every destination before creating links, even if only a skill conflicts.
$pending = foreach ($link in $links) {
    $source = Get-Item -LiteralPath $link.Source
    if (-not $source.PSIsContainer) {
        throw "Cannot install: '$($link.Source)' must be a directory."
    }
    $link.Source = $source.FullName

    $existing = Get-ExistingItem $link.Path
    if (-not $existing) {
        $link
        continue
    }

    if ($existing.LinkType -in @('Junction', 'SymbolicLink') -and $existing.Target) {
        $target = @($existing.Target)[0]
        if (-not [IO.Path]::IsPathRooted($target)) {
            $target = Join-Path (Split-Path -Parent $link.Path) $target
        }
        if ([IO.Path]::GetFullPath($target).TrimEnd('\', '/') -eq $link.Source.TrimEnd('\', '/')) {
            Write-Host "Already linked: $($link.Path)"
            continue
        }
    }
    throw "Conflict at '$($link.Path)'. Back it up or move it before running install.ps1 again."
}

foreach ($link in $pending) {
    [IO.Directory]::CreateDirectory((Split-Path -Parent $link.Path)) | Out-Null
    New-Item -ItemType Junction -Path $link.Path -Target $link.Source | Out-Null
    Write-Host "Linked: $($link.Path) -> $($link.Source)"
}
