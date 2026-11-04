# Builds the release zip: dist/concept_ui-<version>.zip with one concept_ui/ folder inside.
# Only what a server needs goes in (no tests, CI, docs or tools). Run from anywhere:
#   powershell -ExecutionPolicy Bypass -File tools/package-release.ps1
# Works on Windows PowerShell 5.1 and PowerShell 7.

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$root = Split-Path -Parent $PSScriptRoot
$manifest = Get-Content -Raw (Join-Path $root 'fxmanifest.lua')
if ($manifest -notmatch "(?m)^version\s+'([^']+)'") { throw 'No version in fxmanifest.lua' }
$version = $Matches[1]

# What goes in: files and whole folders, relative to the resource root.
$include = @(
    'fxmanifest.lua', 'config.lua', 'README.md', 'CHANGELOG.md', 'LICENSE', 'THIRD_PARTY_LICENSES.md',
    'client', 'server', 'shared', 'locales', 'web', 'extras', 'types', 'backups'
)
# Never in the zip, even if it sits in an included folder.
$forbidden = @('theme.json', '.git', 'node_modules', 'test', '.github', 'docs', 'tools', 'dist')

$files = foreach ($item in $include) {
    $path = Join-Path $root $item
    if (-not (Test-Path $path)) { throw "Missing: $item" }
    if (Test-Path $path -PathType Container) { Get-ChildItem $path -Recurse -File } else { Get-Item $path }
}

$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Force $dist | Out-Null
$zipPath = Join-Path $dist "concept_ui-$version.zip"
if (Test-Path $zipPath) { Remove-Item $zipPath }

$zip = [System.IO.Compression.ZipFile]::Open($zipPath, 'Create')
try {
    foreach ($f in $files) {
        $rel = $f.FullName.Substring($root.Length).TrimStart('\', '/') -replace '\\', '/'
        foreach ($bad in $forbidden) {
            if ($rel -eq $bad -or $rel.StartsWith("$bad/") -or $rel -match "/$([regex]::Escape($bad))(/|$)") { throw "Forbidden path in the zip: $rel" }
        }
        # forward slashes: Windows' own zip tools write backslashes, which break on Linux servers
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $f.FullName, "concept_ui/$rel", 'Optimal') | Out-Null
    }
} finally {
    $zip.Dispose()
}

# Check the result.
$check = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
try {
    $names = $check.Entries | ForEach-Object { $_.FullName }
    foreach ($need in 'concept_ui/fxmanifest.lua', 'concept_ui/config.lua', 'concept_ui/web/index.html', 'concept_ui/LICENSE', 'concept_ui/client/nui.lua', 'concept_ui/server/oxlib.lua') {
        if ($names -notcontains $need) { throw "Missing in the zip: $need" }
    }
    if ($names | Where-Object { $_ -match '\\' }) { throw 'Backslash in a zip path' }
    $kb = [math]::Round((Get-Item $zipPath).Length / 1KB)
    Write-Host "concept_ui $version -> $zipPath ($($names.Count) files, $kb KB)"
} finally {
    $check.Dispose()
}
