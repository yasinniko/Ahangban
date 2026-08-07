Add-Type -AssemblyName System.Drawing

$outDir = Join-Path $PSScriptRoot '..\app\assets\branding'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$size = 1024
$bmp = New-Object System.Drawing.Bitmap $size, $size
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.Clear([System.Drawing.Color]::FromArgb(255, 61, 90, 128))

$brush = New-Object System.Drawing.SolidBrush (
  [System.Drawing.Color]::FromArgb(255, 232, 241, 248)
)
$fontFamily = [System.Drawing.FontFamily]::GenericSansSerif
$font = New-Object System.Drawing.Font(
  $fontFamily,
  320,
  [System.Drawing.FontStyle]::Bold,
  [System.Drawing.GraphicsUnit]::Pixel
)
$sf = New-Object System.Drawing.StringFormat
$sf.Alignment = [System.Drawing.StringAlignment]::Center
$sf.LineAlignment = [System.Drawing.StringAlignment]::Center
$rect = New-Object System.Drawing.RectangleF(0, 40, $size, ($size - 80))
$g.DrawString('M', $font, $brush, $rect, $sf)

$iconPath = Join-Path $outDir 'app_icon.png'
$splashPath = Join-Path $outDir 'splash.png'
$bmp.Save($iconPath, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Save($splashPath, [System.Drawing.Imaging.ImageFormat]::Png)

$g.Dispose()
$bmp.Dispose()
$brush.Dispose()
$font.Dispose()
$sf.Dispose()

Write-Host "Wrote $iconPath"
Write-Host "Wrote $splashPath"
