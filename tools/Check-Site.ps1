# Run from Windows PowerShell. No server, Node or package install needed.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot
$source = Get-Content -LiteralPath (Join-Path $root 'works.js') -Raw -Encoding UTF8
$json = $source -replace '(?m)^//[^\r\n]*',''
if ($json.Trim() -cnotmatch '^window\.trikala = (\[[\s\S]*\]);$') {
    throw 'Keep the window.trikala = [ ... ]; wrapper in works.js.'
}
$works = $Matches[1] | ConvertFrom-Json
if (!$works.Count) { throw 'The gallery is empty.' }
$images = @()
$ids = @()
$entries = 0
foreach ($work in $works) {
    if ($work.id -cnotmatch '^[a-z0-9]+(-[a-z0-9]+)*$' -or !$work.id -or $work.id -in $ids) {
        throw "Invalid or duplicate work ID: $($work.id)"
    }
    $ids += $work.id
    if (!$work.title -or !$work.alt) { throw "Missing title or alt for $($work.id)" }
    if ($work.layout -and $work.layout -cnotin 'wide','portrait','cutout') { throw "Unknown layout for $($work.id)" }
    if ($work.takenAt) {
        $date = [datetime]::MinValue
        if (![datetime]::TryParseExact($work.takenAt, [string[]]@('yyyy-MM-dd','yyyy-MM-ddTHH:mm:ss'),
            [cultureinfo]::InvariantCulture, [Globalization.DateTimeStyles]::None, [ref]$date)) {
            throw "Invalid takenAt for $($work.id). Use YYYY-MM-DD or YYYY-MM-DDTHH:mm:ss."
        }
    }
    $files = @('cover.jpg')
    if ($work.cover) { $files = @($work.cover) }
    if ($work.illustration) { $files += $work.illustration }
    if ($null -ne $work.journal -and $work.journal -isnot [array]) { throw "Use [ ] for journal in $($work.id)" }
    foreach ($entry in $work.journal) {
        if (!$entry.title -or !$entry.text -or $entry.text -isnot [string]) {
            throw "Missing journal title or text for $($work.id)"
        }
        $entries++
        if ($entry.photo) { $files += $entry.photo }
        if ($entry.detail) { $files += $entry.detail }
    }
    foreach ($file in $files) {
        if ($file -cnotmatch '^[a-z0-9-]+\.(jpg|jpeg|png|webp)$') { throw "Invalid image name: $file" }
        $images += "images/$($work.id)/$file"
    }
}
# A photo can belong to the public archive before it has a gallery entry.
$archive = Get-Content -LiteralPath (Join-Path $root 'PHOTOS.md') -Raw -Encoding UTF8
foreach ($link in [regex]::Matches($archive, '\]\((images/[^)]+)\)')) {
    $target = $link.Groups[1].Value
    if ($target.EndsWith('/')) {
        if (!(Test-Path -LiteralPath (Join-Path $root $target) -PathType Container)) {
            throw "Missing archive folder: $target"
        }
    } else {
        $images += $target
    }
}
$actual = foreach ($file in Get-ChildItem -LiteralPath (Join-Path $root 'images') -File -Recurse) {
    $path = $file.FullName.Substring($root.Length + 1).Replace('\','/')
    if ($path -cnotin $images) { throw "Unreferenced file in images: $path" }
    if ($file.Extension -ne '.webp') {
        $photo = [Drawing.Image]::FromFile($file.FullName)
        try {
            if ($photo.PropertyIdList -contains 34853 -or ($photo.PropertyIdList | Where-Object { $_ -lt 32 })) {
                throw "Location metadata found in $path. Export a clean copy."
            }
        } finally { $photo.Dispose() }
    }
    $path
}
foreach ($path in $images) {
    if ($path -cnotin $actual) { throw "Missing image or incorrect capitalisation: $path" }
}
foreach ($path in 'index.html','vessel.html','gallery.js','ink.js','style.css','mark.svg','trikala-cobalt.svg','trikala-madder.svg','trikala-olive.svg') {
    if (!(Test-Path -LiteralPath (Join-Path $root $path) -PathType Leaf)) { throw "Missing $path" }
}
Write-Output "OK: $($ids.Count) works, $entries journal entries, $($actual.Count) images."
