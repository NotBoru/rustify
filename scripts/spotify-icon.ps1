# Draws the personal app icon: the Spotify mark on Rust orange.
# Writes assets/rustify_logo_512.png, assets/rustify_logo.png and assets/rustify.ico.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$assets = Join-Path $PSScriptRoot '..\assets'

function New-Picture([int] $n) {
    $bitmap = New-Object Drawing.Bitmap $n, $n
    $g = [Drawing.Graphics]::FromImage($bitmap)
    $g.SmoothingMode = 'AntiAlias'
    $g.PixelOffsetMode = 'HighQuality'
    $g.ScaleTransform($n / 512.0, $n / 512.0)
    $orange = New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml('#FD573A'))
    $g.FillEllipse($orange, 6, 6, 500, 500)
    # Width, then the four points of a Bezier curve.
    $arcs = @(
        @(46, 114, 188, 208, 160, 326, 170, 404, 220),
        @(38, 126, 266, 204, 244, 296, 254, 368, 296),
        @(31, 134, 339, 200, 322, 274, 330, 332, 366)
    )
    foreach ($a in $arcs) {
        $pen = New-Object Drawing.Pen ([Drawing.ColorTranslator]::FromHtml('#121212')), $a[0]
        $pen.StartCap = 'Round'
        $pen.EndCap = 'Round'
        $g.DrawBezier($pen, $a[1], $a[2], $a[3], $a[4], $a[5], $a[6], $a[7], $a[8])
        $pen.Dispose()
    }
    $g.Dispose()
    $stream = New-Object IO.MemoryStream
    $bitmap.Save($stream, [Drawing.Imaging.ImageFormat]::Png)
    $bitmap.Dispose()
    , $stream.ToArray()
}

$large = New-Picture 512
[IO.File]::WriteAllBytes((Join-Path $assets 'rustify_logo_512.png'), $large)
[IO.File]::WriteAllBytes((Join-Path $assets 'rustify_logo.png'), $large)

$sizes = 16, 20, 24, 32, 40, 48, 64, 128, 256
$ico = New-Object IO.MemoryStream
$w = New-Object IO.BinaryWriter $ico
$w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$sizes.Count)
$pictures = foreach ($n in $sizes) { , (New-Picture $n) }
$at = 6 + 16 * $sizes.Count
for ($i = 0; $i -lt $sizes.Count; $i++) {
    $side = [byte]($sizes[$i] % 256)
    $w.Write($side); $w.Write($side); $w.Write([byte]0); $w.Write([byte]0)
    $w.Write([uint16]1); $w.Write([uint16]32)
    $w.Write([uint32]$pictures[$i].Length); $w.Write([uint32]$at)
    $at += $pictures[$i].Length
}
foreach ($p in $pictures) { $w.Write([byte[]]$p) }
$w.Flush()
[IO.File]::WriteAllBytes((Join-Path $assets 'rustify.ico'), $ico.ToArray())
