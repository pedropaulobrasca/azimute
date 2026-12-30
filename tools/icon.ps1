# Draws data/azimute.ico: a compass needle in a dial. Run: powershell -File tools/icon.ps1
Add-Type -AssemblyName System.Drawing
function New-Points($list, $k) { ,[System.Drawing.PointF[]]($list | ForEach-Object { New-Object System.Drawing.PointF (($_[0] * $k), ($_[1] * $k)) }) }
$pngs = foreach ($px in 256, 64, 48, 32, 24, 16) {
  $bmp = New-Object System.Drawing.Bitmap $px, $px
  $g = [System.Drawing.Graphics]::FromImage($bmp); $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'
  $k = $px / 64.0
  $brush = { param($hex) New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml($hex)) }
  $g.FillEllipse((& $brush '#c9bb7a'), 1 * $k, 1 * $k, 62 * $k, 62 * $k)
  $g.FillEllipse((& $brush '#161a12'), 5 * $k, 5 * $k, 54 * $k, 54 * $k)
  if ($px -ge 32) {
    foreach ($deg in 0, 90, 180, 270) {
      $g.ResetTransform(); $g.TranslateTransform(32 * $k, 32 * $k); $g.RotateTransform($deg)
      $g.FillRectangle((& $brush '#7d7650'), -1.5 * $k, -25 * $k, 3 * $k, 6 * $k)
    }
  }
  $g.ResetTransform(); $g.TranslateTransform(32 * $k, 32 * $k); $g.RotateTransform(35)
  $g.FillPolygon((& $brush '#e8ac3c'), (New-Points @(@(0, -25), @(9, 0), @(-9, 0)) $k))
  $g.FillPolygon((& $brush '#f4ecd2'), (New-Points @(@(0, 25), @(9, 0), @(-9, 0)) $k))
  $g.FillEllipse((& $brush '#161a12'), -3 * $k, -3 * $k, 6 * $k, 6 * $k)
  $ms = New-Object IO.MemoryStream; $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $bmp.Dispose()
  [pscustomobject]@{ Px = $px; Bytes = $ms.ToArray() }
}
$out = New-Object IO.MemoryStream; $w = New-Object IO.BinaryWriter $out
$w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$pngs.Count)
$at = 6 + 16 * $pngs.Count
foreach ($p in $pngs) {
  $w.Write([byte]($p.Px % 256)); $w.Write([byte]($p.Px % 256)); $w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]32)
  $w.Write([uint32]$p.Bytes.Length); $w.Write([uint32]$at); $at += $p.Bytes.Length
}
foreach ($p in $pngs) { $w.Write([byte[]]$p.Bytes) }
[IO.File]::WriteAllBytes((Join-Path $PSScriptRoot '..\data\azimute.ico'), $out.ToArray())
