# Builds the Gengar Peek launcher script + purple Haunter art assets from a local StivenLVDK v3.9 install.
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
  @("Join-Path `$bin 'assets\logo.png'", "Join-Path `$bin 'assets\haunter-logo.png'"),
  @("Join-Path `$bin 'assets\icon.ico'", "Join-Path `$bin 'assets\haunter-icon.ico'"),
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

# 5) musica de abertura (bin\assets\genkar.mp3): toca quando o menu abre, em loop, volume 10%
$loadLine = '$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))'
$musicBlock = @'
$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
# Musica de abertura: bin\assets\genkar.mp3 em loop, volume em 10%, pelo MediaPlayer do Windows (WinRT).
$music = $null
$musicFile = Join-Path $bin 'assets\genkar.mp3'
if ((Test-Path $musicFile) -and -not $env:STIVENLARP_LAUNCHER_SNAPSHOT) {
    try {
        [void][Windows.Media.Playback.MediaPlayer, Windows.Media.Playback, ContentType = WindowsRuntime]
        [void][Windows.Media.Core.MediaSource, Windows.Media.Core, ContentType = WindowsRuntime]
        $music = New-Object Windows.Media.Playback.MediaPlayer
        $music.Volume = 0.10
        $music.IsLoopingEnabled = $true
        $music.AutoPlay = $true
        $music.Source = [Windows.Media.Core.MediaSource]::CreateFromUri([Uri]$musicFile)
        $win.Add_Closed({ if ($music) { try { $music.Pause(); $music.Dispose() } catch {} } })
    } catch { $music = $null }
}
$ui = @{}
'@
$musicBlock = $musicBlock.Replace("`r`n", "`n")
$t = $t.Replace($loadLine + "`n" + '$ui = @{}', $musicBlock)
if (-not $t.Contains('$music = New-Object Windows.Media.Playback.MediaPlayer')) { throw 'music block was not inserted' }

# 6) v1.2: melhorias inspiradas no larp-more-better v0.6.3 (log de erros, busca nos graficos,
#    resolucao nativa pela tela real, verificacao do PC, backup antes de restaurar).
# 7) v1.3: controles de musica no trilho lateral (parar/tocar e volume, com volume salvo em bin\launcher.json).
# 8) v1.4: cartao "FPS E SUA TELA" no Jogar (le tela/Hz e limite do jogo, mostra FPS efetivo e o botao
#    "Ajustar para minha tela"), cache de INI/linhas de graficos, inicializacao adiada e medicao opcional
#    (STIVENLARP_LAUNCHER_TIMING).
# 9) v1.5: tema novo no estilo do launcher da Julia (barra superior com abas e status, titulos grandes,
#    cartoes de borda fina, botoes em pilula, submenu lateral nos Graficos, rodape com status/atalhos e
#    listras diagonais discretas), mantendo a paleta roxa e todos os recursos.
# 10) v1.6: botao "Atualizar" no rodape que procura a release nova no GitHub, baixa o zip, aplica os
#    arquivos e reabre o launcher (com mensagens de status e modo de teste por variavel de ambiente).
#    Os pares ficam em tools\gengar-v12.pairs.txt, gengar-v13.pairs.txt, gengar-v14.pairs.txt,
#    gengar-v15.pairs.txt e gengar-v16.pairs.txt (ancoras exatas na ordem).
$t = $t.Replace("`r`n", "`n")
foreach ($pairsName in @('gengar-v12.pairs.txt', 'gengar-v13.pairs.txt', 'gengar-v14.pairs.txt', 'gengar-v15.pairs.txt', 'gengar-v16.pairs.txt')) {
    $pairsFile = Join-Path $PSScriptRoot $pairsName
    if (-not (Test-Path -LiteralPath $pairsFile)) { throw "missing $pairsFile" }
    $rawPairs = [IO.File]::ReadAllText($pairsFile, [Text.Encoding]::UTF8).Replace("`r`n", "`n")
    $pairs = @(); $cur = $null; $buf = $null
    foreach ($line in ($rawPairs -split "`n")) {
        if ($line -match '^###PAIR OLD (\d+)$') { $cur = @{ N = [int]$Matches[1]; Old = $null; New = $null }; $buf = New-Object System.Collections.Generic.List[string]; continue }
        if ($line -match '^###PAIR NEW (\d+)$') { $cur.Old = ($buf -join "`n"); $buf = New-Object System.Collections.Generic.List[string]; continue }
        if ($line -match '^###PAIR END (\d+)$') { $cur.New = ($buf -join "`n"); $pairs += $cur; $buf = $null; continue }
        if ($null -ne $buf) { $buf.Add($line) }
    }
    foreach ($p in $pairs) {
        $count = ([regex]::Matches($t, [regex]::Escape($p.Old))).Count
        if ($count -ne 1) { throw "$pairsName pair $($p.N): expected 1 match, found $count" }
        $t = $t.Replace($p.Old, $p.New)
    }
    Write-Host "applied $($pairs.Count) pairs from $pairsName"
}

[IO.File]::WriteAllText($dst, $t, (New-Object System.Text.UTF8Encoding($true)))
Write-Host "wrote $dst ($($t.Length) chars)"

# ---------------------------------------------------------------- Haunter art
Add-Type -AssemblyName System.Drawing

function New-HaunterBitmap([int]$size) {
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
  $glowPath.AddEllipse(20, 14, 472, 484)
  $glow = New-Object System.Drawing.Drawing2D.PathGradientBrush($glowPath)
  $glow.CenterColor = [System.Drawing.Color]::FromArgb(95, 168, 85, 247)
  $glow.SurroundColors = @([System.Drawing.Color]::FromArgb(0, 76, 29, 149))
  $g.FillPath($glow, $glowPath)

  $p1 = New-Object System.Drawing.PointF(256, 30)
  $p2 = New-Object System.Drawing.PointF(256, 480)
  $grad = New-Object System.Drawing.Drawing2D.LinearGradientBrush($p1, $p2,
      [System.Drawing.Color]::FromArgb(255, 188, 140, 255),
      [System.Drawing.Color]::FromArgb(255, 84, 30, 168))
  $outline = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 28, 9, 54), 12)
  $outline.LineJoin = 'Round'

  # head + body + tail, one continuous silhouette
  $body = New-Object System.Drawing.Drawing2D.GraphicsPath
  $pts = @(
    (New-Object System.Drawing.PointF(84, 72)),
    (New-Object System.Drawing.PointF(148, 132)),
    (New-Object System.Drawing.PointF(166, 36)),
    (New-Object System.Drawing.PointF(220, 122)),
    (New-Object System.Drawing.PointF(258, 24)),
    (New-Object System.Drawing.PointF(296, 120)),
    (New-Object System.Drawing.PointF(392, 42)),
    (New-Object System.Drawing.PointF(372, 142)),
    (New-Object System.Drawing.PointF(444, 116)),
    (New-Object System.Drawing.PointF(424, 222)),
    (New-Object System.Drawing.PointF(372, 246))
  )
  $body.AddLines($pts)
  $body.AddBezier(372, 246, 392, 318, 370, 372, 322, 398)
  $body.AddBezier(322, 398, 286, 420, 232, 448, 150, 468)
  $body.AddBezier(150, 468, 176, 428, 196, 392, 206, 360)
  $body.AddBezier(206, 360, 170, 362, 132, 330, 120, 288)
  $body.AddLine(120, 288, 100, 244)
  $body.CloseFigure()
  $g.FillPath($grad, $body)
  $g.DrawPath($outline, $body)

  # top sheen
  $sheen = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(34, 255, 255, 255))
  $g.FillEllipse($sheen, 150, 132, 190, 86)

  # eyes
  $eyeFill = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 246, 241, 255))
  $eyePen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 28, 9, 54), 10)
  $eyePen.LineJoin = 'Round'
  $eyeL = New-Object System.Drawing.Drawing2D.GraphicsPath
  $eyeL.AddPolygon(@(
    (New-Object System.Drawing.PointF(134, 194)),
    (New-Object System.Drawing.PointF(222, 230)),
    (New-Object System.Drawing.PointF(206, 262)),
    (New-Object System.Drawing.PointF(150, 234))
  ))
  $eyeR = New-Object System.Drawing.Drawing2D.GraphicsPath
  $eyeR.AddPolygon(@(
    (New-Object System.Drawing.PointF(378, 194)),
    (New-Object System.Drawing.PointF(290, 230)),
    (New-Object System.Drawing.PointF(306, 262)),
    (New-Object System.Drawing.PointF(362, 234))
  ))
  foreach ($e in $eyeL, $eyeR) { $g.FillPath($eyeFill, $e); $g.DrawPath($eyePen, $e) }
  $pupil = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 76, 29, 149))
  $g.FillEllipse($pupil, 174, 226, 17, 24)
  $g.FillEllipse($pupil, 321, 226, 17, 24)
  $spark = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 216, 180, 254))
  $g.FillEllipse($spark, 179, 231, 7, 7)
  $g.FillEllipse($spark, 326, 231, 7, 7)

  # jagged grin
  $mouth = New-Object System.Drawing.Drawing2D.GraphicsPath
  $mouth.AddPolygon(@(
    (New-Object System.Drawing.PointF(152, 292)),
    (New-Object System.Drawing.PointF(172, 314)),
    (New-Object System.Drawing.PointF(182, 296)),
    (New-Object System.Drawing.PointF(202, 324)),
    (New-Object System.Drawing.PointF(214, 302)),
    (New-Object System.Drawing.PointF(236, 336)),
    (New-Object System.Drawing.PointF(248, 310)),
    (New-Object System.Drawing.PointF(256, 342)),
    (New-Object System.Drawing.PointF(264, 310)),
    (New-Object System.Drawing.PointF(276, 336)),
    (New-Object System.Drawing.PointF(298, 302)),
    (New-Object System.Drawing.PointF(310, 324)),
    (New-Object System.Drawing.PointF(330, 296)),
    (New-Object System.Drawing.PointF(340, 314)),
    (New-Object System.Drawing.PointF(360, 292)),
    (New-Object System.Drawing.PointF(340, 350)),
    (New-Object System.Drawing.PointF(306, 378)),
    (New-Object System.Drawing.PointF(256, 388)),
    (New-Object System.Drawing.PointF(206, 378)),
    (New-Object System.Drawing.PointF(172, 350))
  ))
  $mouthFill = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 38, 10, 70))
  $g.FillPath($mouthFill, $mouth)
  $g.SetClip($mouth, [System.Drawing.Drawing2D.CombineMode]::Intersect)
  $tongue = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 192, 132, 252))
  $g.FillEllipse($tongue, 208, 348, 96, 44)
  $g.ResetClip()
  $mouthPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 28, 9, 54), 9)
  $mouthPen.LineJoin = 'Round'
  $g.DrawPath($mouthPen, $mouth)

  # floating claw hands
  $handGrad = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
      (New-Object System.Drawing.PointF(0, 280)), (New-Object System.Drawing.PointF(0, 400)),
      [System.Drawing.Color]::FromArgb(255, 205, 164, 255),
      [System.Drawing.Color]::FromArgb(255, 124, 58, 237))
  $handPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 28, 9, 54), 11)
  $handPen.LineJoin = 'Round'
  $handL = New-Object System.Drawing.Drawing2D.GraphicsPath
  $handL.AddPolygon(@(
    (New-Object System.Drawing.PointF(82, 392)),
    (New-Object System.Drawing.PointF(46, 372)),
    (New-Object System.Drawing.PointF(34, 338)),
    (New-Object System.Drawing.PointF(22, 298)),
    (New-Object System.Drawing.PointF(56, 326)),
    (New-Object System.Drawing.PointF(52, 284)),
    (New-Object System.Drawing.PointF(76, 330)),
    (New-Object System.Drawing.PointF(104, 298)),
    (New-Object System.Drawing.PointF(100, 352)),
    (New-Object System.Drawing.PointF(108, 386))
  ))
  $handR = New-Object System.Drawing.Drawing2D.GraphicsPath
  $handR.AddPolygon(@(
    (New-Object System.Drawing.PointF(430, 392)),
    (New-Object System.Drawing.PointF(466, 372)),
    (New-Object System.Drawing.PointF(478, 338)),
    (New-Object System.Drawing.PointF(490, 298)),
    (New-Object System.Drawing.PointF(456, 326)),
    (New-Object System.Drawing.PointF(460, 284)),
    (New-Object System.Drawing.PointF(436, 330)),
    (New-Object System.Drawing.PointF(408, 298)),
    (New-Object System.Drawing.PointF(412, 352)),
    (New-Object System.Drawing.PointF(404, 386))
  ))
  foreach ($h in $handL, $handR) { $g.FillPath($handGrad, $h); $g.DrawPath($handPen, $h) }

  $g.Dispose()
  $bmp
}

# logo png (512)
$logoPath = Join-Path $assets 'haunter-logo.png'
$big = New-HaunterBitmap 512
$big.Save($logoPath, [System.Drawing.Imaging.ImageFormat]::Png)
$big.Dispose()
Write-Host "wrote $logoPath"

# icon.ico (PNG-compressed entries: 16,32,48,64,128,256)
$sizes = 16, 24, 32, 48, 64, 128, 256
$frames = @()
foreach ($sz in $sizes) {
  $b = New-HaunterBitmap $sz
  $ms = New-Object System.IO.MemoryStream
  $b.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
  $frames += ,@($sz, $ms.ToArray())
  $ms.Dispose(); $b.Dispose()
}
$icoPath = Join-Path $assets 'haunter-icon.ico'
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
