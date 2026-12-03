<#
.SYNOPSIS
    Verifies the help links of the app: the app.json links and the context-sensitive help link of every page.

.DESCRIPTION
    The app.json links follow the documentation rules of bifrost-support (DOCUMENTATION-RULES.md, Addresses and
    Context-sensitive help):

      help, privacyStatement, EULA   must point at the public site, https://docs.bifrost.origo.is/.
      contextSensitiveHelpUrl        the help instance of the app, <site>{0}/help/<app>/, when the app has pages.
                                     An app with no pages of its own has no help instance on the site, but
                                     AppSourceCop (AS0051) still requires the property, so it then points at the
                                     app's own page, <site>{0}/<app>/, and never at a help instance.

    Every page and page extension under app/src must declare ContextSensitiveHelpPage, and the help
    page it names must exist on the documentation site (businesscentralal/bifrost) in both locales:

      en-US  help/<app>/<slug>.md
      is-IS  i18n/is-IS/docusaurus-plugin-content-docs-help-<app>/current/<slug>.md

    Business Central opens <contextSensitiveHelpUrl with the user's locale><slug>, so a missing file
    in either locale is a broken Help link for those users. When the app has no pages there is nothing to
    look up on the site, and DocsPath is not needed.

.PARAMETER LocalHelp
    Validate unpublished help in docs/help (the default when local help exists and DocsPath is omitted).
    Checks bilingual page mappings, local links, anchors and generated contract overviews; does not claim public/F1 help is available.

.PARAMETER DocsPath
    Path to a checkout of businesscentralal/bifrost. Required when the app has pages.

.PARAMETER AppFolder
    The AL app folder (default: ../app next to this script).

.PARAMETER DocsApp
    The documentation app id the pages belong to (default: manor).

.EXAMPLE
    ./tools/Test-HelpLinks.ps1 -DocsPath D:\Git\Public\bifrost
#>
param(
    [string]$DocsPath = '',
    [string]$AppFolder = (Join-Path $PSScriptRoot '..\app'),
    [string]$DocsApp = 'manor',
    [switch]$LocalHelp
)

$ErrorActionPreference = 'Stop'
$siteRoot = 'https://docs.bifrost.origo.is/'
$problems = [System.Collections.Generic.List[string]]::new()

$pages = @(Get-ChildItem -LiteralPath (Join-Path $AppFolder 'src') -Recurse -Filter '*.al' | ForEach-Object {
        $text = Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8
        $header = [regex]::Match($text, '(?m)^\s*(page|pageextension)\s+(\d+)\s+"([^"]+)"')
        if ($header.Success) { [pscustomobject]@{ Header = $header; Text = $text } }
    })

$appJson = Get-Content -LiteralPath (Join-Path $AppFolder 'app.json') -Raw -Encoding UTF8 | ConvertFrom-Json
foreach ($property in 'help', 'privacyStatement', 'EULA') {
    $value = [string]$appJson.$property
    if (-not $value.StartsWith($siteRoot)) { $problems.Add("app.json $property is '$value' - it must start with $siteRoot") }
}
# Unpublished apps keep help in this repository. Supplying DocsPath retains the public-site checks below.
$localRoot = Join-Path $PSScriptRoot '../docs/help'
if ($LocalHelp -or (($DocsPath -eq '') -and (Test-Path -LiteralPath $localRoot))) {
    if ($DocsPath -ne '') { $localRoot = $DocsPath }
    $mapPath = Join-Path $localRoot 'pages.json'
    if (-not (Test-Path -LiteralPath $mapPath)) { throw "Missing local page map: $mapPath" }
    $map = Get-Content $mapPath -Raw -Encoding UTF8 | ConvertFrom-Json -AsHashtable
    $expected = "$siteRoot{0}/$DocsApp/"
    if ([string]$appJson.contextSensitiveHelpUrl -ne $expected) {
        $problems.Add("Unpublished app contextSensitiveHelpUrl must retain $expected until AppSource preparation.")
    }
    $pageNames = @()
    foreach ($page in $pages) {
        if ($page.Header.Groups[1].Value -eq 'pageextension') { continue }
        $name = $page.Header.Groups[3].Value
        $pageNames += $name
        if (-not $map.ContainsKey($name)) { $problems.Add("No local help mapping for $name"); continue }
        $slug = [string]$map[$name]
        if ($slug -notmatch '^[a-z0-9]+(-[a-z0-9]+)*$') { $problems.Add("Invalid local help slug: $slug"); continue }
        foreach ($locale in 'en-US', 'is-IS') {
            if (-not (Test-Path -LiteralPath (Join-Path $localRoot "$locale/$slug.md"))) { $problems.Add("Missing $locale help for $name") }
        }
    }
    foreach ($name in $map.Keys) { if ($name -notin $pageNames) { $problems.Add("Stale local page mapping: $name") } }
    $enFiles = @(Get-ChildItem (Join-Path $localRoot 'en-US') -Filter '*.md' | Select-Object -ExpandProperty Name)
    $isFiles = @(Get-ChildItem (Join-Path $localRoot 'is-IS') -Filter '*.md' | Select-Object -ExpandProperty Name)
    if (Compare-Object $enFiles $isFiles) { $problems.Add('Local help filenames differ between en-US and is-IS.') }
    foreach ($locale in 'en-US', 'is-IS') {
        foreach ($required in 'index', 'manor-setup', 'manor-api-key', 'message-types', 'troubleshooting', 'glossary') {
            if (-not (Test-Path -LiteralPath (Join-Path $localRoot "$locale/$required.md"))) { $problems.Add("Missing local chapter: $locale/$required") }
        }
        foreach ($file in (Get-ChildItem (Join-Path $localRoot $locale) -Filter '*.md')) {
            $text = Get-Content $file.FullName -Raw -Encoding UTF8
            if ($text -notmatch ('(?m)^locale: ' + [regex]::Escape($locale.ToLowerInvariant()) + '$')) { $problems.Add("Missing or incorrect locale: $($file.Name)") }
            foreach ($link in [regex]::Matches($text, '\[[^\]]+\]\(([^)]+)\)')) {
                $target = $link.Groups[1].Value
                if ($target -match '^https://') { continue }
                if ($target -match '^[a-zA-Z][a-zA-Z0-9+.-]*:|^/|\\') { $problems.Add("Unsafe help link: $target"); continue }
                $parts = $target -split '#', 2
                $path = if ($parts[0]) { Join-Path $file.DirectoryName $parts[0] } else { $file.FullName }
                $fullPath = [System.IO.Path]::GetFullPath($path)
                $fullRoot = [System.IO.Path]::GetFullPath($localRoot).TrimEnd([System.IO.Path]::DirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar
                if (-not $fullPath.StartsWith($fullRoot, [System.StringComparison]::Ordinal)) { $problems.Add("Help link escapes local help: $target"); continue }
                if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) { $problems.Add("Broken local link in $($file.Name): $target"); continue }
                if ($parts.Count -eq 2) {
                    $headings = [regex]::Matches((Get-Content $fullPath -Raw -Encoding UTF8), '(?m)^#{1,6} (.+)$')
                    $anchors = @($headings | ForEach-Object { ($_.Groups[1].Value.ToLowerInvariant() -replace '[^\p{L}\p{N}_ -]', '') -replace ' ', '-' })
                    if ($parts[1] -notin $anchors) { $problems.Add("Missing anchor in $($file.Name): $target") }
                }
            }
        }
    }
    & (Join-Path $PSScriptRoot 'Update-ManorMessageHelp.ps1') -Check -AppFolder $AppFolder -HelpFolder $localRoot
    Write-Host "Checked $($pages.Count) page mappings, bilingual chapter parity, local links and registered contract overviews."
    if ($problems.Count -gt 0) {
        $problems | ForEach-Object { Write-Host "::error::$_" }
        throw "$($problems.Count) local help problem(s)."
    }
    Write-Host 'Local unpublished help is valid. Public/F1 help is not published or verified.'
    exit 0
}

$helpUrl = [string]$appJson.contextSensitiveHelpUrl
if ($pages.Count -eq 0) {
    $expected = "$siteRoot{0}/$DocsApp/"
    if ($helpUrl -ne $expected) { $problems.Add("app.json contextSensitiveHelpUrl is '$helpUrl', but the app has no pages and so no help instance - point it at the app's own page, $expected") }
} else {
    $expected = "$siteRoot{0}/help/$DocsApp/"
    if ($helpUrl -ne $expected) { $problems.Add("app.json contextSensitiveHelpUrl is '$helpUrl' - it must be $expected") }
    if ($DocsPath -eq '') { throw "The app has $($pages.Count) page(s): pass -DocsPath with a checkout of businesscentralal/bifrost." }
    $enDir = Join-Path $DocsPath "help/$DocsApp"
    $isDir = Join-Path $DocsPath "i18n/is-IS/docusaurus-plugin-content-docs-help-$DocsApp/current"
    foreach ($dir in $enDir, $isDir) {
        if (-not (Test-Path -LiteralPath $dir)) { throw "Help folder not found: $dir" }
    }
    foreach ($page in $pages) {
        $header = $page.Header
        $name = "$($header.Groups[1].Value) $($header.Groups[2].Value) `"$($header.Groups[3].Value)`""
        $help = [regex]::Match($page.Text, "ContextSensitiveHelpPage\s*=\s*'([^']*)'")
        if (-not $help.Success) {
            # A page extension inherits the help of the page it extends.
            if ($header.Groups[1].Value -eq 'page') { $problems.Add("$name has no ContextSensitiveHelpPage") }
            continue
        }
        $slug = $help.Groups[1].Value
        if ($slug -notmatch '^[a-z0-9]+(-[a-z0-9]+)*$') {
            $problems.Add("$name uses '$slug' - use a lower-case kebab-case slug without '#' or '/'")
            continue
        }
        if (-not (Test-Path -LiteralPath (Join-Path $enDir "$slug.md"))) { $problems.Add("$name -> '$slug': missing en-US help/$DocsApp/$slug.md") }
        if (-not (Test-Path -LiteralPath (Join-Path $isDir "$slug.md"))) { $problems.Add("$name -> '$slug': missing is-IS help page $slug.md") }
    }
}

Write-Host "Checked the app.json links and $($pages.Count) page(s)"
if ($problems.Count -gt 0) {
    $problems | ForEach-Object { Write-Host "::error::$_" }
    throw "$($problems.Count) help link problem(s)."
}
if ($pages.Count -eq 0) {
    Write-Host "The app has no pages and no help instance; help, privacyStatement, EULA and contextSensitiveHelpUrl point at the app's pages on $siteRoot."
} else {
    Write-Host 'Every page links to a help page that exists in en-US and is-IS.'
}
