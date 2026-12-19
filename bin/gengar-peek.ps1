# Gengar Peek Launcher - launcher roxo do Gengar Peek: escolhe console, gerador de quadros, multiplicador e preset, e abre o jogo.
# Aberto por "Gengar Peek.exe". Escreve so: data\7952987A\settings.ini (frame_generator e
# frame_generation), bin\sm86\dlssg_sm86.ini (Preset) e bin\launcher.json (ultimas escolhas).
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$bin  = $PSScriptRoot
$here = Split-Path -Parent $bin
$logDir   = Join-Path $here 'logs'
$errorLog = Join-Path $logDir 'launcher-error.txt'
function Write-LauncherError([string]$where, [string]$message) {
    try {
        New-Item -ItemType Directory -Force $logDir | Out-Null
        Add-Content -LiteralPath $errorLog -Value @("$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') [$where] $message", '') -Encoding UTF8
    } catch {}
}
# v1.2 (do larp-more-better): erro que para o launcher vira uma mensagem amigavel e fica gravado em logs\launcher-error.txt
trap {
    try { Write-LauncherError 'fatal' "$($_.Exception.Message) | $($_.InvocationInfo.PositionMessage)" } catch {}
    try { [void][Windows.MessageBox]::Show("O Gengar Peek encontrou um erro e precisa fechar.`n`n$($_.Exception.Message)`n`nOs detalhes foram gravados em logs\launcher-error.txt.", 'Gengar Peek', 'OK', 'Error') } catch {}
    exit 1
}
$settingsIni = Join-Path $here 'data\7952987A\settings.ini'
$sm86Ini     = Join-Path $bin 'sm86\dlssg_sm86.ini'
$stateFile   = Join-Path $bin 'launcher.json'
$appVersion  = '3.9'   # versao do pacote StivenLVDK que este launcher acompanha
$gengarVersion = '1.6.0'   # versao do Gengar Peek (tag do GitHub)
$releasesUrl = 'https://github.com/luiguidacruzrocha7-hue/gengar-peek/releases/latest'
$discordUrl = 'https://discord.gg/ABzZbmVeUZ'   # ETAPA 98: convite que nao expira
# v1.4: medida de inicializacao (so grava quando STIVENLARP_LAUNCHER_TIMING aponta um arquivo)
$script:sw = [Diagnostics.Stopwatch]::StartNew()
function Write-Timing([string]$stage) {
    if (-not $env:STIVENLARP_LAUNCHER_TIMING) { return }
    try { Add-Content -LiteralPath $env:STIVENLARP_LAUNCHER_TIMING -Value "$stage=$($script:sw.ElapsedMilliseconds)ms" -Encoding UTF8 } catch {}
}

$state = @{ console = 'S'; mode = 'dlss'; mult = '4x'; preset = 'A' }
if (Test-Path $stateFile) {
    try { (Get-Content $stateFile -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $state[$_.Name] = $_.Value } } catch {}
}

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Gengar Peek" Width="1200" Height="880" WindowStartupLocation="CenterScreen"
        WindowStyle="None" ResizeMode="CanMinimize" Background="#0B0714" BorderBrush="#2E2342" BorderThickness="1"
        FontFamily="Segoe UI" Foreground="#F2F2F5" UseLayoutRounding="True" SnapsToDevicePixels="True"
        TextOptions.TextFormattingMode="Display">
  <!-- v1.5: visual inspirado no launcher da Julia (barra superior com abas e status, fundo com listras
       diagonais discretas, titulos grandes, cartoes de borda fina, botoes em pilula, submenu lateral nos
       Graficos e barra de status no rodape), mantendo a paleta roxa do Gengar Peek e todos os controles. -->
  <Window.Resources>
    <SolidColorBrush x:Key="Pink" Color="#A855F7"/>
    <SolidColorBrush x:Key="PinkSoft" Color="#D8B4FE"/>
    <SolidColorBrush x:Key="Bg" Color="#0B0714"/>
    <SolidColorBrush x:Key="Elev" Color="#141020"/>
    <SolidColorBrush x:Key="Card" Color="#151022"/>
    <SolidColorBrush x:Key="Surface" Color="#1B1429"/>
    <SolidColorBrush x:Key="Line" Color="#2E2342"/>
    <SolidColorBrush x:Key="Muted" Color="#B9AED6"/>
    <SolidColorBrush x:Key="Subtle" Color="#8D82A8"/>

    <!-- marca d'agua discreta: listras diagonais no canto inferior direito -->
    <DrawingBrush x:Key="Stripes" TileMode="Tile" Viewport="0,0,40,40" ViewportUnits="Absolute">
      <DrawingBrush.Drawing>
        <GeometryDrawing Brush="Transparent">
          <GeometryDrawing.Pen>
            <Pen Brush="#16A855F7" Thickness="11"/>
          </GeometryDrawing.Pen>
          <GeometryDrawing.Geometry>
            <LineGeometry StartPoint="0,40" EndPoint="40,0"/>
          </GeometryDrawing.Geometry>
        </GeometryDrawing>
      </DrawingBrush.Drawing>
    </DrawingBrush>

    <Style x:Key="Eyebrow" TargetType="TextBlock">
      <Setter Property="Foreground" Value="#A855F7"/>
      <Setter Property="FontSize" Value="10.5"/>
      <Setter Property="FontWeight" Value="Bold"/>
      <Setter Property="Margin" Value="0,0,0,6"/>
    </Style>
    <Style x:Key="PageTitle" TargetType="TextBlock">
      <Setter Property="Foreground" Value="#F2F2F5"/>
      <Setter Property="FontSize" Value="34"/>
      <Setter Property="FontWeight" Value="Black"/>
    </Style>
    <Style x:Key="Section" TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource Subtle}"/>
      <Setter Property="FontSize" Value="11"/>
      <Setter Property="FontWeight" Value="Bold"/>
      <Setter Property="Margin" Value="0,2,0,10"/>
    </Style>
    <Style x:Key="Title" TargetType="TextBlock">
      <Setter Property="FontSize" Value="15"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Foreground" Value="#F2F2F5"/>
    </Style>
    <Style x:Key="Hint" TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource Muted}"/>
      <Setter Property="FontSize" Value="12.5"/>
      <Setter Property="TextWrapping" Value="Wrap"/>
      <Setter Property="Margin" Value="0,3,0,0"/>
    </Style>
    <Style x:Key="Panel" TargetType="Border">
      <Setter Property="Background" Value="{StaticResource Elev}"/>
      <Setter Property="BorderBrush" Value="{StaticResource Line}"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="CornerRadius" Value="10"/>
      <Setter Property="Padding" Value="18,16,18,16"/>
      <Setter Property="Margin" Value="0,0,0,14"/>
    </Style>
    <Style x:Key="Badge" TargetType="Border">
      <Setter Property="Background" Value="#A855F7"/>
      <Setter Property="CornerRadius" Value="9"/>
      <Setter Property="Padding" Value="8,2"/>
      <Setter Property="VerticalAlignment" Value="Center"/>
    </Style>
    <Style x:Key="KeyCap" TargetType="Border">
      <Setter Property="Background" Value="#141020"/>
      <Setter Property="BorderBrush" Value="#2E2342"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="CornerRadius" Value="5"/>
      <Setter Property="Padding" Value="6,1"/>
      <Setter Property="VerticalAlignment" Value="Center"/>
    </Style>

    <!-- cartao de opcao: borda fina, fundo levemente mais claro, selecao roxa -->
    <Style x:Key="CardOption" TargetType="RadioButton">
      <Setter Property="Foreground" Value="#F2F2F5"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Margin" Value="0,0,10,10"/>
      <Setter Property="Padding" Value="16,13"/>
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Border x:Name="b" Background="#151022" BorderBrush="{StaticResource Line}" BorderThickness="1" CornerRadius="10" Padding="{TemplateBinding Padding}">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="b" Property="BorderBrush" Value="#6E3BC0"/>
                <Setter TargetName="b" Property="Background" Value="#1B1429"/>
              </Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="b" Property="BorderBrush" Value="#A855F7"/>
                <Setter TargetName="b" Property="Background" Value="#2B1845"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="b" Property="Opacity" Value="0.35"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- pilula: usada nas abas laterais dos Graficos, nas resolucoes e no multiplicador -->
    <Style x:Key="Pill" TargetType="RadioButton">
      <Setter Property="Foreground" Value="#B9AED6"/>
      <Setter Property="FontSize" Value="12.5"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Padding" Value="12,8"/>
      <Setter Property="HorizontalContentAlignment" Value="Left"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Border x:Name="b" Background="Transparent" BorderBrush="Transparent" BorderThickness="1" CornerRadius="9" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="b" Property="Background" Value="#1B1429"/>
                <Setter Property="Foreground" Value="#F2F2F5"/>
              </Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="b" Property="Background" Value="#2B1845"/>
                <Setter TargetName="b" Property="BorderBrush" Value="#A855F7"/>
                <Setter Property="Foreground" Value="#F2F2F5"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="b" Property="Opacity" Value="0.35"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- chave Ligada / Desligada da geracao de quadros -->
    <Style x:Key="Switch" TargetType="RadioButton">
      <Setter Property="Foreground" Value="#B9AED6"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Border x:Name="b" Background="Transparent" CornerRadius="12" Padding="14,5">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter Property="Foreground" Value="#F2F2F5"/>
              </Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="b" Property="Background" Value="#A855F7"/>
                <Setter Property="Foreground" Value="#0B0714"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="b" Property="Opacity" Value="0.4"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- aba da barra superior: texto claro e sublinhado roxo quando ativa -->
    <Style x:Key="Nav" TargetType="RadioButton">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Foreground" Value="#B9AED6"/>
      <Setter Property="FontSize" Value="12.5"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Grid Background="Transparent">
              <Border x:Name="b" Background="Transparent" CornerRadius="8" Padding="12,7" Margin="2,0" VerticalAlignment="Center">
                <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
              </Border>
              <Border x:Name="bar" Width="26" Height="2" CornerRadius="1" Background="#A855F7" HorizontalAlignment="Center" VerticalAlignment="Bottom" Margin="0,0,0,1" Visibility="Hidden"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="b" Property="Background" Value="#151022"/>
                <Setter Property="Foreground" Value="#D8B4FE"/>
              </Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="bar" Property="Visibility" Value="Visible"/>
                <Setter Property="Foreground" Value="#F2F2F5"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- barra de rolagem roxa e fina -->
    <Style x:Key="PinkBar" TargetType="ScrollBar">
      <Setter Property="Width" Value="6"/>
      <Setter Property="MinWidth" Value="6"/>
      <Setter Property="Margin" Value="0,4,4,6"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ScrollBar">
            <Border Background="#22A855F7" CornerRadius="3">
              <Track x:Name="PART_Track" IsDirectionReversed="True">
                <Track.Thumb>
                  <Thumb>
                    <Thumb.Template>
                      <ControlTemplate TargetType="Thumb">
                        <Border x:Name="T" Background="#A855F7" CornerRadius="3" MinHeight="40"/>
                        <ControlTemplate.Triggers>
                          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="T" Property="Background" Value="#D8B4FE"/></Trigger>
                          <Trigger Property="IsDragging" Value="True"><Setter TargetName="T" Property="Background" Value="#D8B4FE"/></Trigger>
                        </ControlTemplate.Triggers>
                      </ControlTemplate>
                    </Thumb.Template>
                  </Thumb>
                </Track.Thumb>
              </Track>
            </Border>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- botao secundario: pilula escura de contorno fino -->
    <Style x:Key="Btn" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Foreground" Value="#F2F2F5"/>
      <Setter Property="FontSize" Value="12.5"/>
      <Setter Property="Padding" Value="14,8"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="#141020" BorderBrush="{StaticResource Line}" BorderThickness="1" CornerRadius="14" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="b" Property="BorderBrush" Value="#6E3BC0"/>
                <Setter TargetName="b" Property="Background" Value="#1B1429"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="b" Property="Background" Value="#2B1845"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="b" Property="Opacity" Value="0.4"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- botao principal: pilula preenchida no roxo de destaque -->
    <Style x:Key="BtnPrimary" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Foreground" Value="#0B0714"/>
      <Setter Property="FontSize" Value="13.5"/>
      <Setter Property="FontWeight" Value="Bold"/>
      <Setter Property="Padding" Value="22,11"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="#A855F7" CornerRadius="16" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#C084FC"/></Trigger>
              <Trigger Property="IsPressed" Value="True"><Setter TargetName="b" Property="Background" Value="#9333EA"/></Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter TargetName="b" Property="Opacity" Value="0.4"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- botoes da janela -->
    <Style x:Key="WinBtn" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Foreground" Value="#B9AED6"/>
      <Setter Property="Width" Value="42"/>
      <Setter Property="Height" Value="32"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="Transparent" CornerRadius="8">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="b" Property="Background" Value="#2C1D45"/>
                <Setter Property="Foreground" Value="#F2F2F5"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>

  <Grid>
    <Grid.RowDefinitions>
      <RowDefinition Height="66"/>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>

    <!-- barra superior: marca, abas centrais, selo e controles da janela -->
    <Border Grid.Row="0" Background="#0D0918" BorderBrush="#1E1630" BorderThickness="0,0,0,1">
      <Grid x:Name="TitleBar" Height="66" Background="Transparent">
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center" HorizontalAlignment="Left" Margin="24,0,0,0">
          <Image x:Name="LogoImg" Height="42" Width="42" Margin="0,0,10,0" RenderOptions.BitmapScalingMode="HighQuality"/>
          <StackPanel VerticalAlignment="Center">
            <TextBlock FontSize="16" FontWeight="Black"><Run Text="Gengar" Foreground="#F2F2F5"/><Run Text=" Peek" Foreground="#A855F7"/></TextBlock>
            <TextBlock Text="STIVENLVDK v3.9  ·  LAUNCHER ROXO" Foreground="#8D82A8" FontSize="9.5" FontWeight="SemiBold" Margin="0,1,0,0"/>
          </StackPanel>
        </StackPanel>

        <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" VerticalAlignment="Stretch">
          <RadioButton x:Name="NavPlay" GroupName="nav" Style="{StaticResource Nav}" IsChecked="True" ToolTip="Jogar"><TextBlock Text="Jogar"/></RadioButton>
          <RadioButton x:Name="NavGraphics" GroupName="nav" Style="{StaticResource Nav}" ToolTip="Gráficos Avançados"><TextBlock Text="Gráficos"/></RadioButton>
          <RadioButton x:Name="NavFixes" GroupName="nav" Style="{StaticResource Nav}" ToolTip="Correções realizadas"><TextBlock Text="Correções"/></RadioButton>
          <RadioButton x:Name="NavGuide" GroupName="nav" Style="{StaticResource Nav}" ToolTip="Orientações"><TextBlock Text="Orientações"/></RadioButton>
          <RadioButton x:Name="NavAbout" GroupName="nav" Style="{StaticResource Nav}" ToolTip="Sobre e créditos"><TextBlock Text="Sobre"/></RadioButton>
<!-- >>> SO-NO-ZIP -->
          <RadioButton x:Name="NavSupport" GroupName="nav" Style="{StaticResource Nav}" Visibility="Collapsed" ToolTip="Apoie meu projeto"><TextBlock Text="Apoie"/></RadioButton>
<!-- <<< SO-NO-ZIP -->
        </StackPanel>

        <StackPanel Orientation="Horizontal" VerticalAlignment="Center" HorizontalAlignment="Right" Margin="0,0,10,0">
          <Border Background="#141020" BorderBrush="#2E2342" BorderThickness="1" CornerRadius="14" Padding="10,5" Margin="0,0,10,0" VerticalAlignment="Center">
            <StackPanel Orientation="Horizontal">
              <Ellipse Width="7" Height="7" Fill="#A855F7" VerticalAlignment="Center" Margin="0,0,7,0"/>
              <TextBlock Text="LAUNCHER ROXO" FontSize="9.5" FontWeight="Bold" Foreground="#D8B4FE" VerticalAlignment="Center"/>
            </StackPanel>
          </Border>
          <Button x:Name="BtnMin" Style="{StaticResource WinBtn}" ToolTip="Minimizar"><TextBlock Text="&#x2014;" FontSize="12"/></Button>
          <Button x:Name="BtnClose" Style="{StaticResource WinBtn}" ToolTip="Fechar"><TextBlock Text="&#x2715;" FontSize="12"/></Button>
        </StackPanel>
      </Grid>
    </Border>

    <!-- area de conteudo: marca d'agua + paginas -->
    <Grid Grid.Row="1">
      <Rectangle Fill="{StaticResource Stripes}" HorizontalAlignment="Right" VerticalAlignment="Bottom" Width="460" Height="360" IsHitTestVisible="False" Opacity="0.8"/>

      <!-- pagina Jogar -->
      <ScrollViewer x:Name="PagePlay" VerticalScrollBarVisibility="Auto" Padding="32,22,20,24">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Style="{StaticResource Eyebrow}" Text="LAUNCHER ROXO  /  INÍCIO"/>
          <TextBlock Style="{StaticResource PageTitle}" Text="Jogar"/>
          <TextBlock x:Name="PlayHint" Style="{StaticResource Hint}" FontSize="13" Margin="0,6,0,20" Text="Feito para RTX séries 2000/3000/4000/5000, com suporte experimental a AMD. Escolha como jogar e clique em JOGAR. O F10 dentro do jogo ajusta o resto na hora."/>

          <!-- aviso de versao nova (o codigo preenche o Tag e mostra quando encontra) -->
          <Button x:Name="UpdateBox" Cursor="Hand" Visibility="Collapsed" Margin="0,0,0,14" HorizontalAlignment="Stretch">
            <Button.Template>
              <ControlTemplate TargetType="Button">
                <Border x:Name="b" Background="#2B1845" BorderBrush="#A855F7" BorderThickness="1" CornerRadius="10" Padding="14,10">
                  <Grid>
                    <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
                    <Border Width="28" Height="28" CornerRadius="14" Background="#A855F7" VerticalAlignment="Center">
                      <TextBlock Text="&#x2191;" FontSize="14" FontWeight="Bold" Foreground="#0B0714" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                    </Border>
                    <StackPanel Grid.Column="1" Margin="10,0,0,0" VerticalAlignment="Center">
                      <TextBlock Text="{TemplateBinding Tag}" Foreground="#F2F2F5" FontWeight="SemiBold" FontSize="13" TextWrapping="Wrap"/>
                      <TextBlock Text="Clique para abrir a página de download no GitHub" Foreground="#B9AED6" FontSize="11"/>
                    </StackPanel>
                    <TextBlock Grid.Column="2" Text="&#x2192;" Foreground="#D8B4FE" FontSize="16" VerticalAlignment="Center" Margin="10,0,0,0"/>
                  </Grid>
                </Border>
                <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#3D2566"/></Trigger></ControlTemplate.Triggers>
              </ControlTemplate>
            </Button.Template>
          </Button>

          <!-- aviso para placas que nao sao NVIDIA (o VODKA nao da suporte) -->
          <Border x:Name="GpuWarn" Background="#211238" BorderBrush="#6E3BC0" BorderThickness="1" CornerRadius="10" Padding="16,13" Margin="0,0,0,14" Visibility="Collapsed">
            <StackPanel>
              <TextBlock x:Name="GpuWarnTitle" Text="Sua placa de vídeo não é suportada" FontSize="15" FontWeight="SemiBold" Foreground="#D8B4FE"/>
              <TextBlock x:Name="GpuWarnText" Style="{StaticResource Hint}" FontSize="13"/>
              <TextBlock x:Name="GpuWarnMore" Style="{StaticResource Hint}" FontSize="13"><Run Text="Outras versões do Larp, por placa: "/><Hyperlink x:Name="GpuWarnLink" NavigateUri="https://github.com/larpcity/larp/releases" Foreground="#D8B4FE">github.com/larpcity/larp/releases</Hyperlink></TextBlock>
            </StackPanel>
          </Border>

          <!-- teclas dentro do jogo -->
          <Border Background="#141020" BorderBrush="#2E2342" BorderThickness="1" CornerRadius="10" Padding="14,11" Margin="0,0,0,14">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="1.15*"/></Grid.ColumnDefinitions>
              <Border Background="#1B1429" BorderBrush="#6E3BC0" BorderThickness="1" CornerRadius="7" Padding="9,3" VerticalAlignment="Center" Margin="0,0,10,0"><TextBlock Text="F10" FontSize="12.5" FontWeight="Bold" Foreground="#D8B4FE"/></Border>
              <TextBlock Grid.Column="1" Style="{StaticResource Hint}" Margin="0,0,18,0" VerticalAlignment="Center" Text="Abre as configurações gráficas dentro do jogo. Aperte de novo para fechar."/>
              <Border Grid.Column="2" Background="#1B1429" BorderBrush="#6E3BC0" BorderThickness="1" CornerRadius="7" Padding="9,3" VerticalAlignment="Center" Margin="0,0,10,0"><TextBlock Text="F9" FontSize="12.5" FontWeight="Bold" Foreground="#D8B4FE"/></Border>
              <TextBlock Grid.Column="3" Style="{StaticResource Hint}" Margin="0" VerticalAlignment="Center" Text="Mostra o FPS. Aperte de novo para ver o painel completo e mais uma vez para desligar."/>
            </Grid>
          </Border>

          <!-- geracao de quadros -->
          <Border Style="{StaticResource Panel}">
            <StackPanel>
              <Grid Margin="0,0,0,14">
                <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
                <StackPanel>
                  <TextBlock Style="{StaticResource Section}" Margin="0,0,0,3" Text="GERAÇÃO DE QUADROS"/>
                  <TextBlock FontSize="12" Foreground="{StaticResource Muted}"><Run Text="Recomendado: "/><Run Text="ligada" Foreground="#D8B4FE" FontWeight="SemiBold"/></TextBlock>
                </StackPanel>
                <Border Grid.Column="1" Background="#0F0A1A" BorderBrush="{StaticResource Line}" BorderThickness="1" CornerRadius="15" Padding="3" VerticalAlignment="Center">
                  <StackPanel Orientation="Horizontal">
                    <RadioButton x:Name="FgOn" GroupName="fg" Style="{StaticResource Switch}" IsChecked="True"><TextBlock Text="Ligada" FontSize="12" FontWeight="SemiBold"/></RadioButton>
                    <RadioButton x:Name="FgOff" GroupName="fg" Style="{StaticResource Switch}"><TextBlock Text="Desligada" FontSize="12" FontWeight="SemiBold"/></RadioButton>
                  </StackPanel>
                </Border>
              </Grid>
              <StackPanel x:Name="GenBox">
                <RadioButton x:Name="ModeDlss" GroupName="mode" Style="{StaticResource CardOption}">
                  <Grid>
                    <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
                    <StackPanel>
                      <TextBlock Style="{StaticResource Title}" FontSize="16"><Run Text="MFG Super Motion"/><Run Text="  ·  DLSS Frame Generation" Foreground="#D8B4FE" FontSize="12.5" FontWeight="SemiBold"/></TextBlock>
                      <TextBlock Style="{StaticResource Hint}" FontSize="12.5" Margin="0,4,0,0" Text="O DLSS Frame Generation da NVIDIA liberado nas RTX 2000 e 3000. Usa o movimento e a profundidade reais do jogo: a sensação de fluidez mais forte do Gengar Peek, até 6x."/>
                    </StackPanel>
                    <Border x:Name="DlssBadge" Grid.Column="1" Style="{StaticResource Badge}" VerticalAlignment="Top" Margin="14,1,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0714"/></Border>
                  </Grid>
                </RadioButton>

                <Border x:Name="PresetBox" Background="#0F0A1A" BorderBrush="#33214F" BorderThickness="1" CornerRadius="10" Padding="16,12,6,2" Margin="16,0,16,10">
                  <StackPanel>
                    <TextBlock Style="{StaticResource Section}" Margin="0,0,0,8" Text="ESTILO DO MFG SUPER MOTION"/>
                    <UniformGrid Columns="2">
                      <RadioButton x:Name="PresetC" GroupName="preset" Style="{StaticResource CardOption}">
                        <StackPanel>
                          <TextBlock Style="{StaticResource Title}" Text="Fluidez Máxima"/>
                          <TextBlock Style="{StaticResource Hint}" Margin="0,4,0,0" Text="O movimento mais liso possível. A imagem fica um pouco mais suave nas bordas e em fios finos."/>
                        </StackPanel>
                      </RadioButton>
                      <RadioButton x:Name="PresetA" GroupName="preset" Style="{StaticResource CardOption}">
                        <StackPanel>
                          <WrapPanel><TextBlock Style="{StaticResource Title}" Text="Fluidez alta, imagem mais limpa" Margin="0,0,8,0"/><Border Style="{StaticResource Badge}" Margin="0,2,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0714"/></Border></WrapPanel>
                          <TextBlock Style="{StaticResource Hint}" Margin="0,4,0,0" Text="Modelo completo: fios, bordas e o personagem mais definidos, com movimento um pouco menos suave."/>
                        </StackPanel>
                      </RadioButton>
                    </UniformGrid>
                  </StackPanel>
                </Border>

                <TextBlock x:Name="OtherGenTitle" Style="{StaticResource Section}" Margin="2,4,0,8" Text="OUTROS GERADORES"/>
                <UniformGrid x:Name="OtherGenGrid" Columns="2">
                  <RadioButton x:Name="ModeNative" GroupName="mode" Style="{StaticResource CardOption}">
                    <StackPanel>
                      <WrapPanel><TextBlock Style="{StaticResource Title}" Text="DLSS FG nativo" Margin="0,0,8,0"/><Border x:Name="NativeBadge" Style="{StaticResource Badge}" Margin="0,2,0,0" Visibility="Collapsed"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0714"/></Border></WrapPanel>
                      <TextBlock x:Name="NativeHint" Style="{StaticResource Hint}" Margin="0,4,0,0" Text="Tem RTX 40 ou 50? Esta é a melhor opção possível: usa o Frame Generation nativo da sua placa, sem mods. RTX 50 até 6x, RTX 40 em 2x."/>
                    </StackPanel>
                  </RadioButton>
                  <RadioButton x:Name="ModeMvfg" GroupName="mode" Style="{StaticResource CardOption}" Visibility="Collapsed">
                    <StackPanel>
                      <WrapPanel><TextBlock Style="{StaticResource Title}" Text="MVFG" Margin="0,0,8,0"/><Border x:Name="MvfgBadge" Style="{StaticResource Badge}" Margin="0,2,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0714"/></Border></WrapPanel>
                      <TextBlock Style="{StaticResource Hint}" Margin="0,4,0,0" Text="O gerador de quadros do Larp, que não depende da marca da placa. Vai até 6x. Quanto menos, mais limpa a imagem."/>
                    </StackPanel>
                  </RadioButton>
                  <RadioButton x:Name="ModeXess" GroupName="mode" Style="{StaticResource CardOption}" Visibility="Collapsed">
                    <StackPanel>
                      <WrapPanel><TextBlock Style="{StaticResource Title}" Text="XeSS FG" Margin="0,0,8,0"/><Border x:Name="XessBadge" Style="{StaticResource Badge}" Margin="0,2,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0714"/></Border></WrapPanel>
                      <TextBlock Style="{StaticResource Hint}" Margin="0,4,0,0" Text="O gerador de quadros da Intel, que também funciona em placas AMD. Só 2x."/>
                    </StackPanel>
                  </RadioButton>
                  <RadioButton x:Name="ModeFsr" GroupName="mode" Style="{StaticResource CardOption}">
                    <StackPanel>
                      <WrapPanel><TextBlock Style="{StaticResource Title}" Text="FSR 3 FG" Margin="0,0,8,0"/><Border x:Name="FsrBadge" Style="{StaticResource Badge}" Margin="0,2,0,0" Visibility="Collapsed"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0714"/></Border></WrapPanel>
                      <TextBlock Style="{StaticResource Hint}" Margin="0,4,0,0" Text="O gerador de quadros da AMD (FSR). Imagem boa e leve, mas só 2x."/>
                    </StackPanel>
                  </RadioButton>
                </UniformGrid>
              </StackPanel>
            </StackPanel>
          </Border>

          <!-- multiplicador e console -->
          <Grid Margin="0,0,0,14">
            <Grid.ColumnDefinitions><ColumnDefinition Width="1.3*"/><ColumnDefinition Width="14"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <Border Grid.Column="0" Style="{StaticResource Panel}" Margin="0">
              <StackPanel>
                <TextBlock Style="{StaticResource Section}" Text="MULTIPLICADOR"/>
                <StackPanel x:Name="MultPanel" Orientation="Horizontal" Margin="0,2,0,0">
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="2x" HorizontalContentAlignment="Center" Margin="0,0,8,0" Padding="14,7"><TextBlock Text="2x" FontWeight="SemiBold"/></RadioButton>
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="3x" HorizontalContentAlignment="Center" Margin="0,0,8,0" Padding="14,7"><TextBlock Text="3x" FontWeight="SemiBold"/></RadioButton>
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="4x" HorizontalContentAlignment="Center" Margin="0,0,8,0" Padding="14,7"><StackPanel Orientation="Horizontal"><TextBlock Text="4x" FontWeight="SemiBold" VerticalAlignment="Center"/><Border x:Name="Mult4Badge" Style="{StaticResource Badge}" Margin="8,0,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0714"/></Border></StackPanel></RadioButton>
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="5x" HorizontalContentAlignment="Center" Margin="0,0,8,0" Padding="14,7"><TextBlock Text="5x" FontWeight="SemiBold"/></RadioButton>
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="6x" HorizontalContentAlignment="Center" Margin="0,0,0,0" Padding="14,7"><TextBlock Text="6x" FontWeight="SemiBold"/></RadioButton>
                </StackPanel>
                <TextBlock x:Name="MultHint" Style="{StaticResource Hint}" Margin="0,12,0,0"/>
              </StackPanel>
            </Border>
            <Border Grid.Column="2" Style="{StaticResource Panel}" Margin="0">
              <StackPanel>
                <TextBlock Style="{StaticResource Section}" Text="CONSOLE"/>
                <UniformGrid Columns="2">
                  <RadioButton x:Name="ConS" GroupName="console" Style="{StaticResource CardOption}">
                    <StackPanel>
                      <TextBlock Style="{StaticResource Title}" Text="Series S"/>
                      <TextBlock Style="{StaticResource Hint}" Margin="0,4,0,0" Text="Mais leve. Recomendado."/>
                    </StackPanel>
                  </RadioButton>
                  <RadioButton x:Name="ConX" GroupName="console" Style="{StaticResource CardOption}">
                    <StackPanel>
                      <TextBlock Style="{StaticResource Title}" Text="Series X"/>
                      <TextBlock Style="{StaticResource Hint}" Margin="0,4,0,0" Text="Gráficos base mais altos, mais pesado."/>
                    </StackPanel>
                  </RadioButton>
                </UniformGrid>
              </StackPanel>
            </Border>
          </Grid>

          <!-- FPS e sua tela -->
          <Border Style="{StaticResource Panel}">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel Margin="0,0,20,0">
                <WrapPanel Margin="0,0,0,8">
                  <TextBlock Style="{StaticResource Section}" Margin="0,0,10,0" Text="FPS E SUA TELA"/>
                  <Border x:Name="FpsTag" Style="{StaticResource Badge}" Margin="0,0,0,4" Visibility="Collapsed"><TextBlock x:Name="FpsTagText" Text="APROVEITA A TELA" FontSize="9.5" FontWeight="Bold" Foreground="#0B0714"/></Border>
                </WrapPanel>
                <StackPanel x:Name="FpsRows"><TextBlock Text="Lendo o limite e a tela..." FontSize="12.5" Foreground="#8D82A8"/></StackPanel>
                <TextBlock x:Name="FpsHint" Style="{StaticResource Hint}" Margin="0,8,0,0" TextWrapping="Wrap"/>
              </StackPanel>
              <StackPanel Grid.Column="1" VerticalAlignment="Center">
                <Button x:Name="BtnFpsAuto" Style="{StaticResource Btn}" FontSize="12.5" Padding="14,9" ToolTip="Escolhe o limite e o multiplicador que mais se aproximam do Hz real do monitor">
                  <StackPanel Orientation="Horizontal">
                    <TextBlock Text="&#x26A1;" Foreground="#D8B4FE" FontSize="12" VerticalAlignment="Center" Margin="0,0,6,0"/>
                    <TextBlock Text="Ajustar para minha tela" FontWeight="SemiBold" Foreground="#D8B4FE"/>
                  </StackPanel>
                </Button>
                <TextBlock Style="{StaticResource Hint}" FontSize="11" HorizontalAlignment="Center" Margin="0,6,0,0" Text="usa o Hz real do monitor"/>
              </StackPanel>
            </Grid>
          </Border>

          <!-- pasta do jogo -->
          <Border Style="{StaticResource Panel}" Padding="18,14,18,14">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" Margin="0,0,16,0">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,4" Text="PASTA DO JOGO"/>
                <TextBlock x:Name="GameDirText" FontSize="13" Foreground="#F2F2F5" TextTrimming="CharacterEllipsis"/>
              </StackPanel>
              <Button x:Name="BtnGameDir" Grid.Column="1" Style="{StaticResource Btn}" Content="Trocar pasta" VerticalAlignment="Center" FontSize="12.5"/>
            </Grid>
          </Border>

          <!-- verificacao do PC antes de jogar -->
          <Border Style="{StaticResource Panel}" Padding="18,14,18,14">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Top" Margin="0,0,16,0">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,8" Text="VERIFICAÇÃO DO PC"/>
                <StackPanel x:Name="PcCheckList"><TextBlock Text="Verificando o PC..." FontSize="12.5" Foreground="#8D82A8"/></StackPanel>
              </StackPanel>
              <Button x:Name="BtnPcCheck" Grid.Column="1" Style="{StaticResource Btn}" Content="Verificar de novo" FontSize="12.5" VerticalAlignment="Top"/>
            </Grid>
          </Border>

          <!-- saves -->
          <Border Style="{StaticResource Panel}" Padding="18,14,18,14">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" Margin="0,0,16,0">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,4" Text="SAVES"/>
                <TextBlock x:Name="SaveText" FontSize="13" Foreground="#F2F2F5" TextWrapping="Wrap" Text="Procurando jogos salvos..."/>
                <TextBlock Style="{StaticResource Hint}" FontSize="12" Margin="0,4,0,0" Text="Importar traz o save de outra pasta do Gengar Peek, StivenLarp, Larp ou VODKA. O save atual vira backup antes."/>
              </StackPanel>
              <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                <Button x:Name="BtnSaveOpen" Style="{StaticResource Btn}" Content="Abrir pasta" FontSize="12.5" Margin="0,0,8,0"/>
                <Button x:Name="BtnSaveImport" Style="{StaticResource Btn}" FontSize="12.5"><TextBlock Text="Importar save" FontWeight="SemiBold" Foreground="#D8B4FE"/></Button>
              </StackPanel>
            </Grid>
          </Border>

          <Border Background="#0F0A1A" BorderBrush="#33214F" BorderThickness="1" CornerRadius="10" Padding="16,12" Margin="0,0,0,4">
            <TextBlock Style="{StaticResource Hint}" Margin="0" FontSize="12.5">
              <Run Text="Dicas:" Foreground="#D8B4FE" FontWeight="Bold"/>
              <Run Text=" o F10 dentro do jogo continua ajustando tudo na hora. Feche Discord e navegador para sobrar RAM. Se algo ficar estranho, use Restaurar padrão com o jogo fechado."/>
            </TextBlock>
          </Border>
        </StackPanel>
      </ScrollViewer>

      <!-- pagina Graficos Avancados: submenu lateral de categorias + lista a direita -->
      <Grid x:Name="PageGraphics" Margin="32,22,22,0" Visibility="Collapsed">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
        <StackPanel Grid.Row="0">
          <TextBlock Style="{StaticResource Eyebrow}" Text="CONFIGURAÇÕES DO JOGO  /  AS MESMAS OPÇÕES DO F10"/>
          <TextBlock Style="{StaticResource PageTitle}" Text="Gráficos Avançados"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,6,0,16" Text="As mesmas opções gráficas do F10, para ajustar antes de abrir o jogo. Cada mudança é salva na hora no settings.ini. Padrão do jogo: deixa o valor que o jogo usaria. Geração de quadros e multiplicador ficam na aba Jogar."/>
        </StackPanel>
        <Grid Grid.Row="1">
          <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
          <Border x:Name="GraphicsTabsBox" Grid.Column="0" Background="#141020" BorderBrush="#2E2342" BorderThickness="1" CornerRadius="10" Padding="10,12,2,6" VerticalAlignment="Top" Width="218" Margin="0,0,18,0">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Margin="6,0,0,10" Text="CATEGORIAS"/>
              <StackPanel x:Name="GraphicsTabs"/>
            </StackPanel>
          </Border>
          <Grid Grid.Column="1">
            <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
            <Border Grid.Row="0" Background="#141020" BorderBrush="#2E2342" BorderThickness="1" CornerRadius="10" Padding="14,5,8,5" Margin="0,0,4,12">
              <Grid>
                <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
                <TextBlock Text="Buscar" FontSize="12" FontWeight="SemiBold" Foreground="#D8B4FE" VerticalAlignment="Center" Margin="0,0,12,0"/>
                <Grid Grid.Column="1">
                  <TextBox x:Name="GraphicsSearch" Background="Transparent" BorderThickness="0" Foreground="#F2F2F5" CaretBrush="#D8B4FE" SelectionBrush="#A855F7" FontSize="13" VerticalContentAlignment="Center" Height="30" Padding="0"/>
                  <TextBlock x:Name="GraphicsSearchHint" Text="Pesquisar opção por nome, chave, descrição ou valor...  (Ctrl+F)" Foreground="#8D82A8" FontSize="12.5" VerticalAlignment="Center" Margin="2,0,0,0" IsHitTestVisible="False"/>
                </Grid>
                <Button x:Name="BtnGraphicsSearchClear" Grid.Column="2" Style="{StaticResource Btn}" Content="Limpar" FontSize="11.5" Padding="10,5" Margin="8,0,0,0" Visibility="Collapsed"/>
              </Grid>
            </Border>
            <ScrollViewer x:Name="GraphicsScroll" Grid.Row="1" VerticalScrollBarVisibility="Hidden" Padding="0,0,4,10">
              <StackPanel x:Name="GraphicsList"/>
            </ScrollViewer>
          </Grid>
        </Grid>
      </Grid>

      <!-- pagina Orientacoes -->
      <ScrollViewer x:Name="PageGuide" VerticalScrollBarVisibility="Auto" Padding="32,22,20,24" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Style="{StaticResource Eyebrow}" Text="AJUDA E DESEMPENHO  /  GUIA COMPLETO"/>
          <TextBlock Style="{StaticResource PageTitle}" Text="Orientações"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,6,0,18" Text="Tudo o que ajuda o jogo a rodar liso e sem travadas na nossa build."/>

          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="1. ARQUIVO DE PAGINAÇÃO NO DISCO LOCAL C: (O MAIS IMPORTANTE)"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="O jogo usa muita memória. Quando a RAM enche, o Windows usa o arquivo de paginação no lugar dela. Se ele estiver num HD comum ou em outro disco, o jogo congela e engasga."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Altamente recomendado: deixe o arquivo de paginação só no Disco Local C:, de preferência num SSD NVMe, o mesmo do jogo. Deixe uns 40 GB livres no C:."/>
              <TextBlock x:Name="GuidePagefile" Style="{StaticResource Hint}" FontSize="13.5" Foreground="#D8B4FE" Margin="0,2,0,10" TextWrapping="Wrap" Text="Lendo o arquivo de paginação..."/>
              <Border Background="#0F0A1A" BorderBrush="#33214F" BorderThickness="1" CornerRadius="10" Padding="16,12,16,10">
                <StackPanel>
                  <TextBlock Style="{StaticResource Section}" Margin="0,0,0,8" Text="COMO TROCAR"/>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,4" Text="1.  Aperte Win + R, digite sysdm.cpl e aperte Enter."/>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,4" Text="2.  Na aba Avançado, em Desempenho, clique em Configurações."/>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,4" Text="3.  De novo na aba Avançado, em Memória virtual, clique em Alterar."/>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,4" Text="4.  Desmarque &quot;Gerenciar automaticamente o tamanho do arquivo de paginação de todas as unidades&quot;."/>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,4" Text="5.  Clique na unidade C:, marque &quot;Tamanho gerenciado pelo sistema&quot; e clique em Definir."/>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,4" Text="6.  Clique em cada outra unidade (D:, E:...), marque &quot;Sem arquivo de paginação&quot; e clique em Definir."/>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,0" Text="7.  Clique em OK em todas as janelas e reinicie o PC."/>
                </StackPanel>
              </Border>
            </StackPanel>
          </Border>

          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="14"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>

            <Border Grid.Row="0" Grid.Column="0" Style="{StaticResource Panel}" Padding="16,14,16,14">
              <StackPanel>
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,8" Text="2. JOGO E GENGAR PEEK NUM SSD"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0" Text="Deixe a pasta do jogo e a pasta do Gengar Peek num SSD, de preferência NVMe. Num HD comum, o jogo demora muito para carregar e engasga ao andar pela cidade."/>
              </StackPanel>
            </Border>
            <Border Grid.Row="0" Grid.Column="2" Style="{StaticResource Panel}" Padding="16,14,16,14">
              <StackPanel>
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,8" Text="3. PRIMEIRA ABERTURA: ESPERE OS SHADERS"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Na primeira vez, e depois de cada atualização, aparece &quot;Compilando pipelines&quot; no topo da tela. Deixe terminar: pode levar vários minutos. Nesse tempo o jogo fica mais lento e com engasgos, e isso é normal."/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0" Text="Depois disso, o jogo abre em poucos segundos. Não apague a pasta cache: é nela que ficam os shaders prontos."/>
              </StackPanel>
            </Border>

            <Border Grid.Row="1" Grid.Column="0" Style="{StaticResource Panel}" Padding="16,14,16,14">
              <StackPanel>
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,8" Text="4. CACHE DE SHADERS DA NVIDIA"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0" Text="No Painel de Controle da NVIDIA, em Gerenciar as configurações em 3D, mude &quot;Tamanho do cache do sombreador&quot; para 10 GB ou Ilimitado. Com o padrão, o cache enche e o jogo volta a compilar."/>
              </StackPanel>
            </Border>
            <Border Grid.Row="1" Grid.Column="2" Style="{StaticResource Panel}" Padding="16,14,16,14">
              <StackPanel>
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,8" Text="5. AGENDAMENTO DE GPU ACELERADO POR HARDWARE"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0" Text="Ligue em Configurações do Windows &gt; Sistema &gt; Tela &gt; Gráficos &gt; Alterar configurações gráficas padrão. Reinicie o PC depois. O Frame Generation precisa dele ligado."/>
              </StackPanel>
            </Border>

            <Border Grid.Row="2" Grid.Column="0" Style="{StaticResource Panel}" Padding="16,14,16,14">
              <StackPanel>
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,8" Text="6. DRIVER DE VÍDEO E PROGRAMAS ABERTOS"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Mantenha o driver da NVIDIA atualizado."/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0" Text="Com 16 GB de RAM, feche navegador, Discord com vídeo e outros programas pesados antes de jogar: sobra mais memória para o jogo."/>
              </StackPanel>
            </Border>
            <Border Grid.Row="2" Grid.Column="2" Style="{StaticResource Panel}" Padding="16,14,16,14">
              <StackPanel>
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,8" Text="7. DENTRO DO JOGO"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="F10 abre as configurações. Q/E (LB/RB no controle) trocam de aba, as setas mudam a opção na hora e M troca para o menu clássico."/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="F9 mostra o FPS. No segundo toque aparece o painel completo, e no terceiro o contador é desligado."/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Prefira o modo de exibição sem borda. Trocar o modo de exibição com a geração de quadros ligada pode congelar a tela por alguns segundos."/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0" Text="Para mexer no settings.ini à mão, feche o jogo antes."/>
              </StackPanel>
            </Border>

            <Border Grid.Row="3" Grid.Column="0" Grid.ColumnSpan="3" Style="{StaticResource Panel}" Padding="16,14,16,14">
              <StackPanel>
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,8" Text="8. CONTROLE"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0" Text="Ligue o controle antes de abrir o jogo. Com ele ligado, o jogo mostra os botões do controle e esconde o cursor do mouse."/>
              </StackPanel>
            </Border>
          </Grid>

          <Border Style="{StaticResource Panel}" Padding="18,16,18,16" Margin="0,0,0,4">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" Margin="0,0,14,0">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,6" Text="DÚVIDAS E AJUDA"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0"><Run Text="Precisa de ajuda ou tem alguma dúvida? Entre no servidor do Discord. Meu usuário: "/><Run Text="stiven2801" Foreground="#D8B4FE" FontWeight="Bold"/></TextBlock>
              </StackPanel>
              <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                <Button x:Name="BtnServerGuide" Style="{StaticResource Btn}" Content="Entrar no servidor" FontSize="12.5" Margin="0,0,8,0"/>
                <Button x:Name="BtnDiscordGuide" Style="{StaticResource Btn}" Content="Copiar usuário" FontSize="12.5"/>
              </StackPanel>
            </Grid>
          </Border>
        </StackPanel>
      </ScrollViewer>

      <!-- pagina Correcoes realizadas -->
      <ScrollViewer x:Name="PageFixes" VerticalScrollBarVisibility="Auto" Padding="32,22,20,24" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Style="{StaticResource Eyebrow}" Text="HISTÓRICO DA BUILD  /  MELHORIAS"/>
          <TextBlock Style="{StaticResource PageTitle}" Text="Correções realizadas"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,6,0,18" Text="Tudo o que foi corrigido e melhorado no Gengar Peek até agora, incluindo erros do VODKA e do Larp que a nossa build resolveu."/>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,14">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="DESEMPENHO E ESTABILIDADE"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Menos engasgos durante o jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Correção oficial da NVIDIA para os blocos que apareciam nas sombras do sol."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Menos uso de memória RAM: acabou com os congelamentos em PCs com 16 GB."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Shaders compilados em 4 threads: a primeira abertura fica mais rápida."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Núcleo trocado para o VODKA, mais rápido e estável."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Suporte experimental a placas AMD: o launcher detecta a placa e abre o núcleo do Larp nas AMD e o VODKA nas NVIDIA."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Núcleo para AMD trocado para o larp-amd 4.7.3, com todas as nossas melhorias mantidas."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Abertura em uns 10 segundos depois da primeira vez (VODKA 0.5.5)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Mais pipelines preparados no carregamento, para reduzir travadas em cutscenes e áreas movimentadas (VODKA 0.6.0). Quanto mais RAM livre, melhor."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Corrigidas a franja colorida na beira da água e geometrias inválidas no ray tracing (VODKA 0.6.0)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Corrigidos os blocos brancos e rosa na fumaça das boates (VODKA 0.6.1)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Menos travadas ao mirar, dar zoom e em tiroteios (VODKA 0.6.1 e 0.6.2)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="O menu inicial responde enquanto os pipelines compilam (VODKA 0.6.3)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Núcleo NVIDIA atualizado para o VODKA 0.7.1, com o 6x, o português e o visual do Gengar Peek mantidos."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Sombras: correção para os blocos quadrados e o granulado perto de lâmpadas (VODKA 0.7.0)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Água: correção para os pontos coloridos e as franjas claras na beira, à noite (VODKA 0.7.1)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Fumaça e partículas: correção para o pisca-pisca e as texturas trocadas (VODKA 0.7.1)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="O jogo salva em segundo plano, para não travar a imagem enquanto grava (VODKA 0.7.0)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Campo de visão em 1ª pessoa e tamanho do painel F9 ajustáveis no F10."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="GTX série 16 (1630, 1650 e 1660): núcleo próprio com correção de luz e sombras, em teste. Correção de EkaL (KittyX FPS)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Aviso ao clicar em JOGAR com o RivaTuner aberto junto com o MFG Super Motion, que podia fechar o jogo na abertura."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Corrigida a fumaça e as explosões vermelhas/laranja à noite e em lugares fechados."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Corrigido o chuviscado que aparecia no DLSS Ray Reconstruction."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Novas resoluções 16:10 (1920x1200, 2560x1600 e outras)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Resolução até 4K fácil de escolher no launcher e também no F10, em NVIDIA e AMD."/></Grid>
              <Grid Margin="0,0,0,0"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="DLSS padrão em Balanceado: melhor equilíbrio entre imagem e FPS."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,14">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="GERAÇÃO DE QUADROS"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="MFG Super Motion: o DLSS Frame Generation liberado nas RTX 2000 e 3000."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Geração de quadros liberada até 6x (o VODKA oficial vai até 4x)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Estilo &quot;Fluidez alta, imagem mais limpa&quot; (modelo completo) como padrão recomendado."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="DLSS FG nativo para RTX 40 e 50, sem mods. Nas RTX 50, já vem marcado e vai até 6x."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="XeSS FG, o gerador da Intel, nas placas AMD (2x). O MVFG continua, até 6x."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Chave para desligar a geração de quadros direto no launcher, em NVIDIA e AMD."/></Grid>
              <Grid Margin="0,0,0,0"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="O 6x não cai mais para 4x quando o Frame Generation é religado (depois de um Alt+Tab, por exemplo)."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,14">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="MENU F10 E PAINEL F9"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="F10, painel F9 e aviso de compilação traduzidos para português, com 25 opções que faltavam."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="F10 com visual novo (o do Larp): abas no topo e a explicação de cada opção ao lado. A tecla M volta para o menu clássico."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Corrigido o travamento ao mexer nas opções do F10 com as setas."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Setas mudam a opção na hora; LB/RB (ou Q/E) trocam de aba."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Corrigido o jogo sem controle depois de fechar o F10 (precisava clicar para voltar a jogar)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="O rodapé do F10 mostra os botões do controle quando ele está ligado."/></Grid>
              <Grid Margin="0,0,0,0"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Painel F9 com o FPS da geração de quadros em destaque e o FPS base do jogo ao lado."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,14">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="CONTROLE E MOUSE"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Um analógico com drift leve não trava mais o controle nem troca os ícones da tela para o teclado."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Com o controle ligado, os ícones do jogo ficam sempre os do controle."/></Grid>
              <Grid Margin="0,0,0,0"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Cursor do Windows escondido no jogo, no mapa e nos menus quando o controle está em uso."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,14">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="LAUNCHER"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Launcher Gengar Peek, em roxo personalizado, com a escolha da pasta do jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Gráficos Avançados: mais de 100 opções gráficas em abas por categoria, para ajustar fora do jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Aviso quando sai uma versão nova, e pacote de atualização para quem já tem a build."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Importar save acha sozinho os saves do Larp, do LarpCity e do VODKA, e faz backup do atual antes."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Corrigida a confirmação do Importar save, que dizia 0 jogos salvos mesmo quando havia save."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Aviso do Agendamento de GPU acelerado por hardware, sem o falso &quot;desligado&quot;."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="&quot;Restaurar padrão&quot; volta tudo ao padrão do Gengar Peek, inclusive o menu F10 novo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="Título da janela do jogo com o nome Gengar Peek."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="AMD (experimental): F9, F10 e aviso de compilação com o mesmo visual roxo da versão NVIDIA."/></Grid>
              <Grid Margin="0,0,0,0"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#A855F7" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Margin="0" Text="v1.5.0: tema novo no estilo do launcher da Julia, com barra superior, abas em sublinhado, cartões de borda fina, botões em pílula, submenu lateral nos Gráficos e rodapé com versão, música e atalhos."/></Grid>
            </StackPanel>
          </Border>
        </StackPanel>
      </ScrollViewer>

<!-- >>> SO-NO-ZIP -->
      <!-- pagina Apoie meu projeto (opcional; so aparece se existir bin\assets\pix.png) -->
      <ScrollViewer x:Name="PageSupport" VerticalScrollBarVisibility="Auto" Padding="32,22,20,24" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Style="{StaticResource Eyebrow}" Text="COMUNIDADE  /  OPCIONAL"/>
          <TextBlock Style="{StaticResource PageTitle}"><Run Text="Apoie meu projeto"/><Run Text="  (opcional)" FontSize="16" FontWeight="Normal" Foreground="#B9AED6"/></TextBlock>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,6,0,18" Text="O Gengar Peek é gratuito para todos. Esta página é só para quem quiser dar uma força."/>
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="18"/><ColumnDefinition Width="360"/></Grid.ColumnDefinitions>
            <Border Grid.Column="0" Style="{StaticResource Panel}" Padding="20,18,20,18" VerticalAlignment="Top">
              <StackPanel>
                <TextBlock Style="{StaticResource Section}" Foreground="#A855F7" Text="MUITO OBRIGADO POR ESTAR AQUI!"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="14" Margin="0,0,0,10" Text="Fico muito feliz que você esteja usando o Gengar Peek. Só de você jogar e me contar o que achou, já me ajuda bastante."/>
                <TextBlock Style="{StaticResource Hint}" FontSize="14" Margin="0,0,0,10" Text="Eu cuido de tudo sozinho, no meu tempo livre e com muito carinho: a programação, os testes, a tradução, os vídeos e o suporte no servidor do Discord."/>
                <TextBlock Style="{StaticResource Hint}" FontSize="14" Margin="0,0,0,10" Text="Para programar e recompilar a build, conto com ferramentas de inteligência artificial, que são pagas. Hoje esses gastos saem do meu bolso, e faço isso com gosto, porque amo este projeto e a franquia GTA fez parte da minha infância."/>
                <TextBlock Style="{StaticResource Hint}" FontSize="14" Margin="0" Text="Se não puder contribuir, está tudo bem, de verdade! Um like no vídeo, um log enviado ou uma ajuda a quem está começando já significam muito para mim."/>
              </StackPanel>
            </Border>
            <Border Grid.Column="2" Style="{StaticResource Panel}" Padding="20,18,20,18" VerticalAlignment="Top">
              <StackPanel>
                <Border Background="White" CornerRadius="10" Padding="5" HorizontalAlignment="Center" Margin="0,0,0,14">
                  <Image x:Name="PixImg" Width="190" Height="190" RenderOptions.BitmapScalingMode="HighQuality"/>
                </Border>
                <TextBlock Style="{StaticResource Section}" Foreground="#A855F7" Text="SE QUISER ME INCENTIVAR A CONTINUAR"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0" Text="Se gostou do meu trabalho e quiser fazer um agrado, fique à vontade para usar o Pix ao lado, com o valor que preferir. Qualquer ajuda é recebida com muita gratidão e me anima a continuar melhorando o projeto. A build e o suporte são os mesmos para todo mundo."/>
                <TextBlock Style="{StaticResource Hint}" FontSize="12.5" Margin="0,12,0,0"><Run Text="Por segurança, confira o nome no app do banco: "/><Run Text="Stivenalisson Melo da Cunha" Foreground="#D8B4FE" FontWeight="Bold"/></TextBlock>
                <Button x:Name="BtnPix" Style="{StaticResource BtnPrimary}" Content="Copiar código Pix" HorizontalAlignment="Left" Margin="0,14,0,0" FontSize="12.5" Padding="16,9"/>
              </StackPanel>
            </Border>
          </Grid>
          <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="2,4,0,0"><Run Text="Obrigado de coração por fazer parte disso! "/><Run Text="&#x2665;" Foreground="#A855F7"/></TextBlock>
          <TextBlock Style="{StaticResource Hint}" FontSize="12" Margin="2,8,0,12" Text="Projeto de fã, sem ligação com a Rockstar Games. Fork baseado no VODKA e no Larp."/>
        </StackPanel>
      </ScrollViewer>
<!-- <<< SO-NO-ZIP -->

      <!-- pagina Sobre e creditos -->
      <ScrollViewer x:Name="PageAbout" VerticalScrollBarVisibility="Auto" Padding="32,22,20,24" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Style="{StaticResource Eyebrow}" Text="COMUNIDADE  /  CRÉDITOS"/>
          <TextBlock Style="{StaticResource PageTitle}" Text="Sobre e créditos"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,6,0,18" Text="Quem faz, de onde vem e como participar da comunidade do Gengar Peek."/>
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="18"/><ColumnDefinition Width="330"/></Grid.ColumnDefinitions>
            <StackPanel Grid.Column="0">
              <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
                <StackPanel>
                  <TextBlock Style="{StaticResource Section}" Text="O QUE É O GENGAR PEEK"/>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0" Text="O Gengar Peek é o launcher roxo do StivenLVDK, que reúne as melhores features do Larp e do VODKA em uma coisa só, otimizada."/>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,8,0,0" Text="Tudo traduzido para português, com a geração de quadros (MFG Super Motion) liberada em até 6x para as placas de vídeo RTX das séries 2000 e 3000."/>
                </StackPanel>
              </Border>
              <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
                <StackPanel>
                  <TextBlock Style="{StaticResource Section}" Text="QUEM FEZ"/>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0"><Run Text="Build feita por "/><Run Text="Stiven Melo" Foreground="#D8B4FE" FontWeight="Bold"/><Run Text=", um grande fã da franquia Grand Theft Auto desde 2006."/></TextBlock>
                </StackPanel>
              </Border>
              <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
                <StackPanel>
                  <TextBlock Style="{StaticResource Section}" Text="CRÉDITOS"/>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8"><Run Text="Larp (LarpCity), o projeto original e base das features, GPL-3.0: "/><Hyperlink NavigateUri="https://github.com/larpcity/larp" Foreground="#D8B4FE">github.com/larpcity/larp</Hyperlink></TextBlock>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8"><Run Text="larp-amd, por iceboerg00, GPL-3.0 (a base do núcleo para AMD): "/><Hyperlink NavigateUri="https://github.com/iceboerg00/larp-amd" Foreground="#D8B4FE">github.com/iceboerg00/larp-amd</Hyperlink></TextBlock>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8"><Run Text="VODKA, por skuza, GPL-3.0 (o núcleo para NVIDIA, aqui recompilado com 6x e em português): "/><Hyperlink NavigateUri="https://github.com/skuza-oss/vodka" Foreground="#D8B4FE">github.com/skuza-oss/vodka</Hyperlink></TextBlock>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8" Text="Correção de luz e sombras para GTX série 16: EkaL (KittyX FPS)."/>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8" Text="MFG Super Motion (dlssg_sm86), por sdli1995, MIT."/>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0" Text="NVIDIA Streamline e DLSS. Intel XeSS Frame Generation."/>
                </StackPanel>
              </Border>
              <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
                <StackPanel>
                  <TextBlock Style="{StaticResource Section}" Text="STIVENLVDK NO GITHUB (PACOTE BASE)"/>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0"><Hyperlink NavigateUri="https://github.com/Stiven0101/StivenLVDK" Foreground="#D8B4FE">github.com/Stiven0101/StivenLVDK</Hyperlink></TextBlock>
                </StackPanel>
              </Border>
            </StackPanel>
            <StackPanel Grid.Column="2">
              <Border Style="{StaticResource Panel}" Padding="18,16,18,16" Background="#151022">
                <StackPanel>
                  <TextBlock Style="{StaticResource Section}" Margin="0,0,0,6" Text="DÚVIDAS E AJUDA"/>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,12"><Run Text="Precisa de ajuda ou tem alguma dúvida? Entre no servidor do Discord. Meu usuário: "/><Run Text="stiven2801" Foreground="#D8B4FE" FontWeight="Bold"/></TextBlock>
                  <Button x:Name="BtnServerAbout" Style="{StaticResource Btn}" Content="Entrar no servidor" FontSize="12.5" HorizontalAlignment="Left" Margin="0,0,0,8"/>
                  <Button x:Name="BtnDiscord" Style="{StaticResource Btn}" Content="Copiar usuário" FontSize="12.5" HorizontalAlignment="Left"/>
                </StackPanel>
              </Border>
              <Border Style="{StaticResource Panel}" Padding="18,16,18,16" Background="#151022">
                <StackPanel>
                  <TextBlock Style="{StaticResource Section}" Text="PROJETO DE FÃ"/>
                  <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0" Text="Sem ligação com a Rockstar Games ou com os donos das marcas citadas. O launcher é distribuído junto com o pacote base do StivenLVDK v3.9, sob GPL-3.0."/>
                </StackPanel>
              </Border>
            </StackPanel>
          </Grid>
        </StackPanel>
      </ScrollViewer>
    </Grid>

    <!-- rodape: barra de acao + faixa de status com versao, musica e atalhos -->
    <Grid Grid.Row="2">
      <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
      <Border Grid.Row="0" Background="#0D0918" BorderBrush="#2E2342" BorderThickness="0,1,0,0" Padding="24,11,24,11">
        <Grid>
          <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
          <StackPanel Orientation="Horizontal" VerticalAlignment="Center" Margin="0,0,16,0">
            <Border Background="#141020" BorderBrush="#2E2342" BorderThickness="1" CornerRadius="13" Padding="11,5,13,5">
              <StackPanel Orientation="Horizontal">
                <Ellipse Width="7" Height="7" Fill="#A855F7" Margin="0,0,8,0" VerticalAlignment="Center"/>
                <TextBlock x:Name="Status" Style="{StaticResource Hint}" Margin="0" Foreground="#B9AED6" FontSize="12" FontWeight="SemiBold" Text="Pronto para jogar." VerticalAlignment="Center" MaxWidth="500" TextWrapping="NoWrap" TextTrimming="CharacterEllipsis" ToolTip="{Binding Text, RelativeSource={RelativeSource Self}}"/>
              </StackPanel>
            </Border>
          </StackPanel>
          <Button x:Name="BtnRestore" Grid.Column="1" Style="{StaticResource Btn}" Content="Restaurar padrão" Margin="0,0,8,0" ToolTip="Volta as escolhas ao padrão do Gengar Peek (guarda backup antes)"/>
          <Button x:Name="BtnFolder" Grid.Column="2" Style="{StaticResource Btn}" Content="Abrir pasta" Margin="0,0,12,0" ToolTip="Abrir a pasta do Gengar Peek no Explorer"/>
          <Button x:Name="BtnPlay" Grid.Column="3" Cursor="Hand" ToolTip="Abrir o jogo com as escolhas atuais">
            <Button.Template>
              <ControlTemplate TargetType="Button">
                <Border x:Name="b" CornerRadius="17" Padding="26,11" Background="#A855F7">
                  <Border.Effect><DropShadowEffect BlurRadius="16" ShadowDepth="0" Color="#A855F7" Opacity="0.32"/></Border.Effect>
                  <StackPanel Orientation="Horizontal">
                    <TextBlock Text="&#x25B6;" FontSize="12" Foreground="#0B0714" VerticalAlignment="Center" Margin="0,0,9,0"/>
                    <TextBlock Text="JOGAR" FontSize="15" FontWeight="Black" Foreground="#0B0714"/>
                  </StackPanel>
                </Border>
                <ControlTemplate.Triggers>
                  <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#C084FC"/></Trigger>
                  <Trigger Property="IsPressed" Value="True"><Setter TargetName="b" Property="Background" Value="#9333EA"/></Trigger>
                  <Trigger Property="IsEnabled" Value="False"><Setter TargetName="b" Property="Opacity" Value="0.4"/></Trigger>
                </ControlTemplate.Triggers>
              </ControlTemplate>
            </Button.Template>
          </Button>
        </Grid>
      </Border>
      <Border Grid.Row="1" Background="#090612" BorderBrush="#1E1630" BorderThickness="0,1,0,0" Padding="24,6,24,6">
        <Grid>
          <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
          <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
            <TextBlock FontSize="10.5" Foreground="#D8B4FE" FontWeight="Bold" Text="Gengar Peek"/>
            <TextBlock x:Name="VerRun" FontSize="10.5" Foreground="#D8B4FE" FontWeight="SemiBold" Text=""/>
            <TextBlock FontSize="10.5" Foreground="#8D82A8" Text="  ·  Projeto de fã da comunidade, sem ligação com a Rockstar Games."/>
             <Button x:Name="BtnUpdate" Style="{StaticResource Btn}" Padding="8,2" Margin="12,0,0,0" VerticalAlignment="Center" ToolTip="Procurar e instalar uma atualização do Gengar Peek">
              <StackPanel Orientation="Horizontal">
                <TextBlock x:Name="UpdateIcon" Text="&#x21BB;" FontSize="11" Foreground="#D8B4FE" VerticalAlignment="Center" Margin="0,0,5,0"/>
                <TextBlock x:Name="UpdateText" Text="Atualizar" FontSize="10.5" FontWeight="SemiBold" Foreground="#D8B4FE"/>
              </StackPanel>
            </Button>
          </StackPanel>
          <StackPanel Grid.Column="1" Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,18,0">
            <Button x:Name="BtnServer" Style="{StaticResource Btn}" Padding="9,3" Margin="0,0,14,0" ToolTip="Servidor no Discord: ajuda, novidades e comunidade"><StackPanel Orientation="Horizontal"><Ellipse Width="6" Height="6" Fill="#A855F7" VerticalAlignment="Center" Margin="0,0,6,0"/><TextBlock Text="Servidor no Discord" FontSize="10.5" FontWeight="SemiBold" Foreground="#D8B4FE"/></StackPanel></Button>
            <TextBlock Text="&#x266A;" FontSize="11" Foreground="#A855F7" VerticalAlignment="Center" Margin="0,0,7,0"/>
            <Button x:Name="BtnMusicToggle" Style="{StaticResource Btn}" Padding="9,3" Margin="0,0,6,0" ToolTip="Parar a música">
              <StackPanel Orientation="Horizontal">
                <TextBlock x:Name="MusicToggleIcon" Text="&#x25A0;" FontSize="8.5" Foreground="#D8B4FE" VerticalAlignment="Center" Margin="0,0,5,0"/>
                <TextBlock x:Name="MusicToggleText" Text="Parar" FontSize="10.5" FontWeight="SemiBold" Foreground="#D8B4FE"/>
              </StackPanel>
            </Button>
            <Button x:Name="BtnMusicVol" Style="{StaticResource Btn}" Padding="9,3" MinWidth="56" ToolTip="Volume da música: clique para mudar (10% → 25% → 50% → 75% → 100% → mudo)">
              <TextBlock x:Name="MusicVolText" Text="Vol 10%" FontSize="10.5" FontWeight="SemiBold" Foreground="#D8B4FE"/>
            </Button>
          </StackPanel>
          <StackPanel Grid.Column="2" Orientation="Horizontal" VerticalAlignment="Center">
            <Border Style="{StaticResource KeyCap}"><TextBlock Text="Ctrl+F" FontSize="9.5" FontWeight="Bold" Foreground="#B9AED6"/></Border>
            <TextBlock Text="Buscar" FontSize="10.5" Foreground="#8D82A8" Margin="5,0,12,0" VerticalAlignment="Center"/>
            <Border Style="{StaticResource KeyCap}"><TextBlock Text="Esc" FontSize="9.5" FontWeight="Bold" Foreground="#B9AED6"/></Border>
            <TextBlock Text="Limpar" FontSize="10.5" Foreground="#8D82A8" Margin="5,0,0,0" VerticalAlignment="Center"/>
          </StackPanel>
        </Grid>
      </Border>
    </Grid>

    <!-- primeira vez: escolher a pasta do jogo -->
    <Border x:Name="Welcome" Grid.RowSpan="3" Background="#F20B0714" Visibility="Collapsed">
      <Border Background="#141020" BorderBrush="#2E2342" BorderThickness="1" CornerRadius="16" Width="560" Padding="36,30,36,28" HorizontalAlignment="Center" VerticalAlignment="Center">
        <StackPanel>
          <TextBlock Style="{StaticResource Eyebrow}" HorizontalAlignment="Center" Text="PRIMEIRA VEZ  /  CONFIGURAÇÃO" Margin="0,0,0,2"/>
          <Image x:Name="WelcomeLogo" Height="150" HorizontalAlignment="Center" Margin="0,-4,0,6" RenderOptions.BitmapScalingMode="HighQuality"/>
          <TextBlock FontSize="30" FontWeight="Black" HorizontalAlignment="Center">
            <Run Text="Bem-vindo ao " Foreground="#F2F2F5"/><Run Text="Gengar" Foreground="#F2F2F5"/><Run Text=" Peek" Foreground="#A855F7"/>
          </TextBlock>
          <TextBlock Style="{StaticResource Hint}" FontSize="13.5" TextAlignment="Center" Margin="0,12,0,0" Text="Para começar, escolha a pasta raiz do jogo: a pasta que tem o arquivo game_scarlett_master.exe."/>
          <TextBlock Style="{StaticResource Hint}" FontSize="12.5" TextAlignment="Center" Margin="0,8,0,0" Text="Isso só é pedido uma vez. Depois é só escolher como jogar e clicar em JOGAR."/>
          <Button x:Name="BtnWelcome" Style="{StaticResource BtnPrimary}" Margin="0,22,0,0" HorizontalAlignment="Center" Padding="24,11" FontSize="13.5" Content="Escolher pasta do jogo"/>
          <TextBlock x:Name="WelcomeStatus" Style="{StaticResource Hint}" TextAlignment="Center" Foreground="#FF6B6B" Margin="0,12,0,0"/>
          <Button x:Name="BtnWelcomeClose" Style="{StaticResource Btn}" Margin="0,16,0,0" HorizontalAlignment="Center" Content="Fechar"/>
        </StackPanel>
      </Border>
    </Border>

    <!-- primeira vez: orientacao do arquivo de paginacao -->
    <Border x:Name="Guide" Grid.RowSpan="3" Background="#F20B0714" Visibility="Collapsed">
      <Border Background="#141020" BorderBrush="#2E2342" BorderThickness="1" CornerRadius="16" Width="660" Padding="32,28,32,26" HorizontalAlignment="Center" VerticalAlignment="Center">
        <StackPanel>
          <TextBlock Style="{StaticResource Eyebrow}" HorizontalAlignment="Center" Text="ORIENTAÇÃO RÁPIDA  /  ARQUIVO DE PAGINAÇÃO" Margin="0,0,0,6"/>
          <TextBlock FontSize="26" FontWeight="Black" HorizontalAlignment="Center" Foreground="#F2F2F5" Text="Antes de jogar"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="13.5" TextAlignment="Center" Margin="0,10,0,12" TextWrapping="Wrap" Text="É altamente recomendado deixar o arquivo de paginação do Windows no Disco Local C:, de preferência num SSD NVMe, junto com o jogo. Sem isso o jogo pode congelar e engasgar quando a memória RAM enche."/>
          <TextBlock x:Name="GuidePagefilePop" Style="{StaticResource Hint}" FontSize="13.5" Foreground="#D8B4FE" TextAlignment="Center" Margin="0,0,0,12" TextWrapping="Wrap" Text="Lendo o arquivo de paginação..."/>
          <Border Background="#0F0A1A" BorderBrush="#33214F" BorderThickness="1" CornerRadius="10" Padding="16,12,16,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Margin="0,0,0,8" Text="COMO TROCAR"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,4" Text="1.  Aperte Win + R, digite sysdm.cpl e aperte Enter."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,4" Text="2.  Na aba Avançado, em Desempenho, clique em Configurações."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,4" Text="3.  De novo na aba Avançado, em Memória virtual, clique em Alterar."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,4" Text="4.  Desmarque &quot;Gerenciar automaticamente o tamanho do arquivo de paginação de todas as unidades&quot;."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,4" Text="5.  Clique na unidade C:, marque &quot;Tamanho gerenciado pelo sistema&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,4" Text="6.  Clique em cada outra unidade (D:, E:...), marque &quot;Sem arquivo de paginação&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,0" Text="7.  Clique em OK em todas as janelas e reinicie o PC."/>
            </StackPanel>
          </Border>
          <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,18,0,0">
            <Button x:Name="BtnGuideAll" Style="{StaticResource Btn}" Margin="0,0,10,0" Content="Ver todas as orientações"/>
            <Button x:Name="BtnGuideOk" Style="{StaticResource BtnPrimary}" Content="Entendi"/>
          </StackPanel>
          <TextBlock Style="{StaticResource Hint}" FontSize="12" TextAlignment="Center" Margin="0,12,0,0" Text="Esta janela só aparece uma vez. As orientações ficam na aba Orientações, no menu do topo."/>
        </StackPanel>
      </Border>
    </Border>
  </Grid>
</Window>
'@

$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
Write-Timing 'xaml'
# Musica de abertura: bin\assets\genkar.mp3 em loop, volume padrao em 10%, pelo MediaPlayer do Windows (WinRT).
# v1.3: botoes de parar/tocar e volume no rodape; o volume escolhido fica em bin\launcher.json (music_volume).
$music = $null
$musicFile = Join-Path $bin 'assets\genkar.mp3'
$musicLevels = @(10, 25, 50, 75, 100, 0)
$script:musicPct = 10
if ($state.ContainsKey('music_volume')) { try { $sv = [int]$state['music_volume']; if ($musicLevels -contains $sv) { $script:musicPct = $sv } } catch {} }
$script:musicVolume = $script:musicPct / 100.0
$script:musicStopped = $false
if ((Test-Path $musicFile) -and -not $env:STIVENLARP_LAUNCHER_SNAPSHOT) {
    try {
        [void][Windows.Media.Playback.MediaPlayer, Windows.Media.Playback, ContentType = WindowsRuntime]
        [void][Windows.Media.Core.MediaSource, Windows.Media.Core, ContentType = WindowsRuntime]
        $music = New-Object Windows.Media.Playback.MediaPlayer
        $music.Volume = $script:musicVolume
        $music.IsLoopingEnabled = $true
        $music.AutoPlay = $true
        $music.Source = [Windows.Media.Core.MediaSource]::CreateFromUri([Uri]$musicFile)
        $win.Add_Closed({ if ($music) { try { $music.Pause(); $music.Dispose() } catch {} } })
    } catch { $music = $null }
}
function Update-MusicUi {
    $soft = $win.FindResource('PinkSoft'); $muted = $win.FindResource('Muted')
    $vol = $win.FindName('MusicVolText')
    $vol.Text = $(if ($script:musicPct -le 0) { 'Mudo' } else { "Vol $($script:musicPct)%" })
    $vol.Foreground = $(if ($script:musicPct -le 0) { $muted } else { $soft })
    $tw = $win.FindName('MusicToggleText'); $ic = $win.FindName('MusicToggleIcon'); $tb = $win.FindName('BtnMusicToggle')
    if ($script:musicStopped) {
        $tw.Text = 'Tocar'; $ic.Text = [string][char]0x25B6
        $tw.Foreground = $muted; $ic.Foreground = $muted; $tb.ToolTip = 'Tocar a música'
    } else {
        $tw.Text = 'Parar'; $ic.Text = [string][char]0x25A0
        $tw.Foreground = $soft; $ic.Foreground = $soft; $tb.ToolTip = 'Parar a música'
    }
}
$win.FindName('BtnMusicToggle').Add_Click({
    $script:musicStopped = -not $script:musicStopped
    if ($music) { try { if ($script:musicStopped) { $music.Pause() } else { $music.Play() } } catch { Write-LauncherError 'musica' $_.Exception.Message } }
    Update-MusicUi
})
$win.FindName('BtnMusicVol').Add_Click({
    $idx = [array]::IndexOf($musicLevels, [int]$script:musicPct)
    $next = $musicLevels[($idx + 1) % $musicLevels.Count]
    $script:musicPct = $next
    $script:musicVolume = $next / 100.0
    if ($music) { try { $music.Volume = $script:musicVolume } catch { Write-LauncherError 'musica' $_.Exception.Message } }
    $state['music_volume'] = $next
    try { $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8 } catch {}
    Update-MusicUi
})
Update-MusicUi
$ui = @{}
'ModeDlss','ModeNative','NativeHint','ModeMvfg','ModeXess','ModeFsr','PresetBox','PresetC','PresetA','MultPanel','MultHint','ConS','ConX','FgOn','FgOff','GenBox',
'BtnRestore','BtnFolder','BtnPlay','Status','UpdateBox','GameDirText','BtnGameDir','Welcome','BtnWelcome','WelcomeStatus' |
    ForEach-Object { $ui[$_] = $win.FindName($_) }
# v1.2 (do larp-more-better): erro dentro de um clique/evento nao fecha o launcher: fica no log e no aviso de status
$win.Dispatcher.Add_UnhandledException({
    param($s, $e)
    Write-LauncherError 'evento' "$($e.Exception.Message) | $($e.Exception.StackTrace)"
    try { $ui.Status.Text = "Erro: $($e.Exception.Message)" } catch {}
    $e.Handled = $true
})
# ETAPA 40: janela sem a moldura do Windows (como o launcher do VODKA): arrastar, minimizar, fechar e as paginas.
$win.FindName('TitleBar').Add_MouseLeftButtonDown({ try { $win.DragMove() } catch {} })
$win.FindName('BtnMin').Add_Click({ $win.WindowState = 'Minimized' })
$win.FindName('BtnClose').Add_Click({ $win.Close() })
$win.FindName('BtnWelcomeClose').Add_Click({ $win.Close() })
$pages = @('PagePlay', 'PageGraphics', 'PageFixes', 'PageAbout', 'PageGuide')
function Show-Page([string]$name) {
    foreach ($p in $pages) { $win.FindName($p).Visibility = $(if ($p -eq $name) { 'Visible' } else { 'Collapsed' }) }
}
$win.FindName('NavPlay').Add_Checked({ Show-Page 'PagePlay' })
$win.FindName('NavGraphics').Add_Checked({ Show-Page 'PageGraphics'; Update-GraphicsPage })
$win.FindName('NavFixes').Add_Checked({ Show-Page 'PageFixes' })
$win.FindName('NavAbout').Add_Checked({ Show-Page 'PageAbout' })
$win.FindName('NavGuide').Add_Checked({ Show-Page 'PageGuide' })

# logo e icone (bin\assets). Sem os arquivos, o launcher abre igual, so sem a imagem.
function Read-Image([string]$path) {
    if (-not (Test-Path $path)) { return $null }
    $b = New-Object Windows.Media.Imaging.BitmapImage
    $b.BeginInit(); $b.CacheOption = 'OnLoad'; $b.UriSource = [Uri]$path; $b.EndInit(); $b.Freeze(); $b
}
$logoImg = Read-Image (Join-Path $bin 'assets\haunter-logo.png')
if ($logoImg) { $win.FindName('LogoImg').Source = $logoImg; $win.FindName('WelcomeLogo').Source = $logoImg }
# ETAPA 95: contato no Discord, nas abas Sobre e Orientacoes
foreach ($n in 'BtnDiscord', 'BtnDiscordGuide') {
    $win.FindName($n).Add_Click({
        try { [Windows.Clipboard]::SetText('stiven2801'); $this.Content = 'Copiado!' }
        catch { $this.Content = 'Tente de novo' }
    })
}
# ETAPA 98: convite permanente do servidor, no rodape e nas abas Sobre e Orientacoes
foreach ($n in 'BtnServer', 'BtnServerAbout', 'BtnServerGuide') { $win.FindName($n).Add_Click({ Start-Process $discordUrl }) }
# >>> SO-NO-ZIP
# ETAPA 93: Pix opcional, desde a ETAPA 106 na pagina propria. Some sozinho se faltar o pix.png. O QR (pix.png) e este codigo sao o mesmo "copia e cola", sem valor definido.
$pixCode = '00020126580014BR.GOV.BCB.PIX0136be065bcc-ba53-4dbd-8e98-c26238b31c295204000053039865802BR5925Stivenalisson Melo da Cun6009SAO PAULO621405102Dk4IIUepC6304391C'
$pixImg = Read-Image (Join-Path $bin 'assets\pix.png')
if ($pixImg) { $win.FindName('PixImg').Source = $pixImg; $win.FindName('NavSupport').Visibility = 'Visible' }
$pages += 'PageSupport'
$win.FindName('NavSupport').Add_Checked({ Show-Page 'PageSupport' })
$win.FindName('BtnPix').Add_Click({
    try { [Windows.Clipboard]::SetText($pixCode); $this.Content = 'Código copiado!' }
    catch { $this.Content = 'Não copiou, tente de novo' }
})
# <<< SO-NO-ZIP
$win.AddHandler([Windows.Documents.Hyperlink]::RequestNavigateEvent, [Windows.Navigation.RequestNavigateEventHandler]{ param($s, $e) Start-Process $e.Uri.AbsoluteUri; $e.Handled = $true })
$iconFile = Join-Path $bin 'assets\haunter-icon.ico'
if (Test-Path $iconFile) { try { $win.Icon = [Windows.Media.Imaging.BitmapFrame]::Create([Uri]$iconFile) } catch {} }

# --- pasta do jogo (game-dir.txt, o mesmo arquivo que o configure.cmd escreve) ---
$gameDirFile = Join-Path $here 'game-dir.txt'
$gameExe = 'game_scarlett_master.exe'
function Get-GameDir {
    if (-not (Test-Path $gameDirFile)) { return $null }
    $d = (Get-Content $gameDirFile -TotalCount 1 -Encoding UTF8).Trim()
    if ($d -and (Test-Path (Join-Path $d $gameExe))) { $d } else { $null }
}
function Show-GameDir {
    $d = Get-GameDir
    if ($d) {
        $ui.GameDirText.Text = $d; $ui.GameDirText.ToolTip = $d
        $ui.Welcome.Visibility = 'Collapsed'; $ui.BtnPlay.IsEnabled = $true
    } else {
        $ui.GameDirText.Text = 'nenhuma pasta escolhida'
        $ui.Welcome.Visibility = 'Visible'; $ui.BtnPlay.IsEnabled = $false
    }
    if (Get-Command Update-PcCheck -ErrorAction SilentlyContinue) { Update-PcCheck }
}
function Select-GameDir {
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = "Escolha a pasta raiz do jogo (a que tem o $gameExe)"
    $dlg.ShowNewFolderButton = $false
    $cur = Get-GameDir; if ($cur) { $dlg.SelectedPath = $cur }
    if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return $null }
    $pick = $dlg.SelectedPath
    if (Test-Path (Join-Path $pick $gameExe)) { return $pick }
    # aceita tambem a pasta logo acima, se so uma subpasta tiver o jogo
    $sub = @(Get-ChildItem $pick -Directory -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.FullName $gameExe) })
    if ($sub.Count -eq 1) { return $sub[0].FullName }
    throw "Não achei o $gameExe em $pick. Escolha a pasta que tem esse arquivo."
}
function Invoke-GameDirPick([System.Windows.Controls.TextBlock]$msg) {
    try {
        $d = Select-GameDir
        if (-not $d) { return }
        $d = (Resolve-Path $d).Path
        Set-Content -Path $gameDirFile -Value $d -Encoding UTF8
        $msg.Text = ''; $ui.Status.Text = 'Pasta do jogo salva.'
        Show-GameDir
    } catch { $msg.Text = $_.Exception.Message }
}
$ui.BtnWelcome.Add_Click({ Invoke-GameDirPick $ui.WelcomeStatus })
$ui.BtnGameDir.Add_Click({
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de trocar a pasta.'; return }
    Invoke-GameDirPick $ui.Status
})
$multButtons = @($ui.MultPanel.Children)

# placa de video: o DLSS FG nativo precisa de RTX 40/50; o MFG Super Motion, de NVIDIA (feito para RTX 20/30)
# ETAPA 81: o fabricante vem do codigo do hardware (bin\placa.ps1), o mesmo que o launch.ps1 usa
. (Join-Path $bin 'placa.ps1')
$gpuList = @(Get-GpuList)
if ($env:STIVENLARP_LAUNCHER_SNAPSHOT -and $env:STIVENLARP_LAUNCHER_FAKE_GPU) {   # so para conferir o visual
    $gpuList = @($env:STIVENLARP_LAUNCHER_FAKE_GPU -split ' / ' | ForEach-Object { [pscustomobject]@{ Name = $_; Id = 'PCI\VEN_' + $(if ($_ -match 'NVIDIA') { '10DE' } elseif ($_ -match 'AMD|Radeon') { '1002' } else { '8086' }) } })
}
$gpuPick = Select-Gpu $gpuList
$gpu = @{
    Name   = $gpuPick.Name
    Nvidia = $gpuPick.Vendor -eq 'nvidia'
    Amd    = $gpuPick.Vendor -eq 'amd'
    Rtx50  = $gpuPick.Name -match 'GeForce RTX\s*50[5-9]0'   # ETAPA 89: so as GeForce (Quadro RTX 5000 e RTX 5000 Ada nao sao serie 50)
    Rtx40  = $gpuPick.Name -match 'RTX\s*40\d\d'
    Gtx    = $gpuPick.Vendor -eq 'nvidia' -and $gpuPick.Name -match '\bGTX\b'   # ETAPA 91: sem DLSS
}
if (-not ($gpu.Rtx40 -or $gpu.Rtx50)) {
    $ui.ModeNative.IsEnabled = $false
    $ui.NativeHint.Text = "Para RTX 40/50, é a melhor opção possível: o Frame Generation nativo da placa, sem mods. Sua placa: $($gpu.Name)."
}
# ETAPA 89: serie 50 -> o DLSS FG nativo vem primeiro, recomendado e marcado. Vai ate 6x com o driver 595.97 ou mais novo
# (DLSS 4.5). Com driver antigo o nucleo baixa sozinho para o que a placa aceitar (4x).
$gpu.Driver = 0
if ($gpu.Rtx50) {
    $win.FindName('DlssBadge').Visibility = 'Collapsed'
    $win.FindName('NativeBadge').Visibility = 'Visible'
    $title = $win.FindName('OtherGenTitle'); $grid = $win.FindName('OtherGenGrid'); $box = $ui.ModeDlss.Parent
    $box.Children.Remove($title); $box.Children.Remove($grid)
    $at = $box.Children.IndexOf($ui.ModeDlss)
    $box.Children.Insert($at, $grid); $box.Children.Insert($at + 1, $title)
    $title.Margin = '0,12,0,8'
    $ui.NativeHint.Text = 'O Frame Generation da sua RTX 50, sem mods. A melhor opção para a sua placa, de 2x a 6x.'
    try {
        # "32.0.15.9597" -> 595.97
        $dv = [string](Get-CimInstance Win32_VideoController -ErrorAction Stop | Where-Object { $_.PNPDeviceID -like 'PCI\VEN_10DE*' } | Select-Object -First 1).DriverVersion
        if ($env:STIVENLARP_LAUNCHER_SNAPSHOT -and $env:STIVENLARP_LAUNCHER_FAKE_DRIVER) { $dv = $env:STIVENLARP_LAUNCHER_FAKE_DRIVER }   # so para conferir o visual
        $n = $dv -replace '\D', ''
        if ($n.Length -ge 5) { $gpu.Driver = [int]$n.Substring($n.Length - 5) }
    } catch { }
}
# ETAPA 91: GTX nao tem DLSS -> o FSR 3 FG (2x) vem recomendado e marcado. O Super Motion continua clicavel para quem quiser testar.
if ($gpu.Gtx) {
    $win.FindName('DlssBadge').Visibility = 'Collapsed'
    $win.FindName('FsrBadge').Visibility = 'Visible'
    $win.FindName('GpuWarnTitle').Text = 'Placa GTX: sem suporte oficial'
    $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O Gengar Peek é feito para RTX, e o DLSS não existe nas GTX. Para tentar, use o FSR 3 FG, Series S e 1280x720. Há relatos de FPS baixo, interiores muito escuros e, em algumas GTX, jogo quase sem imagem."
    # ETAPA 113: a serie 16 tem um nucleo proprio (o launch.ps1 escolhe)
    if ($gpu.Name -match '\bGTX\s*16\d\d' -and (Test-Path (Join-Path $bin 'vodka-gtx16.exe')) -and (Test-Path (Join-Path $bin 'shader-replace-gtx16'))) {
        $win.FindName('GpuWarnTitle').Text = 'Placa GTX 16: correção em teste'
        $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O jogo abre com um núcleo próprio para a série 16, com a correção do EkaL (KittyX FPS) para as sombras pretas e os pixels coloridos. Ela desliga o ray tracing, que a placa não tem. Use o FSR 3 FG e o Series S."
    }
    $win.FindName('GpuWarnMore').Visibility = 'Collapsed'
    $win.FindName('GpuWarn').Visibility = 'Visible'
}
if (-not $gpu.Nvidia) {
    $ui.ModeDlss.IsEnabled = $false
    $ui.ModeDlss.ToolTip = "O MFG Super Motion usa o DLSS da NVIDIA. Sua placa: $($gpu.Name)."
}
# ETAPA 74: o VODKA so da suporte a NVIDIA. Se o Windows nao disser o nome da placa, nao avisa.
$gpuUnsupported = [bool]$gpu.Name -and -not $gpu.Nvidia -and -not $gpu.Amd
# ETAPA 80: placa AMD abre o nucleo do Larp (bin\larp-amd\larp.exe) em vez do VODKA. Geradores: MVFG (ate 6x) e FSR (2x).
if ($gpu.Amd) {
    $win.FindName('GpuWarnTitle').Text = 'Placa AMD: o jogo abre com o núcleo do Larp (em teste)'
    $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O VODKA só funciona em NVIDIA, então o launcher usa o Larp, que tem suporte a AMD. Os saves são os mesmos. Algumas placas AMD ainda podem ter crashes."
    $win.FindName('GpuWarnMore').Visibility = 'Collapsed'
    $win.FindName('GpuWarn').Visibility = 'Visible'
    foreach ($n in 'ModeDlss', 'PresetBox', 'OtherGenTitle', 'ModeNative') { $win.FindName($n).Visibility = 'Collapsed' }
    $ui.ModeMvfg.Visibility = 'Visible'
    if (Test-Path (Join-Path $bin 'larp-amd\xess\libxess_fg.dll')) { $ui.ModeXess.Visibility = 'Visible'; $win.FindName('MvfgBadge').Visibility = 'Collapsed'; $win.FindName('OtherGenGrid').Columns = 3 }   # ETAPA 102: XeSS FG (Intel), no nucleo AMD 4.7.3
    $win.FindName("PlayHint").Text = "Escolha como jogar e clique em JOGAR. O F10 dentro do jogo ajusta o resto na hora."
}
if ($gpuUnsupported) {
    $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O Gengar Peek é para NVIDIA RTX e, em teste, AMD. Em outras placas o jogo costuma fechar sozinho ao compilar os shaders, com qualquer gerador de quadros."
    $win.FindName('GpuWarn').Visibility = 'Visible'
}

function Get-Mode { if ($ui.ModeDlss.IsChecked) { 'dlss' } elseif ($ui.ModeNative.IsChecked) { 'native' } elseif ($ui.ModeFsr.IsChecked) { 'fsr' } elseif ($ui.ModeXess.IsChecked) { 'xess' } else { 'mvfg' } }
function Get-Mult { ($multButtons | Where-Object { $_.IsChecked } | Select-Object -First 1).Tag }

# v1.4: le o limite de FPS e o multiplicador e explica o FPS efetivo (base x geracao, limitado pelo Hz da tela)
function Get-FpsInfo {
    $info = @{ Base = 60; BaseLabel = 'padrão do jogo (~60 FPS)'; BaseKnown = $false; FgOn = (-not $ui.FgOff.IsChecked); Mult = 1; MultTag = ''; Hz = 0; Eff = 60 }
    try {
        if (Get-Command Read-IniValues -ErrorAction SilentlyContinue) {
            $vals = Read-IniValues $settingsIni
            $fr = [string]$vals['picture|frame_rate']
            if ($fr -match '^\d+$') { $info.Base = [int]$fr; $info.BaseLabel = "$($info.Base) FPS"; $info.BaseKnown = $true }
        }
    } catch {}
    if ($info.FgOn) {
        $tag = [string](Get-Mult)
        if ($tag -match '^(\d)x$') { $info.Mult = [int]$Matches[1]; $info.MultTag = $tag }
    }
    if ($script:displayMode -and $script:displayMode.Hz -gt 0) { $info.Hz = [int]$script:displayMode.Hz }
    $info.Eff = $info.Base * $info.Mult
    $info
}
function Add-FpsRow([string]$label, [string]$value, [string]$tone) {
    $panel = $win.FindName('FpsRows'); if (-not $panel) { return }
    $g = New-Object Windows.Controls.Grid
    $c0 = New-Object Windows.Controls.ColumnDefinition; $c0.Width = '92'
    $c1 = New-Object Windows.Controls.ColumnDefinition; $c1.Width = '*'
    $g.ColumnDefinitions.Add($c0); $g.ColumnDefinitions.Add($c1)
    $l = New-Object Windows.Controls.TextBlock -Property @{ Text = $label.ToUpperInvariant(); FontSize = 10.5; FontWeight = 'Bold'; Foreground = '#8D82A8'; VerticalAlignment = 'Center'; Margin = '0,1,0,1' }
    $v = New-Object Windows.Controls.TextBlock -Property @{ Text = $value; FontSize = 13; FontWeight = 'SemiBold'; Foreground = $(if ($tone -eq 'warn') { '#FCD34D' } elseif ($tone -eq 'ok') { '#D8B4FE' } elseif ($tone -eq 'muted') { '#B9AED6' } else { '#F2F2F5' }); TextWrapping = 'Wrap'; VerticalAlignment = 'Center'; Margin = '0,1,0,1' }
    [Windows.Controls.Grid]::SetColumn($v, 1)
    [void]$g.Children.Add($l); [void]$g.Children.Add($v)
    [void]$panel.Children.Add($g)
}
function Set-FpsTag([string]$text, [string]$color) {
    $tag = $win.FindName('FpsTag'); $t = $win.FindName('FpsTagText')
    if (-not $tag -or -not $t) { return }
    if (-not $text) { $tag.Visibility = 'Collapsed'; return }
    $t.Text = $text; $tag.Background = $color; $tag.Visibility = 'Visible'
}
function Update-FpsCard {
    if (-not (Get-Command Read-IniValues -ErrorAction SilentlyContinue)) { return }
    $panel = $win.FindName('FpsRows'); if (-not $panel) { return }
    $panel.Children.Clear()
    $i = Get-FpsInfo
    $hz = $i.Hz
    $modeName = switch (Get-Mode) { 'dlss' { 'MFG Super Motion' } 'native' { 'DLSS FG nativo' } 'fsr' { 'FSR 3 FG' } 'xess' { 'XeSS FG' } default { 'MVFG' } }
    if ($script:displayMode) { Add-FpsRow 'Sua tela' "$($script:displayMode.Key) · $hz Hz" 'ok' }
    else { Add-FpsRow 'Sua tela' 'não identificada (usando 60 Hz de referência)' 'muted'; if ($hz -le 0) { $hz = 60 } }
    Add-FpsRow 'Limite do jogo' $(if ($i.BaseKnown) { "$($i.Base) FPS" } else { 'padrão do jogo (~60 FPS)' }) $(if ($i.BaseKnown) { 'ok' } else { 'muted' })
    Add-FpsRow 'Geração' $(if ($i.FgOn) { "$($i.Mult)x · $modeName" } else { 'desligada' }) $(if ($i.FgOn) { 'ok' } else { 'muted' })
    $effTone = 'ok'; $effText = ''
    if (-not $i.FgOn) {
        $effText = "$($i.Base) FPS reais"
        if ($hz -gt 0 -and $i.Base -lt $hz) { $effTone = 'warn' }
    } elseif ($hz -gt 0 -and $i.Eff -gt $hz) {
        $effText = "$($i.Base) × $($i.Mult) = $($i.Eff) FPS → a tela mostra $hz Hz"
        $effTone = 'warn'
    } else {
        $effText = "$($i.Base) × $($i.Mult) = $($i.Eff) FPS"
    }
    Add-FpsRow 'FPS efetivo' $effText $effTone
    $hint = ''; $tagText = ''; $tagColor = '#A855F7'
    if (-not $script:displayMode) {
        $hint = 'Não consegui ler o Hz do monitor; a conta usa 60 Hz como referência.'
        $tagText = 'TELA NÃO LIDA'; $tagColor = '#6E3BC0'
    } elseif (-not $i.FgOn) {
        if ($i.Base -ge $hz - 1) { $hint = 'Geração desligada: o jogo roda no limite e a tela acompanha. A latência é a menor possível.'; $tagText = 'SEM GERAÇÃO' }
        else { $hint = "Geração desligada: o jogo fica em $($i.Base) FPS numa tela de $hz Hz. Ligue a geração para aproveitar a tela."; $tagText = 'SOBRA TELA'; $tagColor = '#6E3BC0' }
    } elseif ($i.Eff -gt $hz) {
        $hint = "$($i.Base) × $($i.Mult) = $($i.Eff) FPS, mas a tela mostra $hz Hz: $($i.Eff - $hz) FPS são descartados. Baixe o multiplicador ou o limite."
        $tagText = 'FPS DESPERDIÇADO'; $tagColor = '#F59E0B'
    } elseif ([math]::Abs($i.Eff - $hz) -le [math]::Max(3, [int]($hz * 0.03))) {
        $hint = "Aproveita a tela: $($i.Base) × $($i.Mult) = $($i.Eff) FPS, praticamente os $hz Hz do monitor."
        $tagText = 'APROVEITA A TELA'
    } else {
        $gap = $hz - $i.Eff
        $hint = "Sobra tela: $($i.Base) × $($i.Mult) = $($i.Eff) FPS numa tela de $hz Hz (faltam $gap). Suba o multiplicador ou o limite."
        $tagText = 'SOBRA TELA'; $tagColor = '#6E3BC0'
    }
    $win.FindName('FpsHint').Text = $hint
    Set-FpsTag $tagText $tagColor
}
# v1.4: melhor combinacao de limite x multiplicador que nao passa do Hz da tela (menos quadros gerados = imagem mais limpa)
function Get-FpsPlan([int]$hz) {
    if ($hz -le 0) { $hz = 60 }
    $bases = @(20, 30, 40, 60)
    $mults = @(2, 3, 4, 5, 6)
    $mode = Get-Mode
    if ($mode -in 'fsr', 'xess') { $mults = @(2) }
    elseif ($mode -eq 'native' -and -not $gpu.Rtx50) { $mults = @(2) }
    elseif ($mode -eq 'native' -and $gpu.Rtx50 -and $gpu.Driver -gt 0 -and $gpu.Driver -lt 59597) { $mults = @(2, 3, 4) }
    $best = $null
    foreach ($b in $bases) {
        if ($b -le $hz -and (-not $best -or $b -gt $best.Product -or ($b -eq $best.Product -and $best.Mult -gt 1))) { $best = @{ Base = $b; Mult = 1; Product = $b } }
        foreach ($m in $mults) {
            $p = $b * $m
            if ($p -gt $hz) { continue }
            if (-not $best -or $p -gt $best.Product -or ($p -eq $best.Product -and ($m -lt $best.Mult -or ($m -eq $best.Mult -and $b -gt $best.Base)))) {
                $best = @{ Base = $b; Mult = $m; Product = $p }
            }
        }
    }
    if (-not $best) { $best = @{ Base = 20; Mult = 1; Product = 20 } }
    $best
}
$win.FindName('BtnFpsAuto').Add_Click({
    $hz = if ($script:displayMode -and $script:displayMode.Hz -gt 0) { [int]$script:displayMode.Hz } else { 60 }
    $plan = Get-FpsPlan $hz
    try {
        if ($plan.Mult -le 1) { $ui.FgOff.IsChecked = $true }
        else {
            $ui.FgOn.IsChecked = $true
            $mb = $multButtons | Where-Object { $_.Tag -eq "$($plan.Mult)x" } | Select-Object -First 1
            if ($mb) { $mb.IsChecked = $true }
        }
        Set-IniValue $settingsIni 'frame_rate' ([string]$plan.Base) ' = '
        Update-Ui
        Update-FpsCard
        if ($win.FindName('NavGraphics').IsChecked) { Update-GraphicsPage }
        $ui.Status.Text = "Ajustado para a sua tela: limite $($plan.Base) FPS × $($plan.Mult)x = $($plan.Product) FPS (tela de $hz Hz)."
    } catch { $ui.Status.Text = "Não deu para ajustar o FPS: $($_.Exception.Message)" }
})

function Update-Ui {
    $mode = Get-Mode
    $ui.PresetBox.IsEnabled = ($mode -eq 'dlss')
    $ui.PresetBox.Opacity = if ($mode -eq 'dlss') { 1 } else { 0.4 }
    foreach ($b in $multButtons) {
        $only2x = ($mode -in 'fsr', 'xess') -or ($mode -eq 'native' -and -not $gpu.Rtx50)
        if ($gpu.Amd) { $win.FindName('Mult4Badge').Visibility = $(if ($only2x) { 'Collapsed' } else { 'Visible' }) }   # ETAPA 103: no XeSS e no FSR so existe 2x
        $b.IsEnabled = (-not $only2x -or $b.Tag -eq '2x')
        if ($only2x -and $b.Tag -eq '2x') { $b.IsChecked = $true }
        # 5x e 6x: MFG Super Motion, MVFG na AMD e, desde a ETAPA 89, o DLSS FG nativo da RTX 50
        if ($mode -ne 'dlss' -and -not ($gpu.Rtx50 -and $mode -eq 'native') -and -not ($gpu.Amd -and $mode -eq 'mvfg') -and ($b.Tag -eq '5x' -or $b.Tag -eq '6x')) {
            $b.IsEnabled = $false
            if ($b.IsChecked) { ($multButtons | Where-Object { $_.Tag -eq $(if ($only2x) { '2x' } else { '4x' }) }).IsChecked = $true }
        }
    }
    # ETAPA 104: desligada, o gerador e o multiplicador ficam guardados, so apagados
    $fgOn = -not $ui.FgOff.IsChecked
    $ui.GenBox.IsEnabled = $fgOn; $ui.MultPanel.IsEnabled = $fgOn
    if (-not $fgOn) { $ui.MultHint.Text = 'Geração de quadros desligada: só os quadros reais do jogo, com a menor latência.'; Update-FpsCard; return }
    $ui.MultHint.Text = switch ($mode) {
        'fsr'  { 'O FSR gera só 1 quadro a cada quadro do jogo: fica em 2x.' }
        'xess' { 'O XeSS fica em 2x nas placas AMD: é o limite da própria Intel. Para 3x a 6x, use o MVFG.' }
        'native' { if ($gpu.Rtx50 -and $gpu.Driver -gt 0 -and $gpu.Driver -lt 59597) { "5x e 6x precisam do driver NVIDIA 595.97 ou mais novo. O seu é o $([int][math]::Floor($gpu.Driver / 100)).$('{0:00}' -f ($gpu.Driver % 100)): o jogo fica em até 4x." } elseif ($gpu.Rtx50) { 'RTX 50: de 2x a 6x. Quanto menos, mais limpa a imagem gerada e menor a latência.' } else { 'RTX 40: o DLSS FG nativo gera 1 quadro por quadro (2x).' } }
        'dlss' { 'Até 6x no MFG Super Motion. Quanto menos, mais limpa a imagem gerada e menor a latência.' }
        default { 'Até 6x no MVFG. Quanto menos, mais limpa a imagem gerada e menor a latência.' }
    }
    Update-FpsCard
}

# estado inicial
# ETAPA 89: na serie 50 o padrao e o nativo. Quem ja tinha escolhido antes passa uma vez; depois vale a escolha da pessoa.
if ($gpu.Rtx50 -and -not $state.rtx50_native) { $state.mode = 'native'; $state.rtx50_native = $true }
# ETAPA 91: nas GTX, o FSR; tambem passa uma vez so
if ($gpu.Gtx -and -not $state.gtx_fsr) { $state.mode = 'fsr'; $state.gtx_fsr = $true }
switch ($state.mode) { 'mvfg' { $ui.ModeDlss.IsChecked = $true } 'fsr' { $ui.ModeFsr.IsChecked = $true } 'native' { $ui.ModeNative.IsChecked = $true } default { $ui.ModeDlss.IsChecked = $true } }
if (-not $ui.ModeNative.IsEnabled -and $ui.ModeNative.IsChecked) { $ui.ModeDlss.IsChecked = $true }
if (-not $ui.ModeDlss.IsEnabled -and $ui.ModeDlss.IsChecked) { if ($gpu.Amd) { if ($state.mode -ne 'mvfg' -and $ui.ModeXess.Visibility -eq 'Visible') { $ui.ModeXess.IsChecked = $true } else { $ui.ModeMvfg.IsChecked = $true } } else { $ui.ModeFsr.IsChecked = $true } }
if ($state.mode -eq 'xess' -and $ui.ModeXess.Visibility -eq 'Visible') { $ui.ModeXess.IsChecked = $true }
if ($state.preset -eq 'A') { $ui.PresetA.IsChecked = $true } else { $ui.PresetC.IsChecked = $true }
if ($state.console -eq 'X') { $ui.ConX.IsChecked = $true } else { $ui.ConS.IsChecked = $true }
($multButtons | Where-Object { $_.Tag -eq $state.mult } | Select-Object -First 1 | ForEach-Object { $_.IsChecked = $true })
if (-not (Get-Mult)) { $multButtons[2].IsChecked = $true }   # 4x, o recomendado
foreach ($r in @($ui.ModeDlss, $ui.ModeNative, $ui.ModeMvfg, $ui.ModeXess, $ui.ModeFsr, $ui.FgOn, $ui.FgOff)) { $r.Add_Checked({ Update-Ui }) }
foreach ($b in $multButtons) { $b.Add_Checked({ Update-FpsCard }) }
if ($state.fg -eq 'off') { $ui.FgOff.IsChecked = $true }   # ETAPA 104
Update-Ui
Write-Timing 'ui'
Show-GameDir
if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'fixes') { $win.FindName('NavFixes').IsChecked = $true }   # so para conferir o visual
if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'about') { $win.FindName('NavAbout').IsChecked = $true }   # so para conferir o visual
if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'guidefim') { $win.FindName('NavGuide').IsChecked = $true; $win.FindName('PageGuide').ScrollToEnd() }   # so para conferir o visual
# >>> SO-NO-ZIP
if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'pix') { $win.FindName('NavSupport').IsChecked = $true }   # so para conferir o visual
# <<< SO-NO-ZIP
if ($env:STIVENLARP_LAUNCHER_FORCE_WELCOME) { $ui.Welcome.Visibility = 'Visible' }   # so para conferir o visual

# ETAPA 66: orientacao do arquivo de paginacao. A janela so aparece na primeira vez; depois fica na aba Orientacoes.
# v1.4: uma consulta so ao Windows serve para o aviso da aba Orientacoes e para a verificacao do PC
$script:pagefileDrives = $null
function Get-PagefileDrives {
    if ($null -ne $script:pagefileDrives) { return $script:pagefileDrives }
    try {
        $script:pagefileDrives = @(Get-CimInstance Win32_PageFileUsage -ErrorAction Stop | ForEach-Object { $_.Name.Substring(0, 2).ToUpper() } | Sort-Object -Unique)
        return $script:pagefileDrives
    } catch { return $null }
}
function Get-PagefileText {
    $use = Get-PagefileDrives
    if ($null -eq $use) { return '' }
    if ($use.Count -eq 0) { return 'No seu PC: o arquivo de paginação está desligado. Ligue no C: seguindo os passos abaixo.' }
    $drv = $use -join ', '
    if ($use.Count -eq 1 -and $use[0] -eq 'C:') { return 'No seu PC: o arquivo de paginação já está só no C:. Tudo certo.' }
    if ($use -contains 'C:') { return "No seu PC: o arquivo de paginação está em $drv. O ideal é deixar só no C:." }
    return "No seu PC: o arquivo de paginação está em $drv, fora do C:. Recomendado trocar seguindo os passos abaixo."
}
$guide = $win.FindName('Guide')
if (-not $state.guide_seen) { $guide.Visibility = 'Visible' }
if ($env:STIVENLARP_LAUNCHER_SNAPSHOT) { $guide.Visibility = $(if ($env:STIVENLARP_LAUNCHER_FORCE_GUIDE) { 'Visible' } else { 'Collapsed' }) }   # so para conferir o visual
$hideGuide = {
    $guide.Visibility = 'Collapsed'
    if (-not $state.guide_seen) { $state.guide_seen = $true; try { $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8 } catch {} }
}
$win.FindName('BtnGuideOk').Add_Click({ & $hideGuide })
$win.FindName('BtnGuideAll').Add_Click({ & $hideGuide; $win.FindName('NavGuide').IsChecked = $true })

if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'guide') { $win.FindName('NavGuide').IsChecked = $true }   # so para conferir o visual

function Set-IniValue([string]$path, [string]$key, [string]$value, [string]$sep) {
    $text = [IO.File]::ReadAllText($path)
    $pattern = '(?m)^' + [regex]::Escape($key) + '\s*=[^\r\n]*'
    if (-not [regex]::IsMatch($text, $pattern)) { throw "$key não encontrado em $path" }
    $text = [regex]::Replace($text, $pattern, "$key$sep$value")
    [IO.File]::WriteAllText($path, $text)
    try { $script:iniCache.Remove($path) } catch {}
}

function Test-GameOpen { [bool](Get-Process vodka, vodka-gtx16, larp -ErrorAction SilentlyContinue) }

# --- ETAPA 44: pagina Graficos Avancados ---
# bin\graficos-avancados.txt: secao|chave|nome|valor1;valor2;...|descricao (tirado do codigo do VODKA).
# Grava no data\7952987A\settings.ini a chave da secao certa; a que nao existir e acrescentada no fim da secao.
$graphicsFile = Join-Path $bin 'graficos-avancados.txt'
$valueNames = @{ 'default' = 'padrão do jogo'; 'off' = 'desligado'; 'on' = 'ligado'; 'native' = 'nativo'; 'quality' = 'qualidade'
    'balanced' = 'equilibrado'; 'performance' = 'desempenho'; 'ultra performance' = 'ultra desempenho'; 'ultra quality' = 'ultra qualidade'
    'low' = 'baixo'; 'medium' = 'médio'; 'high' = 'alto'; 'ultra' = 'ultra'; 'full' = 'completo'; 'borderless' = 'sem bordas'
    'windowed' = 'janela'; '1 level down' = '1 nível abaixo'; '2 levels down' = '2 níveis abaixo'; 'dlss' = 'DLSS'; 'fsr' = 'FSR'
    'xess' = 'XeSS'; 'rcas' = 'RCAS'; 'cas' = 'CAS'; 'boost' = 'boost' }
# ETAPA 80: opcoes que so o VODKA tem (nao aparecem com placa AMD, que usa o Larp)
$vodkaOnly = 'aim_vignette', 'crowd_density', 'display_mode', 'draw_scale', 'ray_reconstruction', 'traffic_density', 'upscaler_sharpener'
function Get-ValueName([string]$v) { if ($valueNames.ContainsKey($v)) { $valueNames[$v] } else { $v } }

# v1.4: leitura do INI com cache (o mesmo arquivo so e lido de novo se mudar no disco)
$script:iniCache = @{}
$script:iniReads = 0
$script:iniHits = 0
function Read-IniValues([string]$path) {
    $fi = Get-Item -LiteralPath $path -ErrorAction SilentlyContinue
    if (-not $fi) { return @{} }
    $stamp = "$($fi.LastWriteTimeUtc.Ticks)|$($fi.Length)"
    $cached = $script:iniCache[$path]
    if ($cached -and $cached.Stamp -eq $stamp) { $script:iniHits++; return $cached.Values }
    $script:iniReads++
    $out = @{}; $sec = ''
    foreach ($line in [IO.File]::ReadAllLines($path)) {
        if ($line -match '^\s*\[([^\]]+)\]') { $sec = $Matches[1].Trim(); continue }
        if ($line -match '^\s*([A-Za-z0-9_]+)\s*=\s*(.*?)\s*$') { $out["$sec|$($Matches[1])"] = $Matches[2] }
    }
    $script:iniCache[$path] = @{ Stamp = $stamp; Values = $out }
    $out
}

function Set-IniKey([string]$path, [string]$section, [string]$key, [string]$value) {
    $lines = New-Object System.Collections.Generic.List[string]
    if (Test-Path $path) { [IO.File]::ReadAllLines($path) | ForEach-Object { $lines.Add($_) } }
    $sec = ''; $secEnd = -1; $found = $false
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^\s*\[([^\]]+)\]') { $sec = $Matches[1].Trim(); if ($sec -eq $section) { $secEnd = $i }; continue }
        if ($sec -eq $section) {
            if ($lines[$i] -match ('^\s*' + [regex]::Escape($key) + '\s*=')) { $lines[$i] = "$key = $value"; $found = $true; break }
            if ($lines[$i].Trim()) { $secEnd = $i }
        }
    }
    if (-not $found) {
        if ($secEnd -lt 0) { $lines.Add(''); $lines.Add("[$section]"); $lines.Add(''); $lines.Add("$key = $value") }
        else { $lines.Insert($secEnd + 1, ''); $lines.Insert($secEnd + 2, "$key = $value") }
    }
    [IO.File]::WriteAllText($path, (($lines -join "`r`n") + "`r`n"))
    try { $script:iniCache.Remove($path) } catch {}
}

# ETAPA 45: cada opcao numa categoria (a ordem da lista e a ordem na tela)
$graphicsCategories = @(
    @('video',  'VÍDEO E TELA',              'Resolução, janela, HDR e limite de FPS.', 'Vídeo e tela'),
    @('upscale','UPSCALE E NITIDEZ',         'DLSS/FSR, modo do upscaler, nitidez e anti-aliasing.', 'Upscale e nitidez'),
    @('perf',   'DESEMPENHO E LATÊNCIA',     'Reflex, memória de vídeo, distância de desenho e densidade.', 'Desempenho e latência'),
    @('camera', 'CÂMERA E EFEITOS DE TELA',  'Primeira pessoa, desfoques, vinhetas e lens flare.', 'Câmera e efeitos'),
    @('light',  'ILUMINAÇÃO',                'Iluminação global, volumétricos e oclusão.', 'Iluminação'),
    @('shadow', 'SOMBRAS',                   'Sombras do sol, das luzes e da vegetação.', 'Sombras'),
    @('rt',     'RAY TRACING',               'Sombras com ray tracing e a estrutura RT.', 'Ray tracing'),
    @('texture','TEXTURAS',                  'Qualidade e distância das texturas.', 'Texturas'),
    @('detail', 'DETALHES E DISTÂNCIA',      'Objetos, vegetação, veículos e superfícies.', 'Detalhes e distância'),
    @('water',  'REFLEXOS E ÁGUA',           'Espelhos, reflexos e a água.', 'Reflexos e água'),
    @('people', 'PERSONAGENS E PARTÍCULAS',  'Pelo, cabelo e partículas.', 'Personagens e partículas'),
    @('other',  'OUTROS',                    '', 'Outros')
)
function Get-GraphicsCategory([string]$k) {
    switch -regex ($k) {
        '^(resolution|display_mode|hdr|frame_rate|sync_interval|desired_fps|gamma)$' { return 'video' }
        '^(upscaler.*|ray_reconstruction|scaling_mode|taa|sharpen_intensity|manual_mip_bias|map_msaa)$' { return 'upscale' }
        '^(reflex|texture_detail|draw_scale|crowd_density|traffic_density|async_compute_enabled|transfer_queues_enabled|vrs_enabled|graphics_quality_preset)$' { return 'perf' }
        '^(first_person|depth_of_field|vignette|aim_vignette|dark_edges|heat_haze|motion_blur.*|lens_flares.*)$' { return 'camera' }
        '^(rt_.*|bvh_quality)$' { return 'rt' }
        'shadow' { return 'shadow' }
        '^(global_illumination_quality|lighting_quality|volumetrics.*|subsurface_scatter_quality|alpha_transmission|timecycle_quality|ssro_sample_count)$' { return 'light' }
        '^(water_.*|mirror_quality|reflection_quality)$' { return 'water' }
        '^(texture_.*|tex_lod_.*|decoration_resolution_shift|max_tex_upgrades_per_frame|.*_max_texture_quality)$' { return 'texture' }
        '^(particle_quality|fur_display_quality|hair_.*)$' { return 'people' }
        '^(lod_scale|grass_lod|small_cull_threshold|tessellation|tree_.*|imposter_quality|vehicle_.*|pom_quality|decal_quality|deepsurface_quality|damage_models_enabled)$' { return 'detail' }
        default { return 'other' }
    }
}

$script:graphicsBuilt = $false
$script:graphicsTab = 'video'
$script:graphicsQuery = ''
# v1.2 (do display.ps1 do larp-more-better): modo real da tela (resolucao e Hz) para marcar a resolucao nativa
function Get-DisplayMode {
    try {
        if (-not ('GengarDisplay' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class GengarDisplay {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    struct DEVMODE {
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;
        public short dmSpecVersion, dmDriverVersion, dmSize, dmDriverExtra;
        public int dmFields;
        public int dmPositionX, dmPositionY, dmDisplayOrientation, dmDisplayFixedOutput;
        public short dmColor, dmDuplex, dmYResolution, dmTTOption, dmCollate;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;
        public short dmLogPixels;
        public int dmBitsPerPel, dmPelsWidth, dmPelsHeight, dmDisplayFlags, dmDisplayFrequency;
        public int dmICMMethod, dmICMIntent, dmMediaType, dmDitherType, dmReserved1, dmReserved2, dmPanningWidth, dmPanningHeight;
    }
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern bool EnumDisplaySettingsW(string device, int mode, ref DEVMODE dm);
    public static int[] Get() {
        var dm = new DEVMODE();
        dm.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE));
        if (!EnumDisplaySettingsW(null, -1, ref dm)) return null;
        return new int[] { dm.dmPelsWidth, dm.dmPelsHeight, dm.dmDisplayFrequency };
    }
}
'@
        }
        $m = [GengarDisplay]::Get()
        if ($m -and $m[0] -gt 0) { return @{ Width = [int]$m[0]; Height = [int]$m[1]; Hz = [int]$m[2]; Key = "$($m[0])x$($m[1])" } }
    } catch {}
    return $null
}
# v1.4: a tela e lida depois da primeira pintura (nao atrasa mais a abertura da janela)
$script:displayMode = $null
function Update-DisplayMode {
    $script:displayMode = Get-DisplayMode
    if ($env:STIVENLARP_LAUNCHER_SNAPSHOT -and $env:STIVENLARP_LAUNCHER_FAKE_SCREEN) {   # so para conferir o visual
        $p = $env:STIVENLARP_LAUNCHER_FAKE_SCREEN -split 'x'
        if ($p.Count -ge 2) { $script:displayMode = @{ Width = [int]$p[0]; Height = [int]$p[1]; Hz = $(if ($p.Count -ge 3) { [int]$p[2] } else { 60 }); Key = "$($p[0])x$($p[1])" } }
    }
}
# v1.2: busca sem diferenciar maiusculas nem acentos ("resolucao" acha "Resolução")
function ConvertTo-SearchText([string]$s) {
    if (-not $s) { return '' }
    $d = $s.Normalize([Text.NormalizationForm]::FormD)
    $sb = New-Object Text.StringBuilder
    foreach ($ch in $d.ToCharArray()) {
        if ([Globalization.CharUnicodeInfo]::GetUnicodeCategory($ch) -ne [Globalization.UnicodeCategory]::NonSpacingMark) { [void]$sb.Append($ch) }
    }
    $sb.ToString().ToLowerInvariant()
}
$script:graphicsSearchTimer = New-Object Windows.Threading.DispatcherTimer
$script:graphicsSearchTimer.Interval = [TimeSpan]::FromMilliseconds(130)
$script:graphicsSearchTimer.Add_Tick({
    $script:graphicsSearchTimer.Stop()
    if ($win.FindName('NavGraphics').IsChecked) { Update-GraphicsPage }
})
$win.FindName('GraphicsSearch').Add_TextChanged({
    $script:graphicsQuery = $this.Text
    $win.FindName('GraphicsSearchHint').Visibility = $(if ($this.Text) { 'Collapsed' } else { 'Visible' })
    $win.FindName('BtnGraphicsSearchClear').Visibility = $(if ($this.Text) { 'Visible' } else { 'Collapsed' })
    $script:graphicsSearchTimer.Stop(); $script:graphicsSearchTimer.Start()
})
$win.FindName('BtnGraphicsSearchClear').Add_Click({
    $win.FindName('GraphicsSearch').Text = ''
    $win.FindName('GraphicsSearch').Focus()
})
# atalhos: Ctrl+F abre a busca (de qualquer aba); Esc limpa a busca
$win.Add_PreviewKeyDown({
    param($s, $e)
    if ($e.Key -eq [Windows.Input.Key]::F -and ([Windows.Input.Keyboard]::Modifiers -band [Windows.Input.ModifierKeys]::Control)) {
        if (-not $win.FindName('NavGraphics').IsChecked) { $win.FindName('NavGraphics').IsChecked = $true }
        $win.FindName('GraphicsSearch').Focus(); $win.FindName('GraphicsSearch').SelectAll()
        $e.Handled = $true
    } elseif ($e.Key -eq [Windows.Input.Key]::Escape -and $win.FindName('GraphicsSearch').IsKeyboardFocusWithin -and $win.FindName('GraphicsSearch').Text) {
        $win.FindName('GraphicsSearch').Text = ''
        $e.Handled = $true
    }
})
# v1.4: as opcoes do graficos-avancados.txt sao lidas e classificadas uma vez (a busca so filtra a lista pronta)
$script:graphicsRows = $null
$script:graphicsRowBuilds = 0
function Get-GraphicsRows {
    if ($null -ne $script:graphicsRows) { return $script:graphicsRows }
    $script:graphicsRowBuilds++
    $rows = New-Object System.Collections.Generic.List[object]
    if (Test-Path $graphicsFile) {
        foreach ($line in [IO.File]::ReadAllLines($graphicsFile, [Text.Encoding]::UTF8)) {
            $f = $line -split '\|', 5; if ($f.Count -lt 5) { continue }
            $catId = Get-GraphicsCategory $f[1]
            $rowCat = $graphicsCategories | Where-Object { $_[0] -eq $catId } | Select-Object -First 1
            $rows.Add([pscustomobject]@{ Sec = $f[0]; Key = $f[1]; Label = $f[2]; Choices = $f[3]; About = $f[4]; CatId = $catId; CatName = $(if ($rowCat) { $rowCat[3] } else { '' }) })
        }
    }
    $script:graphicsRows = $rows
    $rows
}
function Update-GraphicsPage {
    # ETAPA 46: abas horizontais por categoria; a lista mostra so a aba escolhida
    # v1.2: com texto na busca, mostra de todas as categorias as opcoes que combinam (nome, chave, descricao ou valor)
    $tabs = $win.FindName('GraphicsTabs')
    if (-not $script:graphicsBuilt) {
        $tabs.Children.Clear()
        foreach ($cat in $graphicsCategories) {
            if ($cat[0] -eq 'other') { continue }
            $rb = New-Object Windows.Controls.RadioButton -Property @{ GroupName = 'gtab'; Style = $win.FindResource('Pill'); Tag = $cat[0]; Margin = '0,0,8,8' }
            $rb.Content = New-Object Windows.Controls.TextBlock -Property @{ Text = $cat[3]; FontWeight = 'SemiBold'; FontSize = 13 }
            if ($cat[0] -eq $script:graphicsTab) { $rb.IsChecked = $true }
            $rb.Add_Checked({ param($s, $e) $script:graphicsTab = $s.Tag; Update-GraphicsPage })
            $tabs.Children.Add($rb) | Out-Null
        }
        $script:graphicsBuilt = $true
    }
    $q = $script:graphicsQuery.Trim()
    $searching = [bool]$q
    $nq = ConvertTo-SearchText $q
    $tabs.Visibility = $(if ($searching) { 'Collapsed' } else { 'Visible' })
    $win.FindName('GraphicsTabsBox').Visibility = $(if ($searching) { 'Collapsed' } else { 'Visible' })
    $list = $win.FindName('GraphicsList'); $list.Children.Clear()
    $win.FindName('GraphicsScroll').ScrollToTop()
    if (-not (Test-Path $graphicsFile)) { $list.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = 'Falta o bin\graficos-avancados.txt.'; Foreground = '#FF6B6B' })) | Out-Null; return }
    $values = Read-IniValues $settingsIni
    $rows = Get-GraphicsRows
    $cat = $graphicsCategories | Where-Object { $_[0] -eq $script:graphicsTab } | Select-Object -First 1
    if (-not $searching -and $cat -and $cat[2]) {
        $catDesc = $cat[2]
        if ($script:graphicsTab -eq 'video' -and $script:displayMode) { $catDesc = "$catDesc  Sua tela agora: $($script:displayMode.Key) · $($script:displayMode.Hz) Hz." }
        $list.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $catDesc; FontSize = 12; Foreground = '#8D82A8'; Margin = '2,0,0,10'; TextWrapping = 'Wrap' })) | Out-Null
    }
    $shown = 0
    foreach ($row in $rows) {
        $catId = $row.CatId
        if (-not $searching -and $catId -ne $script:graphicsTab) { continue }
        $sec = $row.Sec; $key = $row.Key; $label = $row.Label; $choiceText = $row.Choices; $about = $row.About
        if ($gpu.Amd -and $key -in $vodkaOnly) { continue }
        $opts = @('default') + @($choiceText -split ';' | Where-Object { $_ })
        $cur = $values["$sec|$key"]; if (-not $cur) { $cur = 'default' }
        if ($opts -notcontains $cur) { $opts += $cur }
        $rowCatName = $row.CatName
        if ($searching) {
            $hay = ConvertTo-SearchText "$label $key $about $($choiceText -replace ';', ' ') $(Get-ValueName $cur) $rowCatName"
            if ($hay.IndexOf($nq, [StringComparison]::Ordinal) -lt 0) { continue }
        }
        $shown++

        $card = New-Object Windows.Controls.Border -Property @{ Background = '#141020'; BorderBrush = '#2E2342'; BorderThickness = 1; CornerRadius = 8; Padding = '14,10'; Margin = '0,0,0,6' }
        $g = New-Object Windows.Controls.Grid
        $c0 = New-Object Windows.Controls.ColumnDefinition; $c0.Width = '*'
        $c1 = New-Object Windows.Controls.ColumnDefinition; $c1.Width = 'Auto'
        $g.ColumnDefinitions.Add($c0); $g.ColumnDefinitions.Add($c1)
        $txt = New-Object Windows.Controls.StackPanel -Property @{ Margin = '0,0,14,0' }
        $nameRow = New-Object Windows.Controls.WrapPanel
        $nameRow.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $label; FontSize = 14; FontWeight = 'SemiBold'; Foreground = '#F2F2F5'; Margin = '0,0,8,0' })) | Out-Null
        if ($sec -eq 'untested') {
            $tag = New-Object Windows.Controls.Border -Property @{ BorderBrush = '#6E3BC0'; BorderThickness = 1; CornerRadius = 4; Padding = '5,0'; VerticalAlignment = 'Center'; ToolTip = 'O jogo lê esta opção, mas o efeito dela neste port não foi confirmado.' }
            $tag.Child = New-Object Windows.Controls.TextBlock -Property @{ Text = 'NÃO TESTADO'; FontSize = 9.5; FontWeight = 'Bold'; Foreground = '#B9AED6' }
            $nameRow.Children.Add($tag) | Out-Null
        }
        if ($searching -and $rowCatName) {
            $ctag = New-Object Windows.Controls.Border -Property @{ BorderBrush = '#2E2342'; BorderThickness = 1; CornerRadius = 4; Padding = '5,0'; VerticalAlignment = 'Center'; Margin = '6,0,0,0' }
            $ctag.Child = New-Object Windows.Controls.TextBlock -Property @{ Text = $rowCatName.ToUpperInvariant(); FontSize = 9; FontWeight = 'Bold'; Foreground = '#8D82A8' }
            $nameRow.Children.Add($ctag) | Out-Null
        }
        $txt.Children.Add($nameRow) | Out-Null
        $txt.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $about; FontSize = 12; Foreground = '#B9AED6'; TextWrapping = 'Wrap'; Margin = '0,2,0,0' })) | Out-Null
        $g.Children.Add($txt) | Out-Null

        if ($key -eq 'resolution') {
            # ETAPA 100: todas as resolucoes a vista, cada uma num botao
            $sizes = New-Object Windows.Controls.WrapPanel -Property @{ Margin = '0,10,0,0' }
            $info = @{ Sec = $sec; Key = $key; Label = $label }
            foreach ($o in $opts) {
                $name = $sizeNames[$o]; if (-not $name) { $name = $o }
                $isNative = $script:displayMode -and ($o -eq $script:displayMode.Key)
                $sub = $(if ($o -eq 'default') { 'do jogo' } elseif ($isNative) { "SUA TELA · $($script:displayMode.Hz) Hz" } elseif ($name -eq $o) { 'personalizada' } else { $o })
                $rb = New-Object Windows.Controls.RadioButton -Property @{ GroupName = 'gres'; Style = $win.FindResource('Pill'); Tag = @($info, $o); Margin = '0,0,8,0'; MinWidth = 96 }
                $sp = New-Object Windows.Controls.StackPanel
                $sp.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $name; FontWeight = 'SemiBold'; FontSize = 13; HorizontalAlignment = 'Center' })) | Out-Null
                $sp.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $sub; FontSize = 11; Foreground = $(if ($isNative) { '#D8B4FE' } else { '#B9AED6' }); FontWeight = $(if ($isNative) { 'SemiBold' } else { 'Normal' }); HorizontalAlignment = 'Center' })) | Out-Null
                $rb.Content = $sp
                if ($o -eq $cur) { $rb.IsChecked = $true }
                $rb.Add_Checked({ param($s, $e) Set-GraphicsResolution $s.Tag[0] $s.Tag[1] })
                $sizes.Children.Add($rb) | Out-Null
            }
            $txt.Children.Add($sizes) | Out-Null
            $txt.Margin = '0'
            $card.Child = $g
            $list.Children.Add($card) | Out-Null
            continue
        }
        $pick = New-Object Windows.Controls.StackPanel -Property @{ Orientation = 'Horizontal'; VerticalAlignment = 'Center' }
        [Windows.Controls.Grid]::SetColumn($pick, 1)
        $prev = New-Object Windows.Controls.Button -Property @{ Content = '‹'; Width = 34; FontSize = 16; Style = $win.FindResource('Btn'); Padding = '0' }
        $val = New-Object Windows.Controls.TextBlock -Property @{ Width = 150; TextAlignment = 'Center'; VerticalAlignment = 'Center'; FontSize = 13; FontWeight = 'SemiBold' }
        $next = New-Object Windows.Controls.Button -Property @{ Content = '›'; Width = 34; FontSize = 16; Style = $win.FindResource('Btn'); Padding = '0' }
        $info = @{ Sec = $sec; Key = $key; Label = $label; Opts = $opts; Index = [array]::IndexOf($opts, $cur); Val = $val }
        $val.Text = Get-ValueName $cur
        $val.Foreground = $(if ($cur -eq 'default') { '#B9AED6' } else { '#D8B4FE' })
        $prev.Tag = @($info, -1); $next.Tag = @($info, 1)
        foreach ($b in $prev, $next) { $b.Add_Click({ param($s, $e) Step-GraphicsValue $s.Tag[0] $s.Tag[1] }) }
        $pick.Children.Add($prev) | Out-Null; $pick.Children.Add($val) | Out-Null; $pick.Children.Add($next) | Out-Null
        $g.Children.Add($pick) | Out-Null
        $card.Child = $g
        $list.Children.Add($card) | Out-Null
    }
    if ($searching) {
        if ($shown -eq 0) {
            $list.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = "Nenhuma opção gráfica combina com `"$q`". Tente outro termo (ex.: dlss, sombra, resolução, ray tracing)."; Foreground = '#B9AED6'; FontSize = 13; TextWrapping = 'Wrap'; Margin = '2,8,0,0' })) | Out-Null
        } else {
            $list.Children.Insert(0, (New-Object Windows.Controls.TextBlock -Property @{ Text = "$shown opção(ões) para `"$q`" em todas as categorias:"; FontSize = 12.5; Foreground = '#D8B4FE'; Margin = '2,0,0,8' }))
        }
    }
}

# ETAPA 100
$sizeNames = @{ 'default' = 'Padrão'; '1280x720' = '720p'; '1664x936' = '936p'; '1920x1080' = '1080p'; '2560x1440' = '2K'; '3840x2160' = '4K' }
function Set-GraphicsResolution($info, [string]$v) {
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de mudar a resolução aqui (ou use o F10 dentro do jogo).'; Update-GraphicsPage; return }
    try {
        Set-IniKey $settingsIni $info.Sec $info.Key $v
        $ui.Status.Text = "Salvo: $($info.Label) = $(if ($v -eq 'default') { 'padrão do jogo' } else { $v })"
    } catch { $ui.Status.Text = "Não deu para salvar: $($_.Exception.Message)" }
}

function Step-GraphicsValue($info, [int]$dir) {
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de mudar os gráficos aqui (ou use o F10 dentro do jogo).'; return }
    $n = $info.Opts.Count
    $info.Index = ($info.Index + $dir + $n) % $n
    $v = $info.Opts[$info.Index]
    try {
        Set-IniKey $settingsIni $info.Sec $info.Key $v
        $info.Val.Text = Get-ValueName $v
        $info.Val.Foreground = $(if ($v -eq 'default') { '#B9AED6' } else { '#D8B4FE' })
        Update-FpsCard
        $ui.Status.Text = "Salvo: $($info.Label) = $(Get-ValueName $v)"
    } catch { $ui.Status.Text = "Não deu para salvar: $($_.Exception.Message)" }
}

function Get-HagsState {
    # ETAPA 32: pergunta ao driver (D3DKMT, WDDM 2.7) se o Agendamento de GPU esta ligado de verdade.
    # So o registro (HwSchMode) dava falso "desligado" quando o valor nao existe (ligado por padrao no Windows 11).
    # 'on' | 'off' | 'reboot' (ligado nas configuracoes, falta reiniciar) | 'unknown'
    $reg = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' -Name HwSchMode -ErrorAction SilentlyContinue).HwSchMode
    $live = $null
    try {
        if (-not ('StivenHags' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class StivenHags {
    [StructLayout(LayoutKind.Sequential)] struct ADAPTERINFO { public uint hAdapter; public uint LuidLow; public int LuidHigh; public uint NumOfSources; public int Precise; }
    [StructLayout(LayoutKind.Sequential)] struct ENUM2 { public uint NumAdapters; public IntPtr pAdapters; }
    [StructLayout(LayoutKind.Sequential)] struct QUERY { public uint hAdapter; public int Type; public IntPtr pData; public uint Size; }
    [StructLayout(LayoutKind.Sequential)] struct CLOSE { public uint hAdapter; }
    [DllImport("gdi32.dll")] static extern int D3DKMTEnumAdapters2(ref ENUM2 e);
    [DllImport("gdi32.dll")] static extern int D3DKMTQueryAdapterInfo(ref QUERY q);
    [DllImport("gdi32.dll")] static extern int D3DKMTCloseAdapter(ref CLOSE c);
    // -1: nenhum adaptador respondeu; 0: suportado e desligado; 1: ligado
    public static int Query() {
        ENUM2 e = new ENUM2();
        if (D3DKMTEnumAdapters2(ref e) != 0 || e.NumAdapters == 0) return -1;
        int sz = Marshal.SizeOf(typeof(ADAPTERINFO));
        e.pAdapters = Marshal.AllocHGlobal(sz * (int)e.NumAdapters);
        int result = -1;
        try {
            if (D3DKMTEnumAdapters2(ref e) != 0) return -1;
            IntPtr caps = Marshal.AllocHGlobal(4);
            try {
                for (int i = 0; i < e.NumAdapters; i++) {
                    ADAPTERINFO a = (ADAPTERINFO)Marshal.PtrToStructure(new IntPtr(e.pAdapters.ToInt64() + i * sz), typeof(ADAPTERINFO));
                    Marshal.WriteInt32(caps, 0);
                    QUERY q = new QUERY(); q.hAdapter = a.hAdapter; q.Type = 70; q.pData = caps; q.Size = 4;   // KMTQAITYPE_WDDM_2_7_CAPS
                    if (D3DKMTQueryAdapterInfo(ref q) == 0) {
                        int v = Marshal.ReadInt32(caps);
                        if ((v & 1) != 0) { if ((v & 2) != 0) result = 1; else if (result < 0) result = 0; }   // HwSchSupported, HwSchEnabled
                    }
                    CLOSE c = new CLOSE(); c.hAdapter = a.hAdapter; D3DKMTCloseAdapter(ref c);
                }
            } finally { Marshal.FreeHGlobal(caps); }
        } finally { Marshal.FreeHGlobal(e.pAdapters); }
        return result;
    }
}
'@
        }
        $live = [StivenHags]::Query()
    } catch { $live = $null }
    if ($env:STIVENLARP_LAUNCHER_FAKE_HAGS) { return $env:STIVENLARP_LAUNCHER_FAKE_HAGS }   # so para testar os avisos
    if ($live -eq 1) { return 'on' }
    if ($live -eq 0) { if ($reg -eq 2) { return 'reboot' } else { return 'off' } }
    # o driver nao respondeu: so o registro decide, e so 1 (desligado de proposito) conta como desligado
    if ($reg -eq 2) { return 'on' }
    if ($reg -eq 1) { return 'off' }
    return 'unknown'
}

# ETAPA 112: o RivaTuner (contador de FPS do MSI Afterburner) e o MFG Super Motion juntos fecham o jogo na abertura
# (RTSSHooks64.dll, logo depois de "MFG Unlocker: DLL loaded"; visto em dois PCs).
function Test-RivaTuner {
    if ($env:STIVENLARP_LAUNCHER_FAKE_RTSS) { return $env:STIVENLARP_LAUNCHER_FAKE_RTSS -eq 'on' }   # so para testar o aviso
    return [bool](Get-Process -Name 'RTSS', 'RTSSHooksLoader', 'RTSSHooksLoader64' -ErrorAction SilentlyContinue)
}
# v1.2: verificacao do PC na pagina Jogar (como os system checks do larp-more-better)
function Add-PcRow([System.Windows.Controls.StackPanel]$panel, [bool]$ok, [string]$text) {
    $g = New-Object Windows.Controls.Grid
    $c0 = New-Object Windows.Controls.ColumnDefinition; $c0.Width = '18'
    $c1 = New-Object Windows.Controls.ColumnDefinition; $c1.Width = '*'
    $g.ColumnDefinitions.Add($c0); $g.ColumnDefinitions.Add($c1)
    $icon = New-Object Windows.Controls.TextBlock -Property @{ Text = $(if ($ok) { '✔' } else { '⚠' }); Foreground = $(if ($ok) { '#A855F7' } else { '#F59E0B' }); FontSize = 12; Margin = '0,1,0,2' }
    $t = New-Object Windows.Controls.TextBlock -Property @{ Text = $text; Foreground = $(if ($ok) { '#B9AED6' } else { '#FCD34D' }); FontSize = 12.5; TextWrapping = 'Wrap'; Margin = '0,0,0,2' }
    [Windows.Controls.Grid]::SetColumn($t, 1)
    [void]$g.Children.Add($icon); [void]$g.Children.Add($t)
    [void]$panel.Children.Add($g)
}
function Get-PagefileCheck {
    $use = Get-PagefileDrives
    if ($null -eq $use) { return $null }
    if ($use.Count -eq 0) { return @($false, 'Arquivo de paginação: desligado — o recomendado é deixar no C:.') }
    if ($use.Count -eq 1 -and $use[0] -eq 'C:') { return @($true, 'Arquivo de paginação: só no C: (recomendado).') }
    if ($use -contains 'C:') { return @($false, "Arquivo de paginação: está em $($use -join ', ') — o ideal é deixar só no C:.") }
    return @($false, "Arquivo de paginação: está em $($use -join ', '), fora do C: — recomendado trocar.")
}
function Update-PcCheck {
    $panel = $win.FindName('PcCheckList'); if (-not $panel) { return }
    $panel.Children.Clear()
    if ($gpu.Name) { Add-PcRow $panel (-not $gpuUnsupported) "Placa de vídeo: $($gpu.Name)$(if ($gpuUnsupported) { ' (não suportada)' } elseif ($gpu.Amd) { ' (AMD, em teste)' } else { '' })" }
    else { Add-PcRow $panel $false 'Placa de vídeo: não identificada.' }
    switch (Get-HagsState) {
        'on'     { Add-PcRow $panel $true  'Agendamento de GPU: ligado.' }
        'off'    { Add-PcRow $panel $false 'Agendamento de GPU: desligado — o DLSS Frame Generation precisa dele.' }
        'reboot' { Add-PcRow $panel $false 'Agendamento de GPU: ligado, mas só vale depois de reiniciar o PC.' }
        default  { Add-PcRow $panel $true  'Agendamento de GPU: não verificado neste PC.' }
    }
    $pf = Get-PagefileCheck
    if ($pf) { Add-PcRow $panel ([bool]$pf[0]) ([string]$pf[1]) }
    if (Test-RivaTuner) { Add-PcRow $panel $false 'RivaTuner/MSI Afterburner aberto — junto com o MFG Super Motion pode fechar o jogo na abertura.' }
    else { Add-PcRow $panel $true 'RivaTuner: fechado.' }
    $gd = Get-GameDir
    if ($gd) { Add-PcRow $panel $true "Pasta do jogo: $gd" } else { Add-PcRow $panel $false 'Pasta do jogo: ainda não escolhida.' }
}
$win.FindName('BtnPcCheck').Add_Click({ $script:pagefileDrives = $null; Update-PcCheck; $ui.Status.Text = 'Verificação do PC atualizada.' })

$ui.BtnPlay.Add_Click({
    try {
        if (Test-GameOpen) { $ui.Status.Text = 'O jogo já está aberto.'; return }
        $core = if ($gpu.Amd) { 'larp-amd\larp.exe' } else { 'vodka.exe' }   # ETAPA 80
        if (-not (Test-Path (Join-Path $bin $core))) {
            # ETAPA 26: codigo-fonte do GitHub no lugar do pacote da Release
            $url = 'https://github.com/Stiven0101/StivenLVDK/releases/latest'
            $msg = "Falta o bin\$core`: esta pasta é o código-fonte do Gengar Peek, não o pacote para jogar.`n`nBaixe o Gengar Peek-vX.Y.zip em Assets, na página de Releases, e use a pasta dele.`n`nAbrir a página de download agora?"
            if ([Windows.MessageBox]::Show($msg, 'Gengar Peek', 'YesNo', 'Warning') -eq 'Yes') { Start-Process $url }
            return
        }
        if (-not (Get-GameDir)) { Show-GameDir; return }
        if ($gpuUnsupported) {
            $msg = "Sua placa ($($gpu.Name)) não é suportada: o Gengar Peek é para NVIDIA RTX e, em teste, AMD, e o jogo deve fechar sozinho.`n`nTentar abrir assim mesmo?"
            if ([Windows.MessageBox]::Show($msg, 'Gengar Peek', 'YesNo', 'Warning', 'No') -ne 'Yes') { return }
        }
        $mode = Get-Mode; $mult = Get-Mult; $fgOn = -not $ui.FgOff.IsChecked
        $chosenMode = $mode; $chosenMult = $mult   # o que fica guardado para a proxima vez
        # ETAPA 112: o Super Motion carrega mesmo com a geracao de quadros desligada, entao o aviso vale nos dois casos
        if ($mode -eq 'dlss' -and -not $gpu.Amd -and (Test-RivaTuner)) {
            $other = if ($gpu.Rtx40 -or $gpu.Rtx50) { 'native' } else { 'fsr' }
            $otherName = if ($other -eq 'native') { 'DLSS FG nativo' } else { 'FSR 3 FG' }
            $msg = "O RivaTuner (o contador de FPS que vem com o MSI Afterburner) está aberto.`n`nJunto com o MFG Super Motion, ele pode fechar o jogo logo na abertura.`n`nSim: jogar com o $otherName desta vez.`nNão: jogar assim mesmo.`nCancelar: voltar, para você fechar o RivaTuner e o MSI Afterburner.`n`nPara ver o FPS sem ele, use a tecla F9 dentro do jogo."
            $answer = [Windows.MessageBox]::Show($msg, 'Gengar Peek', 'YesNoCancel', 'Warning')
            if ($answer -eq 'Yes') { $mode = $other; if (-not $gpu.Rtx50) { $mult = '2x' } }
            elseif ($answer -ne 'No') { return }
        }
        # ETAPA 27: o DLSS Frame Generation (MFG Super Motion e o nativo) exige o Agendamento de GPU do Windows
        if ($fgOn -and $mode -in 'dlss', 'native') {
            # ETAPA 32: estado real pelo driver; o registro sozinho dava falso "desligado"
            $hags = Get-HagsState
            if ($hags -eq 'off') {
                $msg = "O ""Agendamento de GPU acelerado por hardware"" está desligado no Windows.`n`nSem ele a NVIDIA não liga o DLSS Frame Generation, e o MFG Super Motion não carrega.`n`nPara ligar: Configurações > Sistema > Vídeo > Gráficos, ative a opção e reinicie o PC.`n`nSim: abrir essas configurações agora.`nNão: jogar assim mesmo."
                if ([Windows.MessageBox]::Show($msg, 'Gengar Peek', 'YesNo', 'Warning') -eq 'Yes') {
                    Start-Process 'ms-settings:display-advancedgraphics'
                    return
                }
            } elseif ($hags -eq 'reboot') {
                $msg = "O ""Agendamento de GPU acelerado por hardware"" está ligado nas configurações, mas o Windows só aplica depois de reiniciar o PC.`n`nAté reiniciar, a NVIDIA não liga o DLSS Frame Generation, e o MFG Super Motion não carrega.`n`nSim: jogar assim mesmo.`nNão: voltar (reinicie o PC e abra de novo)."
                if ([Windows.MessageBox]::Show($msg, 'Gengar Peek', 'YesNo', 'Warning') -ne 'Yes') { return }
            }
        }
        $preset = if ($ui.PresetA.IsChecked) { 'A' } else { 'C' }
        $console = if ($ui.ConX.IsChecked) { 'X' } else { 'S' }

        $generator = if ($mode -eq 'native') { 'dlss' } else { $mode }
        Set-IniValue $settingsIni 'frame_generator' $generator ' = '
        Set-IniValue $settingsIni 'frame_generation' $(if ($fgOn) { $mult } else { 'off' }) ' = '
        if ($mode -eq 'dlss') { Set-IniValue $sm86Ini 'Preset' $preset '=' }
        $state.console = $console; $state.mode = $chosenMode; $state.mult = $chosenMult; $state.preset = $preset; $state.fg = $(if ($fgOn) { 'on' } else { 'off' })   # ETAPA 66: guarda junto o guide_seen
        $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8

        $args_ = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$(Join-Path $bin 'launch.ps1')`"")
        if ($console -eq 'S') { $args_ += '-SeriesS' }
        $args_ += switch ($mode) { 'dlss' { '-Sm86' } 'native' { '-NativeFg' } default { '-Mvfg' } }
        if ($gpu.Amd) { $args_ += '-Larp' }
        Start-Process powershell -ArgumentList $args_ -WorkingDirectory $here -WindowStyle Minimized
        $win.Close()
    } catch { $ui.Status.Text = "Erro: $($_.Exception.Message)" }
})

$ui.BtnRestore.Add_Click({
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de restaurar.'; return }
    # v1.2: confirma antes e guarda backup do que vai ser sobrescrito (como o Backup-UpdatedSettings do larp-more-better)
    $confirm = [Windows.MessageBox]::Show("Restaurar o padrão do Gengar Peek?`n`nAs suas escolhas de gráficos voltam ao padrão. Antes de mexer, o launcher guarda uma cópia dos arquivos atuais na pasta data\7952987A\backups\.", 'Gengar Peek', 'YesNo', 'Question')
    if ($confirm -ne 'Yes') { return }
    $p = Join-Path $here 'padrao-stivenlarp'
    $savedTo = ''
    try {
        $bk = Join-Path $here ('data\7952987A\backups\restore-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
        $toSave = @($settingsIni, (Join-Path $bin 'launch.ps1'), (Join-Path $here 'options.ini'), (Join-Path (Split-Path $settingsIni) 'menu_style.ini'), $sm86Ini)
        $any = $false
        foreach ($f in $toSave) {
            if (Test-Path -LiteralPath $f) {
                if (-not $any) { New-Item -ItemType Directory -Force $bk | Out-Null; $any = $true }
                Copy-Item -LiteralPath $f (Join-Path $bk (Split-Path $f -Leaf)) -Force
            }
        }
        if ($any) { $savedTo = ' Backup em data\7952987A\backups\' + (Split-Path $bk -Leaf) + '.' }
        Copy-Item (Join-Path $p 'settings.ini') $settingsIni -Force
        Copy-Item (Join-Path $p 'launch.ps1') (Join-Path $bin 'launch.ps1') -Force
        Copy-Item (Join-Path $p 'vodka.exe') (Join-Path $bin 'vodka.exe') -Force
        Copy-Item (Join-Path $p 'options.ini') (Join-Path $here 'options.ini') -Force
        Copy-Item (Join-Path $p 'menu_style.ini') (Join-Path (Split-Path $settingsIni) 'menu_style.ini') -Force   # F10 com o menu novo (ETAPA 51)
        $ui.Status.Text = "Padrão do Gengar Peek restaurado.$savedTo"
    } catch { $ui.Status.Text = "Erro ao restaurar: $($_.Exception.Message)" }
})

$ui.BtnFolder.Add_Click({ Start-Process explorer.exe $here })

# --- ETAPA 70: saves. O jogo guarda em data\7952987A\saves\<usuario>\<perfil>\ (SARCnnnn = jogos salvos).
$saveRoot = Join-Path $here 'data\7952987A\saves'
function Get-SaveProfiles([string]$root) {
    # perfis = pastas que tem SARC* ou Player* dentro (o perfil do jogo, ex.: 00000000-...-00007952987a)
    if (-not (Test-Path $root)) { return @() }
    # a propria pasta conta: a confirmacao da importacao recebe o perfil direto (antes dizia "0 jogos salvos")
    @(@(Get-Item -LiteralPath $root -Force) + @(Get-ChildItem $root -Directory -Recurse -Depth 6 -ErrorAction SilentlyContinue) | Where-Object {
        @(Get-ChildItem $_.FullName -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'SARC*' -or $_.Name -like 'Player~*' }).Count -gt 0 })
}
function Get-SaveSummary([string]$root) {
    $p = @(Get-SaveProfiles $root)
    if ($p.Count -eq 0) { return @{ Count = 0; Last = $null } }
    $slots = @($p | ForEach-Object { Get-ChildItem $_.FullName -Directory -Filter 'SARC*' -ErrorAction SilentlyContinue })
    $last = $slots | ForEach-Object { Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    @{ Count = $slots.Count; Last = $(if ($last) { $last.LastWriteTime } else { $null }) }
}
function Show-Saves {
    $s = Get-SaveSummary $saveRoot
    $win.FindName('SaveText').Text = $(if ($s.Count -eq 0) { 'Nenhum jogo salvo ainda.' }
        else { '{0} jogo(s) salvo(s), o último em {1:dd/MM/yyyy HH:mm}.' -f $s.Count, $s.Last })
}
function Find-SaveSource([string]$pick) {
    # aceita a pasta da outra instalacao, a data, a 7952987A, a saves ou o proprio perfil
    $cand = @(Get-SaveProfiles $pick)
    $mine = (Resolve-Path $saveRoot -ErrorAction SilentlyContinue).Path
    $cand = @($cand | Where-Object { -not ($mine -and $_.FullName.StartsWith($mine, [StringComparison]::OrdinalIgnoreCase)) } | Where-Object { $_.FullName -notmatch '\\saves-backup' })
    $cand | Sort-Object { (Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1).LastWriteTime } -Descending | Select-Object -First 1
}
function Find-KnownSaves {
    # ETAPA 76: onde o Larp, o LarpCity e o VODKA guardam o save em %LOCALAPPDATA% (os mesmos lugares que o VODKA
    # procura): larp\data e as pastas dos launchers, ate dois niveis abaixo. Do mais novo para o mais antigo.
    $dirs = @(Join-Path $env:LOCALAPPDATA 'larp\data')
    foreach ($d in @(Get-ChildItem $env:LOCALAPPDATA -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'larp|americas|gta|vodka' })) {
        $dirs += Join-Path $d.FullName 'data'
        foreach ($s in @(Get-ChildItem $d.FullName -Directory -Force -ErrorAction SilentlyContinue)) {
            $dirs += Join-Path $s.FullName 'data'
            foreach ($q in @(Get-ChildItem $s.FullName -Directory -Force -ErrorAction SilentlyContinue)) { $dirs += Join-Path $q.FullName 'data' }
        }
    }
    $found = @()
    foreach ($d in @($dirs | Sort-Object -Unique)) {
        $saves = Join-Path $d '7952987A\saves'
        if (-not (Test-Path -LiteralPath $saves)) { continue }
        $p = Find-SaveSource $saves
        if (-not $p) { continue }
        $s = Get-SaveSummary $p.Parent.FullName
        if ($s.Count -gt 0) { $found += [pscustomobject]@{ Dir = $p; Count = $s.Count; Last = $s.Last } }
    }
    @($found | Sort-Object Last -Descending)
}
function Import-Save {
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de importar o save.'; return }
    $src = $null
    $known = @(Find-KnownSaves)
    for ($i = 0; $i -lt $known.Count; $i++) {
        $k = $known[$i]
        $no = if ($i + 1 -lt $known.Count) { 'ver o próximo que achei' } else { 'escolher outra pasta' }
        $msg = "Achei um save do Larp/VODKA ({0} de {1}) em:`n{2}`n`n{3} jogo(s) salvo(s), o último em {4:dd/MM/yyyy HH:mm}.`n`nImportar este? (Não = {5})" -f ($i + 1), $known.Count, $k.Dir.FullName, $k.Count, $k.Last, $no
        $a = [Windows.MessageBox]::Show($msg, 'Gengar Peek', 'YesNoCancel', 'Question')
        if ($a -eq 'Cancel') { return }
        if ($a -eq 'Yes') { $src = $k.Dir; break }
    }
    if (-not $src) {
        Add-Type -AssemblyName System.Windows.Forms
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = 'Escolha a pasta da outra instalação (Gengar Peek, StivenLarp, Larp ou VODKA) ou a pasta saves dela'
        $dlg.ShowNewFolderButton = $false
        if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
        $src = Find-SaveSource $dlg.SelectedPath
        if (-not $src) { [void][Windows.MessageBox]::Show("Não achei nenhum save em:`n$($dlg.SelectedPath)`n`nEscolha a pasta da outra instalação: a que tem data\7952987A\saves.", 'Gengar Peek', 'OK', 'Warning'); return }
    }
    $s = Get-SaveSummary $src.FullName
    $msg = "Importar o save de:`n$($src.FullName)`n`n{0} jogo(s) salvo(s), o último em {1:dd/MM/yyyy HH:mm}.`n`nO save atual será guardado em data\7952987A\saves-backup antes, e o importado entra no lugar dele." -f $s.Count, $s.Last
    if ([Windows.MessageBox]::Show($msg, 'Gengar Peek', 'YesNo', 'Question') -ne 'Yes') { return }
    try {
        $dest = @(Get-SaveProfiles $saveRoot) | Select-Object -First 1
        if ($dest) {
            $bk = Join-Path $here ('data\7952987A\saves-backup\' + (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'))
            New-Item -ItemType Directory -Force $bk | Out-Null
            Copy-Item $saveRoot $bk -Recurse -Force -ErrorAction Stop
            $destPath = $dest.FullName
            Remove-Item $destPath -Recurse -Force -ErrorAction Stop
        } else {
            # sem save ainda: usa o mesmo caminho relativo da origem (usuario\perfil)
            $destPath = Join-Path $saveRoot ((Split-Path (Split-Path $src.FullName -Parent) -Leaf) + '\' + $src.Name)
        }
        New-Item -ItemType Directory -Force $destPath | Out-Null
        Copy-Item (Join-Path $src.FullName '*') $destPath -Recurse -Force -ErrorAction Stop
        Show-Saves; $ui.Status.Text = 'Save importado. O anterior ficou em saves-backup.'
    } catch { [void][Windows.MessageBox]::Show("Não deu para importar: $($_.Exception.Message)`nO backup do save atual está em data\7952987A\saves-backup.", 'Gengar Peek', 'OK', 'Error') }
}
$win.FindName('BtnSaveOpen').Add_Click({
    New-Item -ItemType Directory -Force $saveRoot | Out-Null
    $p = @(Get-SaveProfiles $saveRoot) | Select-Object -First 1
    Start-Process explorer.exe $(if ($p) { $p.FullName } else { $saveRoot })
})
$win.FindName('BtnSaveImport').Add_Click({ Import-Save })

# --- versao e aviso de versao nova (ETAPA 28; v1.4: olha as releases do proprio Gengar Peek; v1.6: botao Atualizar) ---
$win.FindName('VerRun').Text = " v$gengarVersion"
function Test-Newer([string]$tag) { try { [version]($tag.Trim().TrimStart('v', 'V')) -gt [version]$gengarVersion } catch { $false } }
function Set-UpdateButton([string]$text, [string]$icon, [bool]$enabled) {
    $btn = $win.FindName('BtnUpdate'); if (-not $btn) { return }
    $tb = $win.FindName('UpdateText'); $ib = $win.FindName('UpdateIcon')
    if ($tb) { $tb.Text = $text }
    if ($ib) { $ib.Text = $icon }
    $btn.IsEnabled = $enabled
}
function Show-Update([string]$tag) {
    $script:updateTag = $tag
    $ui.UpdateBox.Tag = "Nova versão $tag disponível!"
    $ui.UpdateBox.Visibility = 'Visible'
    Set-UpdateButton "Atualizar para $tag" ([string][char]0x21BB) $true
}
function Get-UpdateZipUrl([string]$tag) {
    "https://github.com/luiguidacruzrocha7-hue/gengar-peek/releases/download/$tag/Gengar-Peek-$tag.zip"
}
function Start-UpdateTask([string]$mode, [string]$tag, [bool]$auto) {
    if ($script:updTask) { return }
    $script:updTask = $true; $script:updMode = $mode; $script:updTag = $tag; $script:updAuto = $auto
    if ($mode -eq 'check') {
        if (-not $auto) {
            Set-UpdateButton 'Verificando...' ([string][char]0x2026) $false
            $ui.Status.Text = 'Procurando atualizações do Gengar Peek...'
        }
        $script:updPs = [powershell]::Create().AddScript({
            param($fake)
            if ($fake) { return $fake }   # so para teste
            try {
                [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
                (Invoke-RestMethod 'https://api.github.com/repos/luiguidacruzrocha7-hue/gengar-peek/releases/latest' `
                    -Headers @{ 'User-Agent' = 'Gengar-Peek-Launcher' } -TimeoutSec 8).tag_name
            } catch { $null }
        }).AddArgument($env:STIVENLARP_LAUNCHER_FAKE_LATEST)
    } else {
        Set-UpdateButton "Baixando $tag..." ([string][char]0x21E9) $false
        $ui.Status.Text = "Baixando a atualização $tag do Gengar Peek..."
        $script:updPs = [powershell]::Create().AddScript({
            param($zipUrl, $tag, $fakeZip, $tempRoot)
            try {
                $ProgressPreference = 'SilentlyContinue'
                $dir = Join-Path $tempRoot "Gengar-Peek-update-$tag"
                $zip = "$dir.zip"
                if (Test-Path -LiteralPath $dir) { Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue }
                if (Test-Path -LiteralPath $zip) { Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue }
                if ($fakeZip) { Copy-Item -LiteralPath $fakeZip -Destination $zip -Force -ErrorAction Stop }   # so para teste
                else {
                    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
                    Invoke-WebRequest -Uri $zipUrl -OutFile $zip -UseBasicParsing -TimeoutSec 120
                }
                Add-Type -AssemblyName System.IO.Compression.FileSystem
                [IO.Compression.ZipFile]::ExtractToDirectory($zip, $dir)
                return $dir
            } catch { return $null }
        }).AddArgument((Get-UpdateZipUrl $tag)).AddArgument($tag).AddArgument($env:STIVENLARP_LAUNCHER_FAKE_UPDATE_ZIP).AddArgument([IO.Path]::GetTempPath())
    }
    $script:updAsync = $script:updPs.BeginInvoke()
    if (-not $script:updTimer) {
        $script:updTimer = New-Object Windows.Threading.DispatcherTimer
        $script:updTimer.Interval = [TimeSpan]::FromMilliseconds(200)
        $script:updTimer.Add_Tick({ Step-UpdateTask })
    }
    $script:updTimer.Start()
}
function Copy-UpdateFiles([string]$srcDir) {
    $root = if ($env:STIVENLARP_LAUNCHER_FAKE_UPDATE_ROOT) { $env:STIVENLARP_LAUNCHER_FAKE_UPDATE_ROOT } else { $here }   # FAKE so para teste
    $relList = @('bin\gengar-peek.ps1', 'bin\assets\haunter-logo.png', 'bin\assets\haunter-icon.ico', 'bin\assets\gengar-peek-exe.cs', 'bin\assets\genkar.mp3', 'LEIA-GENGAR-PEEK.txt', 'LICENSE.txt', 'Gengar Peek.exe')
    if (-not (Test-Path -LiteralPath (Join-Path $srcDir 'bin\gengar-peek.ps1'))) { return $null }
    $copied = 0; $skipped = @(); $scriptOk = $false
    foreach ($rel in $relList) {
        $src = Join-Path $srcDir $rel
        if (-not (Test-Path -LiteralPath $src)) { continue }
        $dst = Join-Path $root $rel
        $dd = Split-Path -Parent $dst
        if (-not (Test-Path -LiteralPath $dd)) { New-Item -ItemType Directory -Force -Path $dd | Out-Null }
        try {
            Copy-Item -LiteralPath $src -Destination $dst -Force -ErrorAction Stop
            $copied++
            if ($rel -eq 'bin\gengar-peek.ps1') { $scriptOk = $true }
        } catch { $skipped += $rel }
    }
    if (-not $scriptOk) { return $null }
    [pscustomobject]@{ Copied = $copied; Skipped = @($skipped) }
}
function Step-UpdateTask {
    if (-not $script:updAsync -or -not $script:updAsync.IsCompleted) { return }
    $script:updTimer.Stop()
    $mode = $script:updMode; $tag = $script:updTag; $auto = $script:updAuto
    $result = $null
    try { $result = @($script:updPs.EndInvoke($script:updAsync))[0] } catch { $result = $null }
    try { $script:updPs.Dispose() } catch {}
    $script:updPs = $null; $script:updAsync = $null; $script:updTask = $false
    if ($mode -eq 'check') {
        if ($result -and (Test-Newer ([string]$result))) {
            Show-Update (([string]$result).Trim())
            if ($auto) { return }
            Start-UpdateTask 'install' $script:updateTag $false
            return
        }
        Set-UpdateButton 'Atualizar' ([string][char]0x21BB) $true
        if (-not $auto) {
            if ($result) { $ui.Status.Text = "Gengar Peek v$gengarVersion já está na versão mais recente." }
            else { $ui.Status.Text = 'Não foi possível verificar atualizações agora (sem internet?).' }
        }
        return
    }
    if (-not $result) {
        Set-UpdateButton "Atualizar para $tag" ([string][char]0x21BB) $true
        $ui.Status.Text = "Não deu para baixar a atualização $tag agora. Tente de novo ou abra a página de Releases."
        return
    }
    $done = Copy-UpdateFiles ([string]$result)
    try {
        $zipF = "$($result).zip"
        if (Test-Path -LiteralPath $zipF) { Remove-Item -LiteralPath $zipF -Force -ErrorAction SilentlyContinue }
        if (Test-Path -LiteralPath $result) { Remove-Item -LiteralPath $result -Recurse -Force -ErrorAction SilentlyContinue }
    } catch {}
    if (-not $done) {
        Set-UpdateButton "Atualizar para $tag" ([string][char]0x21BB) $true
        $ui.Status.Text = "A atualização $tag baixou, mas não deu para aplicar os arquivos. Baixe o zip na página de Releases."
        return
    }
    if ($env:STIVENLARP_LAUNCHER_FAKE_UPDATE_ROOT) {   # so para teste: nao reinicia
        Set-UpdateButton 'Atualizar' ([string][char]0x21BB) $true
        $ui.Status.Text = "Atualização $tag aplicada (teste). Arquivos: $($done.Copied)."
        return
    }
    $ui.Status.Text = "Atualizado para $tag. Abrindo o Gengar Peek novo..."
    try {
        $exe = Join-Path $here 'Gengar Peek.exe'
        if (Test-Path -LiteralPath $exe) { Start-Process -FilePath $exe -WorkingDirectory $here }
        else { Start-Process powershell -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$bin\gengar-peek.ps1`"") -WorkingDirectory $here }
        $win.Close()
    } catch {
        $ui.Status.Text = "Atualizado para $tag, mas não deu para reabrir sozinho: abra o Gengar Peek de novo."
        Set-UpdateButton 'Atualizar' ([string][char]0x21BB) $true
    }
}
$ui.UpdateBox.Add_Click({ Start-Process $releasesUrl })
$win.FindName('BtnUpdate').Add_Click({
    if ($script:updTask) { return }
    if ($script:updateTag -and (Test-Newer $script:updateTag)) { Start-UpdateTask 'install' $script:updateTag $false }
    else { Start-UpdateTask 'check' '' $false }
})
function Start-UpdateCheck {
    if ($env:STIVENLARP_LAUNCHER_FAKE_LATEST) {
        # so para teste: finge que esta e a ultima versao no GitHub
        if (Test-Newer $env:STIVENLARP_LAUNCHER_FAKE_LATEST) { Show-Update $env:STIVENLARP_LAUNCHER_FAKE_LATEST }
        return
    }
    if ($env:STIVENLARP_LAUNCHER_SNAPSHOT) { return }
    # pergunta ao GitHub a ultima Release sem travar a janela; sem internet, nao mostra nada
    Start-UpdateTask 'check' '' $true
}


# v1.4: trabalho pesado (tela, verificacao do PC, saves e aviso de versao) roda depois da primeira pintura
function Initialize-Deferred {
    if ($script:deferredDone) { return }
    $script:deferredDone = $true
    Write-Timing 'deferred-start'
    Update-DisplayMode
    Update-FpsCard
    Update-PcCheck
    Show-Saves
    $pfText = Get-PagefileText
    $win.FindName('GuidePagefile').Text = $pfText; $win.FindName('GuidePagefilePop').Text = $pfText
    if ($win.FindName('NavGraphics').IsChecked) { Update-GraphicsPage }
    Start-UpdateCheck
    Write-Timing "deferred-end ini-reads=$($script:iniReads) ini-hits=$($script:iniHits) rows-built=$($script:graphicsRowBuilds)"
}
$win.Add_Loaded({
    if ($env:STIVENLARP_LAUNCHER_SNAPSHOT) { return }
    $win.Dispatcher.BeginInvoke([Action]{ Initialize-Deferred }, [Windows.Threading.DispatcherPriority]::Background) | Out-Null
})
$win.Add_ContentRendered({ Write-Timing 'first-paint' })

if ($env:STIVENLARP_LAUNCHER_SEARCH) { $win.FindName('GraphicsSearch').Text = $env:STIVENLARP_LAUNCHER_SEARCH }   # so para conferir o visual
if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'graphics') { $win.FindName('NavGraphics').IsChecked = $true }   # so para conferir o visual
if ($env:STIVENLARP_LAUNCHER_SNAPSHOT) {
    # so para conferir o visual: desenha a janela num PNG e sai, sem abrir nada
    Initialize-Deferred
    $win.Show(); $win.UpdateLayout()
    $rtb = New-Object Windows.Media.Imaging.RenderTargetBitmap ([int]$win.ActualWidth), ([int]$win.ActualHeight), 96, 96, ([Windows.Media.PixelFormats]::Pbgra32)
    $rtb.Render($win)
    $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder
    $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($rtb))
    $fs = [IO.File]::Create($env:STIVENLARP_LAUNCHER_SNAPSHOT); $enc.Save($fs); $fs.Close()
    Write-Timing 'render'
    $win.Close(); return
}
$null = $win.ShowDialog()
