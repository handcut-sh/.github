param(
    [Parameter(Mandatory)][string]$Name,
    [string]$Subtitle = "",
    [Parameter(Mandatory)][string]$HeadlineTop,
    [Parameter(Mandatory)][string]$HeadlineAccent,
    [Parameter(Mandatory)][string]$Description,
    [string]$AccentHex = "#b81128",
    [string]$Pills = "Windows,macOS,Linux,WSL,No Electron",
    [Parameter(Mandatory)][string]$RepoSlug,
    [Parameter(Mandatory)][string]$IconPath,
    [Parameter(Mandatory)][string]$ShotPath,
    [Parameter(Mandatory)][string]$OutPath
)
Add-Type -AssemblyName System.Drawing

function Parse-Hex([string]$hex) {
    $h = $hex.TrimStart('#')
    return @(
        [Convert]::ToInt32($h.Substring(0, 2), 16),
        [Convert]::ToInt32($h.Substring(2, 2), 16),
        [Convert]::ToInt32($h.Substring(4, 2), 16)
    )
}

$ac = Parse-Hex $AccentHex
$ar = $ac[0]; $ag = $ac[1]; $ab = $ac[2]
$brightR = [Math]::Min(255, [int]($ar * 1.25 + 15))
$brightG = [Math]::Min(255, [int]($ag * 1.25 + 15))
$brightB = [Math]::Min(255, [int]($ab * 1.25 + 15))

$W = 1280; $H = 640
$bmp = New-Object System.Drawing.Bitmap($W, $H, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

$bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    (New-Object System.Drawing.Point(0, 0)),
    (New-Object System.Drawing.Point($W, $H)),
    [System.Drawing.Color]::FromArgb(255, [Math]::Min(255, 10 + [int]($ar * 0.06)), [Math]::Min(255, 10 + [int]($ag * 0.06)), [Math]::Min(255, 11 + [int]($ab * 0.06))),
    [System.Drawing.Color]::FromArgb(255, 9, 8, 9)
)
$g.FillRectangle($bgBrush, (New-Object System.Drawing.Rectangle(0, 0, $W, $H)))

$gp = New-Object System.Drawing.Drawing2D.GraphicsPath
$gp.AddEllipse(420, -140, 1050, 900)
$glowBrush = New-Object System.Drawing.Drawing2D.PathGradientBrush($gp)
$glowBrush.CenterColor = [System.Drawing.Color]::FromArgb(72, $ar, $ag, $ab)
$glowBrush.SurroundColors = @([System.Drawing.Color]::FromArgb(0, $ar, $ag, $ab))
$g.FillPath($glowBrush, $gp)

$gp2 = New-Object System.Drawing.Drawing2D.GraphicsPath
$gp2.AddEllipse(-180, -160, 620, 620)
$glowBrush2 = New-Object System.Drawing.Drawing2D.PathGradientBrush($gp2)
$glowBrush2.CenterColor = [System.Drawing.Color]::FromArgb(42, $brightR, $brightG, $brightB)
$glowBrush2.SurroundColors = @([System.Drawing.Color]::FromArgb(0, $brightR, $brightG, $brightB))
$g.FillPath($glowBrush2, $gp2)

function New-RoundRect([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $p.AddArc($x, $y, $d, $d, 180, 90)
    $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure()
    return $p
}

$shot = [System.Drawing.Image]::FromFile($ShotPath)
$sx = 560; $sy = 62; $sw = 760; $sh = [int]([math]::Round($sw * ($shot.Height / [double]$shot.Width)))

$shadowPath = New-RoundRect ($sx - 4) ($sy + 10) ($sw + 8) ($sh + 8) 18
$shadowBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(140, 0, 0, 0))
$g.FillPath($shadowBrush, $shadowPath)

$framePath = New-RoundRect $sx $sy $sw $sh 16
$state = $g.Save()
$g.SetClip($framePath)
$g.DrawImage($shot, $sx, $sy, $sw, $sh)
$g.Restore($state)

$borderPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(140, [Math]::Min(255, 45 + [int]($ar * 0.4)), [Math]::Min(255, 45 + [int]($ag * 0.4)), [Math]::Min(255, 48 + [int]($ab * 0.4))), 2)
$g.DrawPath($borderPen, $framePath)

$icon = [System.Drawing.Image]::FromFile($IconPath)
$g.DrawImage($icon, 68, 86, 76, 76)

$titleFont = New-Object System.Drawing.Font("Segoe UI", 46, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$subTitleFont = New-Object System.Drawing.Font("Yu Gothic UI", 26, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$headlineFont = New-Object System.Drawing.Font("Segoe UI", 34, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$subFont = New-Object System.Drawing.Font("Segoe UI", 20, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$pillFont = New-Object System.Drawing.Font("Segoe UI", 15, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$brandFont = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)

$whiteBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 245, 240, 242))
$mutedBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 162, 156, 160))
$accentBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, $brightR, $brightG, $brightB))

$g.DrawString($Name, $titleFont, $whiteBrush, 156, 92)
if ($Subtitle) {
    $nameW = $g.MeasureString($Name, $titleFont).Width
    $g.DrawString($Subtitle, $subTitleFont, $mutedBrush, (164 + $nameW), 108)
}

$g.DrawString($HeadlineTop, $headlineFont, $whiteBrush, 68, 206)
$g.DrawString($HeadlineAccent, $headlineFont, $accentBrush, 68, 250)

$descRect = New-Object System.Drawing.RectangleF(68, 314, 456, 120)
$g.DrawString($Description, $subFont, $mutedBrush, $descRect)

$pillList = $Pills.Split(",") | ForEach-Object { $_.Trim() } | Where-Object { $_ }
$px = 68; $py = 442
$pillBg = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 24, 20, 22))
$pillBorder = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, [Math]::Min(255, 35 + [int]($ar * 0.3)), [Math]::Min(255, 35 + [int]($ag * 0.3)), [Math]::Min(255, 38 + [int]($ab * 0.3))), 1.5)
$pillText = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 232, 224, 226))
foreach ($label in $pillList) {
    $sz = $g.MeasureString($label, $pillFont)
    $pw = [int]([math]::Ceiling($sz.Width)) + 24
    $ph = 34
    if ($px + $pw -gt 525) { $px = 68; $py += 44 }
    $pp = New-RoundRect $px $py $pw $ph 17
    $g.FillPath($pillBg, $pp)
    $g.DrawPath($pillBorder, $pp)
    $g.DrawString($label, $pillFont, $pillText, ($px + 12), ($py + 6))
    $px += $pw + 10
}

$g.DrawString("github.com/$RepoSlug", $brandFont, $mutedBrush, 68, 566)

$bmp.Save($OutPath, [System.Drawing.Imaging.ImageFormat]::Png)
$shot.Dispose(); $icon.Dispose(); $g.Dispose(); $bmp.Dispose()
Write-Output "SAVED: $OutPath"
