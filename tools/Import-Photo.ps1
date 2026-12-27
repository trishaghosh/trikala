# Copy the primary JPEG still. Discard private metadata and appended media.
# Keep the original, colour profile and compressed still image data intact.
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
            # An Android Motion Photo can carry a complete movie after the
            # first end-of-image marker. Search past the scan header only.
            $scan = $i + 1 + 256 * $bytes[$i+1] + $bytes[$i+2]
            $cursor = $scan
            do {
                $cursor = [Array]::IndexOf($bytes, [byte]255, $cursor)
                if ($cursor -lt 0 -or $cursor + 1 -ge $bytes.Length) { throw 'Missing JPEG end marker.' }
                $cursor++
            } while ($bytes[$cursor] -ne 0xd9)
            $out.Write($bytes, $start, $cursor + 1 - $start)
            break
        }
        $length = 256 * $bytes[$i+1] + $bytes[$i+2]
        $end = $i + 1 + $length
        if ($length -lt 2 -or $end -gt $bytes.Length) { throw 'Invalid JPEG length.' }
        $isICC = $marker -eq 0xe2 -and $length -ge 14 -and
            [Text.Encoding]::ASCII.GetString($bytes, $i+3, 11) -ceq 'ICC_PROFILE'
        if ($marker -lt 0xe0 -or $marker -in 0xe0,0xee -or $isICC) {
            $out.Write($bytes, $start, $end - $start)
        }
        $start = $end
    }
    $folder = Join-Path (Join-Path (Split-Path $PSScriptRoot) 'images') $Work
    [IO.Directory]::CreateDirectory($folder) | Out-Null
    $path = Join-Path $folder "$Name.jpg"
    $stream = [IO.File]::Open($path, [IO.FileMode]::CreateNew)
    try { $out.WriteTo($stream) } finally { $stream.Dispose() }
    Write-Output "images/$Work/$Name.jpg"
} finally { $out.Dispose() }
