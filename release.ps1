# Builds the CurseForge upload: dist\StandingOrders-<version>.zip with one top-level StandingOrders\ folder, and
# dist\StandingOrders-<version>-changelog.md, the release notes. The version comes from the vX.Y.Z tag on HEAD
# and fills the .toc's @project-version@. Runs on Windows PowerShell 5.1 and on pwsh (the Release workflow on
# Linux). Zip entries use forward slashes, which Compress-Archive on Windows PowerShell 5.1 doesn't. Every entry
# is dated 00:00 UTC of today, like the commits, so the zip doesn't show when you worked.
# Test build from an untagged commit: -Version 1.2.3-test
param([string]$Version)
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem

$root = $PSScriptRoot
$addon = ([IO.File]::ReadAllText((Join-Path $root "tools/addon.json")) | ConvertFrom-Json).folder
$src = Join-Path $root $addon
# Release tags are plain vX.Y.Z (a Beta is the same tag uploaded as Beta). git's stderr must not stop the script.
$match = "v[0-9]*.[0-9]*.[0-9]*"
$tag = $null
if (-not $Version) {
    $ErrorActionPreference = "Continue"
    $tag = git -C $root describe --tags --exact-match --match $match --exclude "*-*" 2>$null
    $ErrorActionPreference = "Stop"
    if (-not $tag) { throw "HEAD has no release tag. Tag the release on main first (git tag vX.Y.Z), or pass -Version for a test build." }
    $Version = $tag -replace '^v', ''
}
$tocVersion = if ($tag) { $tag } else { $Version }

# The release notes: every CHANGELOG.md entry from this version's down to the previous vX.Y.Z tag's (each
# candidate has its own entry). A test build takes the newest entry.
$changelog = [IO.File]::ReadAllText((Join-Path $root "CHANGELOG.md"))
$entry = if ($tag) { $Version } else { [regex]::Match($changelog, '(?m)^## \[(\d[^\]]*)\]').Groups[1].Value }
$start = [regex]::Match($changelog, '(?m)^## \[' + [regex]::Escape($entry) + '\]')
if (-not $start.Success) { throw "CHANGELOG.md has no '## [$entry]' entry" }
$rest = $changelog.Substring($start.Index)
$prev = $null
if ($tag) {
    $ErrorActionPreference = "Continue"
    $prev = git -C $root describe --tags --abbrev=0 --match $match --exclude "*-*" "$tag^" 2>$null
    $ErrorActionPreference = "Stop"
    # No earlier release (the first one) is fine: don't let git's exit code become the script's (GitHub's pwsh
    # wrapper exits with $LASTEXITCODE).
    $global:LASTEXITCODE = 0
}
$next = if ($prev) { '(?m)^## \[' + [regex]::Escape(($prev -replace '^v', '')) + '\]' } elseif ($tag) { '(?!)' } else { '(?m)(?<!\A)^## \[' }
$end = [regex]::Match($rest, $next)
$notes = if ($end.Success) { $rest.Substring(0, $end.Index) } else { $rest }

$dist = Join-Path $root "dist"
New-Item -ItemType Directory -Force $dist | Out-Null
[IO.File]::WriteAllText((Join-Path $dist "$addon-$Version-changelog.md"), $notes.Trim() + "`n")
$zipPath = Join-Path $dist "$addon-$Version.zip"
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }

# Tests/ would hold offline specs, and DemoShots.lua is the dev-only screenshot mode: players get neither. LICENSE.txt is already in the addon folder.
$files = @(Get-ChildItem $src -Recurse -File | Where-Object { $_.FullName -notmatch '[\\/]Tests[\\/]' -and $_.Name -ne 'DemoShots.lua' } | ForEach-Object {
    @{ Path = $_.FullName; Entry = "$addon/" + $_.FullName.Substring($src.Length + 1).Replace('\', '/') }
})

$stamp = [DateTimeOffset]::new([DateTime]::UtcNow.Date, [TimeSpan]::Zero)
$zip = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($f in $files) {
        $zipEntry = $zip.CreateEntry($f.Entry, [System.IO.Compression.CompressionLevel]::Optimal)
        $zipEntry.LastWriteTime = $stamp
        $out = $zipEntry.Open()
        $in = [System.IO.File]::OpenRead($f.Path)
        try {
            if ($f.Path -like '*.toc') {
                $bytes = [Text.Encoding]::UTF8.GetBytes(([IO.File]::ReadAllText($f.Path) -replace '(?s)#@do-not-package@.*?#@end-do-not-package@\r?\n?', '').Replace('@project-version@', $tocVersion))
                $out.Write($bytes, 0, $bytes.Length)
            } else { $in.CopyTo($out) }
        } finally { $in.Dispose(); $out.Dispose() }
    }
} finally { $zip.Dispose() }
Write-Host "Built $zipPath ($($files.Count) files)"
