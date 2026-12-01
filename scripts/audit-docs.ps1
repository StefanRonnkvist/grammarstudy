param(
    [switch]$OpenReport
)

# Audits the user-facing documentation against the app it describes:
#   store_listing/google_play_short_synopsis.txt
#   store_listing/google_play_long_synopsis.txt
#   lib/features/help/presentation/help_tab.dart   (the in-app Help tab)
#   README.md
#
# The facts are read out of the source so the docs can never quietly drift from
# the app. Every check writes a PASS or FAIL line; the script exits 1 if any
# check failed, so it can gate a build.

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot

function Get-RequiredFile([string]$relative) {
    $path = Join-Path $root $relative
    if (-not (Test-Path $path)) {
        throw "$relative was not found at $path"
    }
    return $path
}

$pubspecPath = Get-RequiredFile 'pubspec.yaml'
$readmePath = Get-RequiredFile 'README.md'
$shortPath = Get-RequiredFile 'store_listing/google_play_short_synopsis.txt'
$longPath = Get-RequiredFile 'store_listing/google_play_long_synopsis.txt'
$helpPath = Get-RequiredFile 'lib/features/help/presentation/help_tab.dart'
$tabsPath = Get-RequiredFile 'lib/app/home/home_tabs.dart'

$pubspec = Get-Content -Path $pubspecPath -Raw
$readme = Get-Content -Path $readmePath -Raw
$short = Get-Content -Path $shortPath -Raw
$long = Get-Content -Path $longPath -Raw
$help = Get-Content -Path $helpPath -Raw
$tabs = Get-Content -Path $tabsPath -Raw

$failures = New-Object System.Collections.Generic.List[string]
$checks = New-Object System.Collections.Generic.List[string]

function Add-Check([string]$name, [bool]$passed, [string]$detail) {
    $status = if ($passed) { 'PASS' } else { 'FAIL' }
    $checks.Add("[$status] $name -- $detail")
    if (-not $passed) {
        $failures.Add("$name -- $detail")
    }
}

# --- The app's own facts, read from source -----------------------------------

if ($pubspec -match '(?m)^version:\s*([0-9]+\.[0-9]+\.[0-9]+\+[0-9]+)\s*$') {
    $appVersion = $Matches[1]
} else {
    throw 'Could not read the version from pubspec.yaml'
}

# The top-level tabs are the labels in the homeTabLabels list.
$labelBlock = [regex]::Match(
    $tabs,
    "homeTabLabels\s*=\s*\[(?<labels>.*?)\]",
    [System.Text.RegularExpressions.RegexOptions]::Singleline
)
if (-not $labelBlock.Success) {
    throw 'Could not read homeTabLabels from home_tabs.dart'
}
$appTabs = [regex]::Matches($labelBlock.Groups['labels'].Value, "'(?<label>[^']+)'") |
    ForEach-Object { $_.Groups['label'].Value }

# --- 1. Every tab is documented in the README --------------------------------

# The README may cover a tab either on its own (`- **Fleet**`) or grouped with a
# neighbour (`- **Help / Information**`), so a bullet counts as covering a tab
# when it names it among the labels it joins with slashes.
function Get-BulletForTab([string]$tab) {
    $escaped = [regex]::Escape($tab)
    return "(?m)^- \*\*[^*]*\b$escaped\b[^*]*\*\*"
}

$missingInReadme = @($appTabs | Where-Object { $readme -notmatch (Get-BulletForTab $_) })
$readmeDetail = if ($missingInReadme.Count -eq 0) {
    "all $($appTabs.Count) tabs are described"
} else {
    "missing: $($missingInReadme -join ', ')"
}
Add-Check -name 'README documents every tab' -passed ($missingInReadme.Count -eq 0) -detail $readmeDetail

# --- 2. Every tab is named in the long store synopsis ------------------------

$missingInStore = @($appTabs | Where-Object { $long -notmatch [regex]::Escape($_) })
$storeDetail = if ($missingInStore.Count -eq 0) {
    "all $($appTabs.Count) tabs appear in the long synopsis"
} else {
    "missing: $($missingInStore -join ', ')"
}
Add-Check -name 'Store listing names every tab' -passed ($missingInStore.Count -eq 0) -detail $storeDetail

# --- 3. The Help tab has guidance sections -----------------------------------

$helpSectionTitles = [regex]::Matches($help, "title:\s*'(?<title>[^']+)'") |
    ForEach-Object { $_.Groups['title'].Value }
Add-Check -name 'Help tab has guidance sections' -passed ($helpSectionTitles.Count -ge 8) -detail (
    "$($helpSectionTitles.Count) sections: $($helpSectionTitles -join '; ')"
)

# --- 4. The README names the store listing folder and the version ------------

Add-Check -name 'README points at the store listing copy' -passed ($readme -match 'store_listing/') `
    -detail 'README should name the store_listing/ folder'
Add-Check -name 'README names the app version' -passed ($readme -match [regex]::Escape($appVersion)) `
    -detail "README should mention pubspec version $appVersion"

# Every version the README quotes must be the current one. A second, stale
# version line is easy to leave behind when only one is updated by hand, and it
# reads as authoritative to anyone browsing the repository.
$readmeVersions = [regex]::Matches($readme, '\b\d+\.\d+\.\d+\+\d+\b') |
    ForEach-Object { $_.Value } |
    Select-Object -Unique
$staleVersions = @($readmeVersions | Where-Object { $_ -ne $appVersion })
$staleDetail = if ($staleVersions.Count -eq 0) {
    "every quoted version is $appVersion"
} else {
    "stale: $($staleVersions -join ', ') (expected $appVersion)"
}
Add-Check -name 'README quotes no stale version' -passed ($staleVersions.Count -eq 0) -detail $staleDetail

# --- 4b. Declared dependencies are actually used ------------------------------

# A runtime dependency nothing imports is dead weight in every build and every
# audit of the supply chain. Only the `dependencies:` block is checked: dev
# dependencies (test, lint and build tooling) are legitimately imported from
# nowhere in lib/.
$libSources = @(Get-ChildItem -Path (Join-Path $root 'lib') -Recurse -Filter *.dart |
    ForEach-Object { Get-Content -Path $_.FullName -Raw }) -join "`n"

$dependencyBlock = [regex]::Match(
    $pubspec,
    '(?ms)^dependencies:\s*\n(?<body>.*?)(?=\n\S)'
)
if (-not $dependencyBlock.Success) {
    throw 'Could not read the dependencies block from pubspec.yaml'
}

# A dependency line is a two-space-indented name followed by a version; an SDK
# dependency is followed by a nested `sdk:` line instead.
$declared = [regex]::Matches(
    $dependencyBlock.Groups['body'].Value,
    '(?m)^  (?<name>[a-z][a-z0-9_]*):\s*(?:\^|any|[0-9])'
) | ForEach-Object { $_.Groups['name'].Value }

$unused = @($declared | Where-Object {
        $name = $_
        $libSources -notmatch "package:$([regex]::Escape($name))/"
    })
$unusedDetail = if ($unused.Count -eq 0) {
    "all $($declared.Count) dependencies are imported"
} else {
    "unused: $($unused -join ', ')"
}
Add-Check -name 'Every declared dependency is imported' -passed ($unused.Count -eq 0) -detail $unusedDetail

# --- 5. Google Play field limits ---------------------------------------------

$shortText = $short.Trim()
Add-Check -name 'Short synopsis fits Google Play' `
    -passed ($shortText.Length -le 80) `
    -detail "$($shortText.Length) of 80 characters used"
Add-Check -name 'Long synopsis fits Google Play' `
    -passed ($long.Trim().Length -le 4000) `
    -detail "$($long.Trim().Length) of 4000 characters used"
Add-Check -name 'Store listing copy is not empty' `
    -passed ($shortText.Length -gt 0 -and $long.Trim().Length -gt 0) `
    -detail 'both store listing files carry copy'

# --- Report ------------------------------------------------------------------

$reportPath = Join-Path $root 'build\docs-audit.txt'
$reportDirectory = Split-Path -Parent $reportPath
if (-not (Test-Path $reportDirectory)) {
    New-Item -ItemType Directory -Path $reportDirectory -Force | Out-Null
}
$report = @(
    'Grammar Study documentation audit'
    "Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
    "App version: $appVersion"
    ''
) + $checks
Set-Content -Path $reportPath -Value $report

$checks | ForEach-Object { Write-Host $_ }
Write-Host ''
Write-Host "Report written to $reportPath"

if ($OpenReport) {
    Start-Process notepad.exe -ArgumentList $reportPath
}

if ($failures.Count -gt 0) {
    Write-Host ''
    Write-Host "Documentation is out of step with the app in $($failures.Count) place(s):" -ForegroundColor Yellow
    $failures | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
    exit 1
}

Write-Host 'Documentation matches the app.' -ForegroundColor Green
