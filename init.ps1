<#
.SYNOPSIS
  Copies the agent docs kit into a folder: the general kit, or the general kit plus one
  domain overlay.
.DESCRIPTION
  Does steps 1-2 of "How to use" in README.md. Files that already exist in the target are
  kept, never overwritten. Whatever is not passed as a parameter is asked for.
.PARAMETER Kit
  'general', or the name of a folder under domains/ (general is copied first, the overlay
  on top).
.PARAMETER Path
  Folder to initialize. Created when missing.
.EXAMPLE
  .\init.ps1 general C:\src\my-project
.EXAMPLE
  .\init.ps1 exb C:\exb\client\my-extensions\widgets\my-widget
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)][string]$Kit,
    [Parameter(Position = 1)][string]$Path,
    [Alias('h')][switch]$Help
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$kitRoot = $PSScriptRoot
$generalDir = Join-Path $kitRoot 'general'
$domainsDir = Join-Path $kitRoot 'domains'

function Fail([string]$message) {
    [Console]::Error.WriteLine("init: $message")
    exit 1
}

# 'general' plus every folder under domains/ - a new overlay needs no change here.
$kits = @('general') + @(Get-ChildItem -LiteralPath $domainsDir -Directory | Sort-Object Name | ForEach-Object { $_.Name })

function Get-KitTitle([string]$name) {
    if ($name -eq 'general') { return 'the kit for any software project' }
    $readme = Join-Path (Join-Path $domainsDir $name) 'README.md'
    if (-not (Test-Path -LiteralPath $readme)) { return 'general + overlay' }
    # First line is "# Domain overlay <dash> <title>"; keep the title.
    $heading = "$(Get-Content -LiteralPath $readme -Encoding UTF8 -TotalCount 1)"
    return 'general + ' + ($heading -replace '^#\s*(Domain overlay\s+\S+\s+)?', '')
}

function Show-Kits {
    for ($i = 0; $i -lt $kits.Count; $i++) {
        Write-Host ('  {0}) {1,-8} {2}' -f ($i + 1), $kits[$i], (Get-KitTitle $kits[$i]))
    }
}

if ($Help) {
    Write-Host 'Usage: init [kit] [path]'
    Write-Host ''
    Write-Host 'Kits:'
    Show-Kits
    exit 0
}

if (-not $Kit) {
    Write-Host 'Which kit?'
    Show-Kits
    $Kit = "$(Read-Host 'Number or name')".Trim()
    if ($Kit -match '^\d{1,3}$' -and [int]$Kit -ge 1 -and [int]$Kit -le $kits.Count) {
        $Kit = $kits[[int]$Kit - 1]
    }
}
if ($kits -notcontains $Kit) { Fail "unknown kit '$Kit'. Available: $($kits -join ', ')" }
$Kit = @($kits | Where-Object { $_ -eq $Kit })[0]   # the folder's own casing

if (-not $Path) {
    $Path = "$(Read-Host "Target folder [$PWD]")".Trim().Trim('"')
    if (-not $Path) { $Path = "$PWD" }
}
$target = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path)

$sep = [IO.Path]::DirectorySeparatorChar
if (($target.TrimEnd($sep) + $sep).StartsWith($kitRoot.TrimEnd($sep) + $sep, [StringComparison]::OrdinalIgnoreCase)) {
    Fail "the target is inside the kit itself: $target"
}
if (Test-Path -LiteralPath $target -PathType Leaf) { Fail "the target is a file: $target" }

Write-Host "Initializing '$Kit' in $target"
[void][IO.Directory]::CreateDirectory($target)

$copied = 0
$kept = 0

function Copy-Tree([string]$source, [string]$exclude) {
    # -Force: outside Windows, dot folders such as .agents count as hidden.
    foreach ($file in Get-ChildItem -LiteralPath $source -Recurse -File -Force | Sort-Object FullName) {
        $relative = $file.FullName.Substring($source.Length + 1)
        if ($relative -eq $exclude) { continue }
        $destination = Join-Path $target $relative
        if (Test-Path -LiteralPath $destination) {
            Write-Host "  = $relative (exists, kept)"
            $script:kept++
            continue
        }
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($destination))
        [IO.File]::Copy($file.FullName, $destination)
        Write-Host "  + $relative"
        $script:copied++
    }
}

Copy-Tree $generalDir ''
$overlayDir = $null
if ($Kit -ne 'general') {
    # Everything in the overlay except its README, which describes the overlay itself.
    $overlayDir = Join-Path $domainsDir $Kit
    Copy-Tree $overlayDir 'README.md'
}

Write-Host ''
Write-Host "$copied copied, $kept kept."
if ($kept -gt 0) {
    Write-Host 'Existing files were not overwritten; the bootstrap prompt merges into them.'
}
Write-Host ''
Write-Host 'Next:'
Write-Host "  1. Open an agent session at $target"
if ($overlayDir) {
    Write-Host '  2. Paste BOOTSTRAP-PROMPT.md, followed by BOOTSTRAP-ADDENDUM.md'
    Write-Host "Overlay notes: $(Join-Path $overlayDir 'README.md')"
} else {
    Write-Host '  2. Paste BOOTSTRAP-PROMPT.md'
}
