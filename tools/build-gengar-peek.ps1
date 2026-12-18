# Builds the Gengar Peek launcher script + purple Gengar art assets from a local StivenLVDK v3.9 install.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tools\build-gengar-peek.ps1 -Root "C:\path\to\stiven"
param([Parameter(Mandatory = $true)][string]$Root)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path $Root).Path
$bin  = Join-Path $root 'bin'
$assets = Join-Path $bin 'assets'
New-Item -ItemType Directory -Force $assets | Out-Null
$src  = Join-Path $bin 'launcher.ps1'
$dst  = Join-Path $bin 'gengar-peek.ps1'

$t = [IO.File]::ReadAllText($src)

# 1) targeted text edits (before global rebrand)
$edits = @(
  @('Larp + VODKA · até 6x', 'Launcher roxo · Larp + VODKA até 6x'),
  @('Launcher próprio do StivenLVDK, em preto e rosa, com a escolha da pasta do jogo.', 'Launcher Gengar Peek, em roxo personalizado, com a escolha da pasta do jogo.'),
  @('visual preto e rosa da versão NVIDIA', 'visual roxo da versão NVIDIA'),
  @('<Run Text="Bem-vindo ao " Foreground="#F2F2F5"/><Run Text="Stiven" Foreground="#F2F2F5"/><Run Text="LVDK" Foreground="#FF2E88"/>', '<Run Text="Bem-vindo ao " Foreground="#F2F2F5"/><Run Text="Gengar" Foreground="#F2F2F5"/><Run Text=" Peek" Foreground="#FF2E88"/>'),
  @("Join-Path `$bin 'assets\logo.png'", "Join-Path `$bin 'assets\gengar-logo.png'"),
  @("Join-Path `$bin 'assets\icon.ico'", "Join-Path `$bin 'assets\gengar-icon.ico'"),
  @('Title="StivenLVDK"', 'Title="Gengar Peek"'),
  @('<TextBlock Text="NVIDIA RTX · AMD em teste" Foreground="{StaticResource Subtle}" FontSize="11.5" Margin="1,2,0,0"/>', ('<TextBlock FontSize="22" FontWeight="Black" Margin="1,-2,0,2"><Run Text="Gengar" Foreground="#F2F2F5"/><Run Text=" Peek" Foreground="#A855F7"/></TextBlock>' + "`n          " + '<TextBlock Text="NVIDIA RTX · AMD em teste" Foreground="{StaticResource Subtle}" FontSize="11.5" Margin="1,0,0,0"/>'))
)
foreach ($e in $edits) {
  if ($t.Contains($e[0])) { $t = $t.Replace($e[0], $e[1]) }
}
# header comment
$t = $t.Replace('# StivenLVDK Launcher (antes StivenLarp) - escolhe console, gerador de quadros, multiplicador e preset, e abre o jogo.',
                '# Gengar Peek Launcher - launcher roxo do StivenLVDK: escolhe console, gerador de quadros, multiplicador e preset, e abre o jogo.')
$t = $t.Replace('# Aberto por "StivenLVDK Launcher.exe".', '# Aberto por "Gengar Peek.exe".')

# 2) protect URLs that point at the upstream StivenLVDK repo
$prot = @{
  'https://github.com/Stiven0101/StivenLVDK/releases/latest' = '@@URL1@@'
  'https://api.github.com/repos/Stiven0101/StivenLVDK/releases/latest' = '@@URL2@@'
  'https://github.com/Stiven0101/StivenLVDK' = '@@URL3@@'
  "'StivenLVDK-Launcher'" = "'@@UA@@'"
}
foreach ($k in $prot.Keys) { $t = $t.Replace($k, $prot[$k]) }

# 3) rebrand the rest
$t = $t.Replace('STIVENLVDK', 'GENGAR PEEK')
$t = $t.Replace('StivenLVDK', 'Gengar Peek')
foreach ($k in $prot.Keys) { $t = $t.Replace($prot[$k], $k) }
$t = $t.Replace('O Gengar Peek é uma build feita com as melhores features do Larp e do VODKA: tudo de melhor unido em uma coisa só, e otimizado.', 'O Gengar Peek é o launcher roxo do StivenLVDK, que reúne as melhores features do Larp e do VODKA em uma coisa só, otimizada.')
$t = $t.Replace('Text="GENGAR PEEK NO GITHUB"', 'Text="STIVENLVDK NO GITHUB (PACOTE BASE)"')
$t = $t.Replace('>github.com/Stiven0101/Gengar Peek</Hyperlink>', '>github.com/Stiven0101/StivenLVDK</Hyperlink>')

# 4) palette: preto e rosa -> roxo Gengar
$pal = [ordered]@{
  '#FF2E88'   = '#A855F7'   # primary accent (was pink)
  '#22FF2E88' = '#22A855F7' # translucent accent
  '#FF8CC2'   = '#D8B4FE'   # soft accent
  '#FF5AA0'   = '#C084FC'   # hover accent
  '#F20B0B0F' = '#F20B0714'
  '#0B0B0F'   = '#0B0714'   # window bg
  '#15151C'   = '#151022'   # card
  '#121218'   = '#141020'   # elevated
  '#18141A'   = '#1B1429'   # surface
  '#24161F'   = '#2C1D45'   # surface hover
  '#2A2A36'   = '#2E2342'   # line
  '#22121B'   = '#2B1845'   # selected bg
  '#1E1219'   = '#251737'   # nav checked bg
  '#100D11'   = '#0F0A1A'   # inset
  '#120E12'   = '#0F0A1A'   # inset
  '#2E1824'   = '#33214F'   # inset line
  '#5A2440'   = '#6E3BC0'   # strong line
  '#3A1A2C'   = '#3D2566'   # update hover
  '#2A0F18'   = '#211238'   # warn bg
  '#A3A3B5'   = '#B9AED6'   # muted text
  '#7C7C8E'   = '#8D82A8'   # subtle text
}
foreach ($k in $pal.Keys) { $t = $t.Replace($k, $pal[$k]) }

[IO.File]::WriteAllText($dst, $t, (New-Object System.Text.UTF8Encoding($true)))
Write-Host "wrote $dst ($($t.Length) chars)"

# ---------------------------------------------------------------- Gengar art
Add-Type -AssemblyName System.Drawing

function New-GengarBitmap([int]$size) {
  $bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $g.InterpolationMode = 'HighQualityBicubic'
  $g.PixelOffsetMode = 'HighQuality'
  $g.Clear([System.Drawing.Color]::Transparent)
  $s = $size / 512.0
  $g.ScaleTransform($s, $s)

  # ambient glow
  $glowPath = New-Object System.Drawing.Drawing2D.GraphicsPath
  $glowPath.AddEllipse(26, 20, 460, 470)
  $glow = New-Object System.Drawing.Drawing2D.PathGradientBrush($glowPath)
  $glow.CenterColor = [System.Drawing.Color]::FromArgb(90, 168, 85, 247)
  $glow.SurroundColors = @([System.Drawing.Color]::FromArgb(0, 88, 28, 135))
  $g.FillPath($glow, $glowPath)

  $p1 = New-Object System.Drawing.PointF(256, 40)
  $p2 = New-Object System.Drawing.PointF(256, 470)
  $grad = New-Object System.Drawing.Drawing2D.LinearGradientBrush($p1, $p2,
      [System.Drawing.Color]::FromArgb(255, 176, 122, 255),
      [System.Drawing.Color]::FromArgb(255, 76, 29, 149))
  $outline = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 30, 10, 56), 12)
  $outline.LineJoin = 'Round'

  # head/body
  $head = New-Object System.Drawing.Drawing2D.GraphicsPath
  $head.AddBezier(256, 108, 388, 96, 444, 178, 442, 270)
  $head.AddBezier(442, 270, 446, 352, 392, 432, 256, 438)
  $head.AddBezier(256, 438, 120, 432, 66, 352, 70, 270)
  $head.AddBezier(70, 270, 68, 178, 124, 96, 256, 108)
  $head.CloseFigure()

  # ears
  $earL = New-Object System.Drawing.Drawing2D.GraphicsPath
  $earL.AddPolygon(@(
    (New-Object System.Drawing.PointF(118, 150)),
    (New-Object System.Drawing.PointF(54, 30)),
    (New-Object System.Drawing.PointF(204, 100))
  ))
  $earR = New-Object System.Drawing.Drawing2D.GraphicsPath
  $earR.AddPolygon(@(
    (New-Object System.Drawing.PointF(394, 150)),
    (New-Object System.Drawing.PointF(458, 30)),
    (New-Object System.Drawing.PointF(308, 100))
  ))

  foreach ($p in $earL, $earR, $head) {
    $g.FillPath($grad, $p)
    $g.DrawPath($outline, $p)
  }
  # ear inner shade
  $earIn = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(70, 30, 10, 56))
  $g.FillPolygon($earIn, @(
    (New-Object System.Drawing.PointF(116, 128)),
    (New-Object System.Drawing.PointF(82, 62)),
    (New-Object System.Drawing.PointF(164, 102))
  ))
  $g.FillPolygon($earIn, @(
    (New-Object System.Drawing.PointF(396, 128)),
    (New-Object System.Drawing.PointF(430, 62)),
    (New-Object System.Drawing.PointF(348, 102))
  ))

  # top-left body sheen
  $sheen = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(34, 255, 255, 255))
  $g.FillEllipse($sheen, 112, 138, 196, 104)

  # eyes (slanted, glowing lavender with violet pupils)
  $eyeFill = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 245, 240, 255))
  $eyeL = New-Object System.Drawing.Drawing2D.GraphicsPath
  $eyeL.AddPolygon(@(
    (New-Object System.Drawing.PointF(130, 240)),
    (New-Object System.Drawing.PointF(218, 268)),
    (New-Object System.Drawing.PointF(206, 304)),
    (New-Object System.Drawing.PointF(150, 280))
  ))
  $eyeR = New-Object System.Drawing.Drawing2D.GraphicsPath
  $eyeR.AddPolygon(@(
    (New-Object System.Drawing.PointF(382, 240)),
    (New-Object System.Drawing.PointF(294, 268)),
    (New-Object System.Drawing.PointF(306, 304)),
    (New-Object System.Drawing.PointF(362, 280))
  ))
  $eyePen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 30, 10, 56), 9)
  $eyePen.LineJoin = 'Round'
  foreach ($e in $eyeL, $eyeR) { $g.FillPath($eyeFill, $e); $g.DrawPath($eyePen, $e) }
  $pupil = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 109, 40, 217))
  $g.FillEllipse($pupil, 170, 268, 26, 26)
  $g.FillEllipse($pupil, 316, 268, 26, 26)
  $spark = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 216, 180, 254))
  $g.FillEllipse($spark, 176, 273, 9, 9)
  $g.FillEllipse($spark, 322, 273, 9, 9)

  # grin
  $grin = New-Object System.Drawing.Drawing2D.GraphicsPath
  $grin.AddBezier(138, 340, 190, 438, 322, 438, 374, 340)
  $grin.AddBezier(374, 340, 330, 376, 182, 376, 138, 340)
  $grin.CloseFigure()
  $g.FillPath($eyeFill, $grin)
  $grinPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 30, 10, 56), 10)
  $grinPen.LineJoin = 'Round'
  $g.DrawPath($grinPen, $grin)
  # teeth separators
  $toothPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 30, 10, 56), 7)
  $toothPen.StartCap = 'Round'; $toothPen.EndCap = 'Round'
  $g.SetClip($grin, [System.Drawing.Drawing2D.CombineMode]::Intersect)
  foreach ($x in 172, 204, 236, 268, 300, 332, 360) {
    $g.DrawLine($toothPen, $x, 330, $x, 445)
  }
  $g.ResetClip()

  $g.Dispose()
  $bmp
}

# logo png (512)
$logoPath = Join-Path $assets 'gengar-logo.png'
$big = New-GengarBitmap 512
$big.Save($logoPath, [System.Drawing.Imaging.ImageFormat]::Png)
$big.Dispose()
Write-Host "wrote $logoPath"

# icon.ico (PNG-compressed entries: 16,32,48,64,128,256)
$sizes = 16, 24, 32, 48, 64, 128, 256
$frames = @()
foreach ($sz in $sizes) {
  $b = New-GengarBitmap $sz
  $ms = New-Object System.IO.MemoryStream
  $b.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
  $frames += ,@($sz, $ms.ToArray())
  $ms.Dispose(); $b.Dispose()
}
$icoPath = Join-Path $assets 'gengar-icon.ico'
$fs = [IO.File]::Create($icoPath)
$bw = New-Object IO.BinaryWriter($fs)
$bw.Write([UInt16]0); $bw.Write([UInt16]1); $bw.Write([UInt16]$frames.Count)
$offset = 6 + 16 * $frames.Count
foreach ($f in $frames) {
  $sz = $f[0]; $data = $f[1]
  $bw.Write([byte]($(if ($sz -ge 256) { 0 } else { $sz })))
  $bw.Write([byte]($(if ($sz -ge 256) { 0 } else { $sz })))
  $bw.Write([byte]0); $bw.Write([byte]0)
  $bw.Write([UInt16]1); $bw.Write([UInt16]32)
  $bw.Write([UInt32]$data.Length); $bw.Write([UInt32]$offset)
  $offset += $data.Length
}
foreach ($f in $frames) { $bw.Write($f[1]) }
$bw.Flush(); $bw.Dispose(); $fs.Dispose()
Write-Host "wrote $icoPath"
