<# .SYNOPSIS
Exercises unpublished-help validation with isolated fixtures; never changes live app/help files.
#>
param([string]$FixtureRoot = (Join-Path ([System.IO.Path]::GetTempPath()) ('manor-help-' + [guid]::NewGuid().ToString('N'))))
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot
$pwsh = (Get-Process -Id $PID).Path
if (Test-Path -LiteralPath $FixtureRoot) { throw 'FixtureRoot must not already exist; refusing to modify an existing directory.' }
New-Item $FixtureRoot -ItemType Directory | Out-Null
$passed = 0
function Assert-Result([string]$Name, [bool]$ShouldPass, [string]$ExpectedError = '') {
    $output = & $pwsh -NoProfile -File (Join-Path $PSScriptRoot 'Test-HelpLinks.ps1') -LocalHelp -DocsPath (Join-Path $FixtureRoot 'help') -AppFolder (Join-Path $FixtureRoot 'app') 2>&1 | Out-String
    $ok = $LASTEXITCODE -eq 0
    if ($ok -ne $ShouldPass -or ($ExpectedError -and $output -notmatch $ExpectedError)) { throw "$Name failed: $output" }
    $script:passed++; Write-Host "PASS $Name"
}
try {
    Copy-Item (Join-Path $repo 'app') (Join-Path $FixtureRoot 'app') -Recurse
    Copy-Item (Join-Path $repo 'docs/help') (Join-Path $FixtureRoot 'help') -Recurse
    Assert-Result 'Complete bilingual help' $true
    $file = Join-Path $FixtureRoot 'help/is-IS/manor-api-key.md'
    $original = Get-Content $file -Raw -Encoding UTF8
    Remove-Item $file
    Assert-Result 'Missing Icelandic page rejected' $false 'Missing is-IS help'
    [System.IO.File]::WriteAllText($file, $original)
    Add-Content $file "`n[Broken](missing.md)" -Encoding UTF8
    Assert-Result 'Broken relative link rejected' $false 'Broken local link'
    [System.IO.File]::WriteAllText($file, $original)
    Add-Content $file "`n[Broken anchor](message-types.md#missing-anchor)" -Encoding UTF8
    Assert-Result 'Missing anchor rejected' $false 'Missing anchor'
    [System.IO.File]::WriteAllText($file, $original)
    Add-Content $file "`n[Escape](../../outside.md)" -Encoding UTF8
    Assert-Result 'Link outside local help rejected' $false 'escapes local help'
    [System.IO.File]::WriteAllText($file, $original)
    $generated = Join-Path $FixtureRoot 'help/is-IS/message-types.md'
    Add-Content $generated "`nStale generated text" -Encoding UTF8
    Assert-Result 'Contract overview drift rejected' $false 'Stale help'
    Copy-Item (Join-Path $repo 'docs/help/is-IS/message-types.md') $generated -Force
    $map = Join-Path $FixtureRoot 'help/pages.json'
    $mapping = Get-Content $map -Raw | ConvertFrom-Json -AsHashtable
    $mapping['Missing Page ori'] = 'manor-setup'
    $mapping | ConvertTo-Json | Set-Content $map -Encoding UTF8
    Assert-Result 'Stale page map rejected' $false 'Stale local page mapping'
    Write-Host "$passed passed, 0 failed, 0 skipped. Fixtures removed on exit."
} finally {
    Remove-Item $FixtureRoot -Recurse -Force
}
