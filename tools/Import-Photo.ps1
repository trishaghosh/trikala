# Write a web copy without EXIF (including GPS), XMP, IPTC or JPEG comments.
# Leave the original, colour profile and compressed image data alone.
param(
    [Parameter(Mandatory)][string]$Source,
    [Parameter(Mandatory)][ValidatePattern('^[a-z0-9]+(-[a-z0-9]+)*$')][string]$Work,
    [ValidatePattern('^[a-z0-9]+(-[a-z0-9]+)*$')][string]$Name = 'cover'
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$sourcePath = (Get-Item -LiteralPath $Source).FullName
$photo = [Drawing.Image]::FromFile($sourcePath)
try {
    if ($photo.RawFormat.Guid -ne [Drawing.Imaging.ImageFormat]::Jpeg.Guid) {
        throw 'Export a JPEG first.'
    }
    if ($photo.PropertyIdList -contains 274 -and $photo.GetPropertyItem(274).Value[0] -gt 1) {
        throw 'This photo relies on EXIF rotation. Export it upright first.'
    }
} finally { $photo.Dispose() }

$bytes = [IO.File]::ReadAllBytes($sourcePath)
$out = [IO.MemoryStream]::new()
try {
    $out.Write($bytes, 0, 2)
    $start = 2
    while ($true) {
        if ($bytes[$start] -ne 255) { throw 'Invalid JPEG marker.' }
        $i = $start + 1
        while ($bytes[$i] -eq 255) { $i++ }
        $marker = $bytes[$i]
        if ($marker -eq 0xda) {
            # Start of scan. Copy the remaining compressed data byte for byte.
            $out.Write($bytes, $start, $bytes.Length - $start)
            break
        }
        $length = 256 * $bytes[$i+1] + $bytes[$i+2]
        $end = $i + 1 + $length
        if ($length -lt 2 -or $end -gt $bytes.Length) { throw 'Invalid JPEG length.' }
        if ($marker -notin 0xe1,0xed,0xfe) { $out.Write($bytes, $start, $end - $start) }
        $start = $end
    }
    $folder = Join-Path (Join-Path (Split-Path $PSScriptRoot) 'images') $Work
    [IO.Directory]::CreateDirectory($folder) | Out-Null
    $path = Join-Path $folder "$Name.jpg"
    $stream = [IO.File]::Open($path, [IO.FileMode]::CreateNew)
    try { $out.WriteTo($stream) } finally { $stream.Dispose() }
    Write-Output "images/$Work/$Name.jpg"
} finally { $out.Dispose() }
