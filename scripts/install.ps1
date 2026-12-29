<#
.SYNOPSIS
    Install, update, or uninstall the ste-humanizer skill using regular file copies (no symlinks).

.DESCRIPTION
    Compatible with Windows PowerShell 5.1+ and PowerShell 7+.
    Copies real files only from .agents/skills/ste-humanizer/ to target platform skill directories,
    backs up existing differing installs outside skills/, never touches unrelated files, and verifies
    SHA-256 hashes of all copied files.

.PARAMETER Platform
    Target platform: codex, antigravity, claude, cursor, or all.

.PARAMETER Scope
    Install scope: project (default) or user.

.PARAMETER Target
    Explicit project root directory (project scope only; defaults to current directory).

.PARAMETER Update
    Replace an existing ste-humanizer install (saves backup first).

.PARAMETER Uninstall
    Remove only ste-humanizer/ from the target skill directory.

.PARAMETER DryRun
    Show planned actions without modifying any files.

.PARAMETER Yes
    Skip interactive confirmation prompts (safe for automation).

.PARAMETER Help
    Display usage information and exit 0.
#>
[CmdletBinding()]
param(
    [ValidateSet("codex", "antigravity", "claude", "cursor", "all")]
    [string]$Platform = "",

    [ValidateSet("project", "user")]
    [string]$Scope = "project",

    [string]$Target = "",

    [switch]$Update,
    [switch]$Uninstall,
    [switch]$DryRun,
    [switch]$Yes,
    [switch]$Help
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Show-Usage {
    Write-Output @"
Usage: scripts/install.ps1 -Platform <codex|antigravity|claude|cursor|all> [options]

Options:
  -Platform <name>   codex, antigravity, claude, cursor, or all (required)
  -Scope <scope>     project (default) or user
  -Target <dir>      Explicit project root directory (project scope only)
  -Update            Replace an existing ste-humanizer/ install (backs up previous copy)
  -Uninstall         Remove only ste-humanizer/ from the target skill directory
  -DryRun            Show planned actions without modifying any files
  -Yes               Skip interactive confirmation prompts
  -Help              Show this help message and exit 0
"@
}

if ($Help) {
    Show-Usage
    exit 0
}

$IsWinOS = [System.Environment]::OSVersion.Platform -eq [System.PlatformID]::Win32NT

if ([string]::IsNullOrWhiteSpace($Platform)) {
    [Console]::Error.WriteLine("ERROR: Parameter -Platform is required. Expected: codex, antigravity, claude, cursor, or all.")
    exit 2
}

if ($Update -and $Uninstall) {
    [Console]::Error.WriteLine("ERROR: Parameters -Update and -Uninstall cannot be used together.")
    exit 2
}

if ($Scope -eq "user" -and -not [string]::IsNullOrWhiteSpace($Target)) {
    [Console]::Error.WriteLine("ERROR: Parameter -Target applies only to -Scope project.")
    exit 2
}

$SkillName = "ste-humanizer"
$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "..")).Path
$CanonicalSrc = Join-Path (Join-Path (Join-Path $RepoRoot ".agents") "skills") $SkillName

if ($Scope -eq "project") {
    if ([string]::IsNullOrWhiteSpace($Target)) {
        $BaseDir = (Resolve-Path -LiteralPath (Get-Location).ProviderPath).Path.TrimEnd('\', '/')
    }
    elseif (Test-Path -LiteralPath $Target -PathType Container) {
        $BaseDir = (Resolve-Path -LiteralPath $Target).Path.TrimEnd('\', '/')
    }
    elseif (Test-Path -LiteralPath $Target) {
        [Console]::Error.WriteLine("ERROR: Target project path is not a directory: $Target")
        exit 1
    }
    elseif ($DryRun) {
        $BaseDir = $Target.TrimEnd('\', '/')
    }
    else {
        [Console]::Error.WriteLine("ERROR: Target project directory does not exist: $Target")
        exit 1
    }
}
else {
    $BaseDir = [Environment]::GetFolderPath("UserProfile")
    if ([string]::IsNullOrWhiteSpace($BaseDir)) {
        $BaseDir = $HOME
    }
    if ([string]::IsNullOrWhiteSpace($BaseDir)) {
        [Console]::Error.WriteLine("ERROR: Unable to determine user home directory.")
        exit 1
    }
    if (Test-Path -LiteralPath $BaseDir) {
        $BaseDir = (Resolve-Path -LiteralPath $BaseDir).Path.TrimEnd('\', '/')
    }
    else {
        $BaseDir = $BaseDir.TrimEnd('\', '/')
    }
}

function Resolve-RealPath {
    param([Parameter(Mandatory = $true)][string]$Path)
    $full = [System.IO.Path]::GetFullPath($Path)
    $parts = New-Object System.Collections.Generic.List[string]
    $cur = $full
    $hops = 0
    while ($hops -lt 16) {
        $pathRoot = [System.IO.Path]::GetPathRoot($cur)
        $isRoot = if ($IsWinOS) { $cur -ieq $pathRoot } else { $cur -ceq $pathRoot }
        if ($isRoot) {
            break
        }
        $curTrim = $cur.TrimEnd('\', '/')
        if (Test-Path -LiteralPath $curTrim) {
            try {
                $item = Get-Item -LiteralPath $curTrim -Force -ErrorAction Stop
                if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
                    $resolved = $null
                    $linkProp = $item.PSObject.Properties['LinkTarget']
                    if ($null -ne $linkProp -and -not [string]::IsNullOrWhiteSpace([string]$linkProp.Value)) {
                        $resolved = [string]$linkProp.Value
                    }
                    else {
                        $targetProp = $item.PSObject.Properties['Target']
                        if ($null -ne $targetProp -and $null -ne $targetProp.Value) {
                            $tv = if ($targetProp.Value -is [System.Array]) {
                                if ($targetProp.Value.Count -gt 0) { [string]$targetProp.Value[0] } else { $null }
                            }
                            else {
                                [string]$targetProp.Value
                            }
                            if (-not [string]::IsNullOrWhiteSpace($tv)) {
                                $resolved = $tv
                            }
                        }
                    }
                    if ($null -ne $resolved) {
                        if (-not [System.IO.Path]::IsPathRooted($resolved)) {
                            $parent = Split-Path -Path $curTrim -Parent
                            $resolved = Join-Path $parent $resolved
                        }
                        $cur = [System.IO.Path]::GetFullPath($resolved)
                        $hops++
                        continue
                    }
                }
            }
            catch {
                # Fall through to parent walk when link metadata is unavailable.
            }
        }
        $parentDir = Split-Path -Path $curTrim -Parent
        $sameParent = if ($IsWinOS) { $parentDir -ieq $curTrim } else { $parentDir -ceq $curTrim }
        if ([string]::IsNullOrEmpty($parentDir) -or $sameParent) {
            break
        }
        $parts.Insert(0, (Split-Path -Path $curTrim -Leaf))
        $cur = $parentDir
    }
    $acc = $cur
    foreach ($p in $parts) {
        $acc = Join-Path $acc $p
    }
    $out = [System.IO.Path]::GetFullPath($acc).TrimEnd('\', '/')
    if ([string]::IsNullOrEmpty($out)) {
        return [string][System.IO.Path]::DirectorySeparatorChar
    }
    return $out
}

function Test-IsReparsePoint {
    param([Parameter(Mandatory = $true)][string]$Path)
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    if ($null -eq $item) {
        return $false
    }
    return [bool]($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint)
}

function Assert-NoPathReparsePoints {
    param(
        [Parameter(Mandatory = $true)][string]$BasePath,
        [Parameter(Mandatory = $true)][string]$TargetPath
    )
    $sep = [System.IO.Path]::DirectorySeparatorChar
    $baseFull = [System.IO.Path]::GetFullPath($BasePath).TrimEnd('\', '/')
    if ([string]::IsNullOrEmpty($baseFull)) {
        $baseFull = [string]$sep
    }
    $targetFull = [System.IO.Path]::GetFullPath($TargetPath).TrimEnd('\', '/')
    $prefix = if ($baseFull.EndsWith([string]$sep)) { $baseFull } else { $baseFull + $sep }
    $cmp = if ($IsWinOS) { [System.StringComparison]::OrdinalIgnoreCase } else { [System.StringComparison]::Ordinal }
    if (-not $targetFull.StartsWith($prefix, $cmp)) {
        throw "Destination escapes base root ($baseFull): $TargetPath"
    }
    $rel = $targetFull.Substring($prefix.Length)
    $cur = $baseFull
    foreach ($seg in ($rel -split '[\\/]+')) {
        if ([string]::IsNullOrEmpty($seg) -or $seg -eq ".") {
            continue
        }
        if ($seg -eq "..") {
            throw "Refusing parent traversal in destination path: $TargetPath"
        }
        $cur = Join-Path $cur $seg
        if (Test-IsReparsePoint -Path $cur) {
            throw "Refusing to follow symlink/junction path component: $cur"
        }
    }
}

function Assert-NoSymlinks {
    param([Parameter(Mandatory = $true)][string]$RootPath)
    if (Test-IsReparsePoint -Path $RootPath) {
        throw "Symlink/junction directory is forbidden: $RootPath"
    }
    $stack = New-Object System.Collections.Generic.Stack[string]
    $stack.Push($RootPath)
    while ($stack.Count -gt 0) {
        $current = $stack.Pop()
        $items = Get-ChildItem -LiteralPath $current -Force -ErrorAction Stop
        foreach ($item in $items) {
            if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
                throw "Symlink/junction found inside ${RootPath}: $($item.FullName)"
            }
            if ($item.PSIsContainer) {
                $stack.Push($item.FullName)
            }
        }
    }
}

function Get-TreeManifest {
    param([Parameter(Mandatory = $true)][string]$RootPath)
    $rootFull = [System.IO.Path]::GetFullPath($RootPath).TrimEnd('\', '/')
    $entries = @()
    $files = Get-ChildItem -LiteralPath $rootFull -Recurse -File -Force | Sort-Object -Property FullName
    foreach ($f in $files) {
        $full = [System.IO.Path]::GetFullPath($f.FullName)
        $rel = $full.Substring($rootFull.Length + 1).Replace('\', '/')
        $hash = (Get-FileHash -LiteralPath $full -Algorithm SHA256).Hash.ToLowerInvariant()
        $entries += "$hash  $rel"
    }
    return ($entries | Sort-Object) -join "`n"
}

function Confirm-Action {
    param([Parameter(Mandatory = $true)][string]$Prompt)
    if ($Yes -or $DryRun) {
        return $true
    }
    if (-not [Environment]::UserInteractive) {
        [Console]::Error.WriteLine("ERROR: Confirmation required in non-interactive mode. Re-run with -Yes (or -Update for installs).")
        return $false
    }
    $reply = Read-Host "$Prompt [y/N]"
    return ($reply -match '^(?i:y|yes)$')
}

function Join-SkillDest {
    param([string]$Root, [string[]]$Segments)
    $acc = $Root
    foreach ($seg in $Segments) {
        $acc = Join-Path $acc $seg
    }
    return $acc
}

# Platform warnings per compatibility.md (DR-02).
if (($Platform -eq "cursor" -or $Platform -eq "all") -and $Scope -eq "project") {
    Write-Warning "Cursor Agents Window scans .agents/skills/, .cursor/skills/, .claude/skills/, and .codex/skills/ simultaneously. Install ONE copy only (.cursor/skills/$SkillName/ or .agents/skills/$SkillName/) in consumer repos."
}

if (($Platform -eq "codex" -or $Platform -eq "all") -and $Scope -eq "user") {
    Write-Warning "Codex user installs must use ~/.agents/skills/$SkillName/ (NOT ~/.codex/skills/). Installing in both causes duplicate entries (#44172)."
}

if ($Platform -eq "antigravity" -and $Scope -eq "user") {
    Write-Output "NOTE: Installing to ~/.gemini/config/skills/$SkillName/ (primary for Antigravity App + CLI + IDE). For cross-tool sharing with Codex, use -Platform codex -Scope user (~/.agents/skills/$SkillName/)."
}

# Build deduplicated destination list.
$Dests = New-Object System.Collections.Generic.List[string]
function Add-Dest {
    param([string]$Path)
    if (-not $Dests.Contains($Path)) {
        $Dests.Add($Path)
    }
}

if ($Scope -eq "project") {
    switch ($Platform) {
        "codex"       { Add-Dest (Join-SkillDest $BaseDir @(".agents", "skills", $SkillName)) }
        "antigravity" { Add-Dest (Join-SkillDest $BaseDir @(".agents", "skills", $SkillName)) }
        "claude"      { Add-Dest (Join-SkillDest $BaseDir @(".claude", "skills", $SkillName)) }
        "cursor"      { Add-Dest (Join-SkillDest $BaseDir @(".cursor", "skills", $SkillName)) }
        "all" {
            Add-Dest (Join-SkillDest $BaseDir @(".agents", "skills", $SkillName))
            Add-Dest (Join-SkillDest $BaseDir @(".claude", "skills", $SkillName))
            Add-Dest (Join-SkillDest $BaseDir @(".cursor", "skills", $SkillName))
        }
    }
}
else {
    switch ($Platform) {
        "codex"       { Add-Dest (Join-SkillDest $BaseDir @(".agents", "skills", $SkillName)) }
        "antigravity" { Add-Dest (Join-SkillDest $BaseDir @(".gemini", "config", "skills", $SkillName)) }
        "claude"      { Add-Dest (Join-SkillDest $BaseDir @(".claude", "skills", $SkillName)) }
        "cursor"      { Add-Dest (Join-SkillDest $BaseDir @(".cursor", "skills", $SkillName)) }
        "all" {
            Add-Dest (Join-SkillDest $BaseDir @(".agents", "skills", $SkillName))
            Add-Dest (Join-SkillDest $BaseDir @(".gemini", "config", "skills", $SkillName))
            Add-Dest (Join-SkillDest $BaseDir @(".claude", "skills", $SkillName))
            Add-Dest (Join-SkillDest $BaseDir @(".cursor", "skills", $SkillName))
        }
    }
}

foreach ($dest in $Dests) {
    Assert-NoPathReparsePoints -BasePath $BaseDir -TargetPath $dest
}

$CanonFull = [System.IO.Path]::GetFullPath($CanonicalSrc).TrimEnd('\', '/')
$CanonReal = Resolve-RealPath -Path $CanonicalSrc
$RepoReal  = Resolve-RealPath -Path $RepoRoot

function Test-PathIsOrContains {
    param([string]$Candidate, [string]$Protected)
    $c = $Candidate.TrimEnd('\', '/')
    $p = $Protected.TrimEnd('\', '/')
    if ([string]::IsNullOrEmpty($c)) { return $true }
    $cmp = if ($IsWinOS) { [System.StringComparison]::OrdinalIgnoreCase } else { [System.StringComparison]::Ordinal }
    if ([string]::Equals($c, $p, $cmp)) { return $true }
    $sep = if ($IsWinOS) { '\' } else { '/' }
    if ($p.StartsWith($c + $sep, $cmp)) { return $true }
    return $false
}

function Get-ExpectedManifest {
    param([string]$BaseManifest, [bool]$IncludeNotices)
    if (-not $IncludeNotices) { return $BaseManifest }
    $entries = @($BaseManifest -split "`n" | Where-Object { $_ -ne "" })
    foreach ($notice in @("LICENSE", "THIRD-PARTY-NOTICES.md")) {
        $noticePath = Join-Path $RepoRoot $notice
        if (Test-Path -LiteralPath $noticePath -PathType Leaf) {
            $hash = (Get-FileHash -LiteralPath $noticePath -Algorithm SHA256).Hash.ToLowerInvariant()
            $entries += "$hash  $notice"
        }
    }
    return ($entries | Sort-Object) -join "`n"
}

if ($Uninstall) {
    foreach ($dest in $Dests) {
        $destReal = Resolve-RealPath -Path $dest
        if (Test-PathIsOrContains -Candidate $destReal -Protected $CanonReal) {
            [Console]::Error.WriteLine("ERROR: Refusing to uninstall directory matching or containing canonical source: $dest")
            exit 1
        }
        if (Test-IsReparsePoint -Path $dest) {
            [Console]::Error.WriteLine("ERROR: Refusing to recursively uninstall symlink/junction target: $dest")
            exit 1
        }
        if (-not (Test-Path -LiteralPath $dest)) {
            Write-Output "OK: Not installed (nothing to remove): $dest"
            continue
        }
        if (-not (Test-Path -LiteralPath $dest -PathType Container)) {
            [Console]::Error.WriteLine("ERROR: Destination exists and is not a directory: $dest")
            exit 1
        }
        try {
            Assert-NoSymlinks -RootPath $dest
        }
        catch {
            [Console]::Error.WriteLine("ERROR: Refusing to recursively uninstall directory containing symlink/junction or unreadable entry: $($_.Exception.Message)")
            exit 1
        }
        if ($DryRun) {
            Write-Output "[DRY-RUN] Would remove directory: $dest"
            continue
        }
        if (-not (Confirm-Action -Prompt "Remove ${dest}?")) {
            exit 1
        }
        Remove-Item -LiteralPath $dest -Recurse -Force
        Write-Output "OK: Uninstalled $dest"
    }
    exit 0
}

# Validate canonical source before installing/updating.
Assert-NoPathReparsePoints -BasePath $RepoRoot -TargetPath $CanonicalSrc
if (-not (Test-Path -LiteralPath $CanonicalSrc -PathType Container)) {
    [Console]::Error.WriteLine("ERROR: Canonical skill source directory not found: $CanonicalSrc")
    exit 1
}
Assert-NoSymlinks -RootPath $CanonicalSrc
$SrcManifest = Get-TreeManifest -RootPath $CanonicalSrc
if ([string]::IsNullOrEmpty($SrcManifest)) {
    [Console]::Error.WriteLine("ERROR: Canonical skill source directory is empty: $CanonicalSrc")
    exit 1
}

$BackupRoot = ""

foreach ($dest in $Dests) {
    $destReal = Resolve-RealPath -Path $dest
    $isCanon = if ($IsWinOS) { $destReal -ieq $CanonReal } else { $destReal -ceq $CanonReal }
    if ($isCanon) {
        Write-Output "OK: Skipping canonical source directory (already in place): $dest"
        continue
    }
    if (Test-PathIsOrContains -Candidate $destReal -Protected $CanonReal) {
        [Console]::Error.WriteLine("ERROR: Refusing to replace directory containing canonical source: $dest")
        exit 1
    }
    $claudeMirror = Resolve-RealPath -Path (Join-SkillDest $RepoReal @(".claude", "skills", $SkillName))
    $cursorMirror = Resolve-RealPath -Path (Join-SkillDest $RepoReal @(".cursor", "skills", $SkillName))
    $cmpMode = if ($IsWinOS) { [System.StringComparison]::OrdinalIgnoreCase } else { [System.StringComparison]::Ordinal }
    $isRepoMirror = ([string]::Equals($destReal, $claudeMirror, $cmpMode) -or [string]::Equals($destReal, $cursorMirror, $cmpMode))
    $expectedManifest = Get-ExpectedManifest -BaseManifest $SrcManifest -IncludeNotices (-not $isRepoMirror)

    if (Test-IsReparsePoint -Path $dest) {
        [Console]::Error.WriteLine("ERROR: Destination is a symlink/junction (symlinks are forbidden): $dest")
        exit 1
    }

    $parentDir = Split-Path -Path $dest -Parent

    if (Test-Path -LiteralPath $dest) {
        if (-not (Test-Path -LiteralPath $dest -PathType Container)) {
            [Console]::Error.WriteLine("ERROR: Destination exists and is not a directory: $dest")
            exit 1
        }

        # Fail closed on inner symlinks/junctions/unreadable entries before
        # Copy-Item -Recurse (which dereferences targets on PS 5.1 & 7+) or Remove-Item -Recurse.
        try {
            Assert-NoSymlinks -RootPath $dest
        }
        catch {
            [Console]::Error.WriteLine("ERROR: Refusing to back up or replace directory containing symlink/junction or unreadable entry: $($_.Exception.Message)")
            exit 1
        }

        $isMatch = $false
        $existingManifest = Get-TreeManifest -RootPath $dest
        if ($existingManifest -ceq $expectedManifest) {
            $isMatch = $true
        }

        if ($isMatch) {
            Write-Output "OK: Already up to date (SHA-256 verified): $dest"
            continue
        }

        if (-not $Update -and -not $Yes) {
            if ($DryRun) {
                Write-Output "[DRY-RUN] Existing install differs at $dest; pass -Update or -Yes to replace (with backup)."
                continue
            }
            if (-not (Confirm-Action -Prompt "Existing install found at $dest. Back up and replace it?")) {
                exit 1
            }
        }

        $slug = ($dest -replace '[:\\/ ]+', '_').TrimStart('_')
        if ($DryRun) {
            $previewBackup = Join-Path (Join-Path (Join-Path ([System.IO.Path]::GetTempPath()) "ste-humanizer-backup.XXXXXXXX") $slug) $SkillName
            Write-Output "[DRY-RUN] Would back up existing $dest -> $previewBackup"
            Write-Output "[DRY-RUN] Would replace $dest from $CanonicalSrc (regular file copies)"
            continue
        }

        if ([string]::IsNullOrEmpty($BackupRoot)) {
            $tempBase = [System.IO.Path]::GetTempPath()
            $created = $false
            for ($attempt = 0; $attempt -lt 16; $attempt++) {
                $rand = [System.IO.Path]::GetRandomFileName().Replace(".", "")
                $candidate = Join-Path $tempBase "ste-humanizer-backup.$rand"
                if (Test-Path -LiteralPath $candidate) {
                    continue
                }
                try {
                    New-Item -ItemType Directory -Path $candidate -ErrorAction Stop | Out-Null
                    $BackupRoot = $candidate
                    $created = $true
                    break
                }
                catch [System.IO.IOException] {
                    continue
                }
            }
            if (-not $created) {
                [Console]::Error.WriteLine("ERROR: Unable to create unique backup directory under $tempBase")
                exit 1
            }
            if (-not $IsWinOS -and (Get-Command chmod -ErrorAction SilentlyContinue)) {
                & chmod 700 -- $BackupRoot
            }
        }

        $backupDir = Join-Path (Join-Path $BackupRoot $slug) $SkillName
        $backupParent = Split-Path -Path $backupDir -Parent
        New-Item -ItemType Directory -Path $backupParent -Force | Out-Null
        if (-not $IsWinOS -and (Get-Command chmod -ErrorAction SilentlyContinue)) {
            & chmod 700 -- $backupParent
        }
        Copy-Item -LiteralPath $dest -Destination $backupDir -Recurse -Force
        Write-Output "Backup saved: $backupDir"
        Remove-Item -LiteralPath $dest -Recurse -Force
    }
    elseif ($DryRun) {
        Write-Output "[DRY-RUN] Would create $parentDir and copy $CanonicalSrc -> $dest (regular file copies)"
        continue
    }

    New-Item -ItemType Directory -Path $dest -Force | Out-Null

    # Copy directories and regular files explicitly (no symlinks).
    $srcDirs = Get-ChildItem -LiteralPath $CanonFull -Recurse -Directory -Force | Sort-Object -Property FullName
    foreach ($d in $srcDirs) {
        $relDir = $d.FullName.Substring($CanonFull.Length + 1)
        New-Item -ItemType Directory -Path (Join-Path $dest $relDir) -Force | Out-Null
    }
    $srcFiles = Get-ChildItem -LiteralPath $CanonFull -Recurse -File -Force | Sort-Object -Property FullName
    foreach ($f in $srcFiles) {
        $relFile = $f.FullName.Substring($CanonFull.Length + 1)
        $dstFile = Join-Path $dest $relFile
        $dstParent = Split-Path -Path $dstFile -Parent
        if (-not (Test-Path -LiteralPath $dstParent)) {
            New-Item -ItemType Directory -Path $dstParent -Force | Out-Null
        }
        Copy-Item -LiteralPath $f.FullName -Destination $dstFile -Force
    }

    if (-not $isRepoMirror) {
        foreach ($notice in @("LICENSE", "THIRD-PARTY-NOTICES.md")) {
            $noticePath = Join-Path $RepoRoot $notice
            if (Test-Path -LiteralPath $noticePath -PathType Leaf) {
                Copy-Item -LiteralPath $noticePath -Destination (Join-Path $dest $notice) -Force
            }
        }
    }

    Assert-NoSymlinks -RootPath $dest
    $DstManifest = Get-TreeManifest -RootPath $dest
    if ($DstManifest -cne $expectedManifest) {
        [Console]::Error.WriteLine("ERROR: SHA-256 verification failed after copying to $dest")
        exit 1
    }

    $count = ($DstManifest -split "`n").Count
    Write-Output "OK: Installed $dest ($count files, SHA-256 verified)"
}
exit 0
