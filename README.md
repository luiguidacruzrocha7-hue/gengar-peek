<p align="center">
  <img src="docs/haunter-logo.png" width="150" alt="Gengar Peek">
</p>

<h1 align="center">Gengar Peek</h1>
<p align="center">Launcher roxo personalizado para o pacote <b>StivenLVDK v3.9</b>, com visual inspirado no launcher da Julia (barra superior com abas, cartões de borda fina, botões em pílula, submenu lateral nos Gráficos e rodapé de status, tudo na mesma paleta roxa), mascote Haunter, música de abertura com controles de volume e play/stop, cartão <b>FPS e sua tela</b> (entende o limite do jogo, o multiplicador e os Hz do monitor), botão <b>Atualizar</b> que baixa e aplica a versão nova sozinho e melhorias inspiradas no launcher do larp-more-better.</p>

<p align="center">
  <a href="https://github.com/luiguidacruzrocha7-hue/gengar-peek/releases/latest"><img alt="Download" src="https://img.shields.io/badge/download-v1.6.0-A855F7?style=for-the-badge&logo=github"></a>
  <img alt="GPL-3.0" src="https://img.shields.io/badge/license-GPL--3.0-D8B4FE?style=for-the-badge">
  <img alt="Windows" src="https://img.shields.io/badge/Windows-10%20%2F%2011-2E2342?style=for-the-badge&logo=windows">
</p>

![Tela Jogar](docs/screenshot-jogar.png)

## Baixar

- **Pacote pronto (overlay):** [Gengar-Peek-v1.6.0.zip](https://github.com/luiguidacruzrocha7-hue/gengar-peek/releases/latest) — é só extrair dentro da pasta do StivenLVDK.
- **Código-fonte:** botão **Code → Download ZIP** ou `git clone https://github.com/luiguidacruzrocha7-hue/gengar-peek.git`.

## Como instalar

1. Tenha o **StivenLVDK v3.9** extraído em uma pasta. Se ainda não tem, baixe o pacote base em [github.com/Stiven0101/StivenLVDK/releases/latest](https://github.com/Stiven0101/StivenLVDK/releases/latest) e extraia tudo.
2. Baixe `Gengar-Peek-v1.6.0.zip` na página de [Releases](https://github.com/luiguidacruzrocha7-hue/gengar-peek/releases/latest).
3. Extraia o conteúdo do zip **dentro da pasta do StivenLVDK** (onde fica o `StivenLVDK Launcher.exe`), mandando substituir os arquivos quando perguntar. Os arquivos novos são:
   - `Gengar Peek.exe`
   - `bin\gengar-peek.ps1`
   - `bin\assets\haunter-logo.png`
   - `bin\assets\haunter-icon.ico`
   - `bin\assets\genkar.mp3`
   - `bin\assets\gengar-peek-exe.cs`
4. Abra **`Gengar Peek.exe`**. Pronto.

O `StivenLVDK Launcher.exe` original **não é alterado**: os dois launchers convivem na mesma pasta, usam o mesmo `game-dir.txt`, o mesmo `bin\launcher.json` (últimas escolhas) e o mesmo `data\7952987A\settings.ini`. Pode abrir por qualquer um.

> O `Gengar Peek.exe` é só um atalho nativo (sem janela de console) que chama `bin\gengar-peek.ps1` com o PowerShell que já vem no Windows 10/11. Não precisa instalar nada.

## O que o Gengar Peek faz

Tudo o que o launcher original do StivenLVDK v3.9 faz, com outro visual:

- **Atualizar dentro do próprio launcher (v1.6.0):** botão **↻ Atualizar** na faixa de status do rodapé. Ao clicar, ele consulta as releases do GitHub; se houver versão nova, baixa o `Gengar-Peek-vX.Y.Z.zip`, extrai, aplica os arquivos na pasta do launcher e reabre o Gengar Peek já atualizado. Se já estiver na versão mais recente, avisa na barra de status; sem internet, avisa que não deu para verificar. Quando a checagem automática encontra uma versão nova, o botão muda para **↻ Atualizar para vX.Y.Z** (e o aviso no topo da aba Jogar continua abrindo a página de Releases no navegador).
- **Visual v1.5.0 (inspirado no launcher da Julia):** barra superior com a marca à esquerda, abas no centro (a ativa ganha sublinhado roxo) e chip de status + minimizar/fechar à direita; títulos grandes com sobrancelha em roxo; cartões de borda fina arredondada; botões em pílula (primário preenchido de roxo e secundário contornado); marca-d'água discreta de listras diagonais no canto inferior direito; submenu lateral em pílulas nos Gráficos Avançados; e rodapé em duas faixas (ações com status + `JOGAR` e faixa fina com versão, Discord, música e atalhos). Mesma paleta roxa e todos os recursos abaixo preservados.
- **Jogar:** escolha entre **Ligada / Desligada** a geração de quadros, gerador (MFG Super Motion, DLSS FG nativo, FSR 3 FG, MVFG, XeSS FG, conforme a placa), preset do Super Motion (A/C), multiplicador (2x a 6x) e console (Series S/X).
- **FPS e sua tela:** o launcher lê a taxa real do monitor e o limite de FPS do jogo (`picture|frame_rate` no `settings.ini`), combina com o multiplicador ativo e mostra o **FPS efetivo** (ex.: limite 60 FPS × 4x = 240 FPS numa tela de 180 Hz). Um selo avisa se a configuração **aproveita a tela**, **desperdiça FPS**, deixa **sobra de tela** ou está **sem geração**, e o botão **Ajustar para minha tela** escolhe sozinho o limite e o multiplicador que mais se aproximam dos Hz do monitor (ex.: 180 Hz → 60 × 3 = 180 FPS) e grava o `frame_rate` no `settings.ini`.
- **Detecção automática de placa:** NVIDIA abre o VODKA; AMD abre o larp-amd; GTX série 16 usa o núcleo próprio. Avisos de Agendamento de GPU, RivaTuner e placa não suportada continuam iguais.
- **Gráficos Avançados:** mais de 100 opções do `settings.ini` em abas por categoria (vídeo, upscale, desempenho, câmera, iluminação, sombras, ray tracing, texturas, detalhes, água, personagens), com gravação na hora.
- **Saves:** resumo dos jogos salvos, abrir a pasta e importar save de outra instalação com backup automático do atual.
- **Correções realizadas**, **Orientações**, **Sobre e créditos** e **Apoie meu projeto** (quando `bin\assets\pix.png` existe).
- **Restaurar padrão** e **Abrir pasta** na barra inferior, e a checagem de nova versão do pacote base no GitHub.
- **Pasta do jogo:** escolhida na primeira execução e trocável depois pelo botão **Trocar pasta**.
- **Música de abertura com controles:** a faixa `bin\assets\genkar.mp3` começa a tocar assim que o menu abre, em loop, com o volume padrão em **10%**. Na faixa de status do rodapé ficam os botões **Parar / Tocar** e **Vol 10%** (cicla 10% → 25% → 50% → 75% → 100% → Mudo). O volume escolhido fica salvo em `bin\launcher.json` e volta na próxima abertura. Fecha junto com a janela; sem o arquivo, o launcher abre em silêncio.

### Novidades da v1.6.0 (botão Atualizar)

- **Botão ↻ Atualizar no rodapé:** fica na faixa de status, ao lado da versão. Um clique procura a release mais recente no GitHub; se houver uma nova, baixa o zip oficial, aplica os arquivos (script, artes, textos e o atalho `.exe` quando não está em uso) e reabre o Gengar Peek já na versão nova. Se já estiver atualizado, a barra de status mostra "já está na versão mais recente"; sem internet, avisa que não deu para verificar.
- **Integrado à checagem automática:** quando a verificação de abertura encontra uma versão nova, o aviso no topo da aba Jogar aparece e o botão do rodapé vira **↻ Atualizar para vX.Y.Z** — aí é só clicar para baixar e instalar. Clicar no aviso continua abrindo a página de Releases no navegador.
- **Estados visíveis:** o botão mostra `Verificando…`, `Baixando vX.Y.Z…` e fica desabilitado enquanto trabalha, para não disparar duas atualizações; ao terminar, mostra "Atualizado para vX.Y.Z. Abrindo o Gengar Peek novo..." e reinicia. Se o download falhar, volta ao normal com a mensagem de erro na barra de status.
- **Teste sem risco:** as variáveis `STIVENLARP_LAUNCHER_FAKE_LATEST`, `STIVENLARP_LAUNCHER_FAKE_UPDATE_ZIP` e `STIVENLARP_LAUNCHER_FAKE_UPDATE_ROOT` permitem simular versão nova, zip local e pasta de destino sem baixar nada nem reiniciar o launcher.
- **Nada de comportamento removido:** os 96 controles nomeados (os 93 anteriores + `BtnUpdate`, `UpdateIcon` e `UpdateText`) foram conferidos em tempo de execução, sem nenhum faltando, e o primeiro quadro ficou em ~1,44–1,47 s nos testes locais.

### Novidades da v1.5.0 (novo tema visual, mesmas cores e otimizações)

- **Visual novo inspirado no launcher da Julia:** barra superior com logo/wordmark à esquerda, abas centralizadas (`Jogar`, `Gráficos`, `Correções`, `Orientações`, `Sobre` e `Apoie`) com sublinhado roxo na aba ativa, chip de status e controles de janela à direita; títulos grandes com linha de sobrancelha (eyebrow) em roxo; cartões de borda fina arredondada sobre o fundo `#0B0714`; botões em pílula (primário preenchido e secundário de contorno fino); marca-d'água de listras diagonais discretas no canto inferior direito.
- **Gráficos Avançados e busca:** o submenu de categorias virou uma lista lateral de pílulas com destaque arredondado na categoria ativa; a busca continua filtrando todas as categorias e, enquanto há texto, o menu lateral é recolhido para a lista usar a largura inteira.
- **Rodapé em duas faixas:** a barra de ação traz o selo de status e os botões `Restaurar padrão`, `Abrir pasta` e `JOGAR`; a faixa fina abaixo mostra versão, crédito de fã, `Servidor no Discord`, controles de música e os atalhos `Ctrl+F Buscar` / `Esc Limpar`. As janelas de boas-vindas e de orientação rápida também foram redesenhadas no mesmo estilo.
- **Nada de comportamento removido:** os 93 controles nomeados, a navegação, o cartão **FPS e sua tela**, o botão **Ajustar para minha tela**, o cache de INI/gráficos, a inicialização adiada e a checagem de atualização continuam iguais. Nos testes locais o primeiro quadro ficou em ~1,37–1,45 s (v1.4.0: ~1,40–1,46 s) e a inicialização adiada terminou em ~1,99–2,05 s (v1.4.0: ~2,05–2,13 s), com o mesmo cache ao abrir Gráficos (`ini-reads=1 ini-hits=2 rows-built=1`).

![Tela Correções no tema novo](docs/screenshot-correcoes.png)

### Novidades da v1.4.0 (FPS e sua tela + launcher mais leve)

- **Cartão "FPS e sua tela" na aba Jogar:** mostra **Sua tela** (resolução e Hz reais lidos do monitor), **Limite do jogo** (o `frame_rate` do `settings.ini`; se estiver `default`, indica o padrão do jogo, ~60 FPS), **Geração** (multiplicador e gerador ativo, ou "desligada") e **FPS efetivo** (limite × multiplicador). As contas usadas: 1x quando a geração está desligada; 2x no FSR 3 FG / XeSS FG ou em placa sem suporte a 3x+; 2x a 4x no DLSS FG nativo (driver recente em RTX 50) e 2x a 6x no MFG/MVFG.
- **Selo de diagnóstico:** **APROVEITA A TELA** quando o FPS efetivo bate com os Hz (diferença de até 3 FPS ou 3%); **FPS DESPERDIÇADO** quando passa da tela (aviso âmbar, com dica de baixar o multiplicador ou o limite); **SOBRA TELA** quando fica abaixo (dica para subir); **SEM GERAÇÃO** quando a geração está desligada e o limite já acompanha a tela; **TELA NÃO LIDA** se não foi possível detectar o monitor.
- **Botão "Ajustar para minha tela":** testa limites de 20/30/40/60 FPS com os multiplicadores que o gerador e a placa aceitam e escolhe o maior FPS efetivo que não passa dos Hz do monitor (empate fica com o menor multiplicador e o maior limite). Aplica a geração ligada/desligada, o multiplicador, grava o `frame_rate` no `settings.ini` e atualiza o cartão e a página de Gráficos na hora. Exemplos: 180 Hz → 60 × 3; 144 Hz → 60 × 2; 165 Hz → 40 × 4; 60 Hz → geração desligada com limite 60.
- **Otimização de verdade:** o `Read-IniValues` agora guarda o INI analisado em cache por data de modificação e tamanho (gravações do launcher invalidam só aquele arquivo), e as linhas de `bin\graficos-avancados.txt` são analisadas e agrupadas por categoria uma única vez; `Win32_PageFileUsage` também é consultado uma vez e reaproveitado entre a verificação do PC e a tela de paginação.
- **Abertura mais leve:** a detecção de tela/Hz, a verificação do PC, os saves, a paginação e a checagem de atualização saem do caminho crítico e rodam adiadas depois que a janela aparece (o essencial pinta primeiro). A checagem de atualização agora consulta as releases do próprio Gengar Peek.
- **Diagnóstico opcional:** com a variável `STIVENLARP_LAUNCHER_TIMING` apontando para um arquivo, o launcher grava marcos de tempo (`xaml`, `ui`, `first-paint`, `deferred-end` com contadores de leituras/hits de INI e linhas de gráficos construídas). Sem a variável, não custa nada. Nos testes locais o primeiro quadro caiu de ~1,7–2,0 s para ~1,35 s e a inicialização adiada terminou por volta de 1,9–2,0 s.

![Cartão FPS e sua tela na aba Jogar](docs/screenshot-fps.png)

### Novidades da v1.3.0 (controles de música)

- **Parar / Tocar:** botão no rodapé que pausa e retoma a música na hora, com o ícone alternando entre ■ e ▶ e a dica do botão mudando junto.
- **Volume:** botão que cicla 10% → 25% → 50% → 75% → 100% → Mudo (mostra `Mudo` em 0%); o valor fica guardado em `bin\launcher.json` (`music_volume`) sem mexer nas outras escolhas.
- **Estado inicial:** continua tocando em loop ao abrir, no volume salvo (10% na primeira vez) e com o botão mostrando **■ Parar**.

### Novidades da v1.2.0 (inspiradas no launcher do larp-more-better v0.6.3)

- **Busca nos Gráficos Avançados:** caixa de busca ao vivo (**Ctrl+F** de qualquer aba; **Esc** limpa) que procura em todas as categorias por nome, chave, descrição, valor ou categoria, sem diferenciar maiúsculas nem acentos (`resolucao` acha "Resolução"). Cada resultado mostra a tag da categoria e o contador; sem resultado, sugere termos.
- **Resolução nativa marcada:** o launcher lê o modo real da tela (resolução e taxa de atualização, via `EnumDisplaySettingsW`, como o `display.ps1` do larp-more-better). A aba Vídeo e tela mostra "Sua tela agora: 2560x1440 · 180 Hz" e o botão da resolução nativa ganha o selo **SUA TELA · 180 Hz**.
- **Verificação do PC na aba Jogar:** quadro com placa de vídeo, Agendamento de GPU (estado real pelo driver), arquivo de paginação, RivaTuner aberto/fechado e pasta do jogo, com botão **Verificar de novo**. Atualiza sozinho ao trocar a pasta do jogo.
- **Restaurar padrão mais seguro:** pede confirmação e guarda uma cópia dos arquivos atuais em `data\7952987A\backups\restore-AAAAMMDD-HHMMSS\` antes de sobrescrever (como o backup de configurações do larp-more-better).
- **Erros não derrubam mais o launcher:** falhas ficam registradas em `logs\launcher-error.txt` (data, hora e origem). Erro dentro de um clique vira aviso na barra de status; erro fatal mostra uma mensagem amigável e grava o log. `$ProgressPreference = 'SilentlyContinue'` evita lentidão em operações do PowerShell.

![Gráficos Avançados com a resolução nativa marcada](docs/screenshot-graficos.png)
![Busca nos Gráficos Avançados](docs/screenshot-busca.png)

### Paleta roxa personalizada

| Elemento | Cor |
|---|---|
| Fundo da janela | `#0B0714` |
| Cartões / superfícies | `#151022` / `#1B1429` |
| Superfície em hover | `#2C1D45` |
| Linhas / bordas | `#2E2342` |
| Destaque primário (JOGAR, selo RECOMENDADO, seleção) | `#A855F7` |
| Destaque suave (links, textos de apoio, ícones) | `#D8B4FE` |
| Hover do destaque | `#C084FC` |
| Texto principal / secundário | `#F2F2F5` / `#B9AED6` |

### Identidade

- Mascote **Haunter** roxo em vetor (gerado por `tools/build-gengar-peek.ps1`) na barra superior, na tela de boas-vindas e no ícone do `.exe` (16 a 256 px).
- Wordmark **Gengar Peek** na barra superior e "Bem-vindo ao Gengar Peek" na primeira execução.
- Título da janela, diálogos, abas e créditos com o nome novo. Os links para o repositório base `Stiven0101/StivenLVDK` e o convite do Discord continuam os originais.

![Boas-vindas](docs/screenshot-boas-vindas.png)

## Conteúdo do repositório

```
Gengar Peek.exe                 atalho nativo que abre o launcher
bin/gengar-peek.ps1             launcher WPF (tema roxo, mascote Haunter, música com parar/tocar e volume, cartão FPS e sua tela)
bin/assets/haunter-logo.png     arte do Haunter (512 px)
bin/assets/haunter-icon.ico     ícone do executável (16 a 256 px)
bin/assets/genkar.mp3           música de abertura (toca em loop, volume 10%)
bin/assets/gengar-peek-exe.cs   fonte do atalho nativo
tools/build-gengar-peek.ps1     gerador do script e das artes a partir do launcher base
tools/gengar-v12.pairs.txt      pares de texto que o gerador aplica para as melhorias da v1.2.0
tools/gengar-v13.pairs.txt      pares de texto que o gerador aplica para os controles de música da v1.3.0
tools/gengar-v14.pairs.txt      pares de texto que o gerador aplica para o cartão FPS, os caches e a inicialização adiada da v1.4.0
tools/gengar-v15.pairs.txt      pares de texto que o gerador aplica para o tema visual da v1.5.0 (XAML novo, versão e recolher o menu lateral na busca)
tools/gengar-v16.pairs.txt      pares de texto que o gerador aplica para o botão Atualizar da v1.6.0 (XAML do rodapé, lógica de atualização e versão)
docs/                           capturas de tela e arte
LEIA-GENGAR-PEEK.txt            instruções curtas que vão no zip
LICENSE.txt                     GPL-3.0
```

## Compilar

O executável é um stub WinForms de ~58 KB. Para recompilar (com o `csc.exe` do .NET Framework, já presente no Windows 10/11):

```bat
csc /target:winexe /win32icon:bin\assets\haunter-icon.ico /out:"Gengar Peek.exe" bin\assets\gengar-peek-exe.cs
```

O script `bin\gengar-peek.ps1` é derivado de `bin\launcher.ps1` do StivenLVDK v3.9. Para regerar a partir de uma instalação local do pacote base:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\build-gengar-peek.ps1 -Root "C:\caminho\para\stiven"
```

O script gera `bin\gengar-peek.ps1`, `bin\assets\haunter-logo.png` e `bin\assets\haunter-icon.ico` idênticos aos publicados aqui. O `bin\assets\genkar.mp3` não é gerado pela ferramenta: é um arquivo de áudio separado que acompanha o release (basta copiá-lo para `bin\assets\`). As melhorias da v1.2.0, os controles de música da v1.3.0, o cartão FPS com as otimizações da v1.4.0, o tema visual da v1.5.0 e o botão Atualizar da v1.6.0 são aplicados pelo mesmo gerador a partir de `tools\gengar-v12.pairs.txt`, `tools\gengar-v13.pairs.txt`, `tools\gengar-v14.pairs.txt`, `tools\gengar-v15.pairs.txt` e `tools\gengar-v16.pairs.txt`, nesta ordem (o gerador falha se alguma âncora não bater exatamente uma vez).

## Créditos

- **StivenLVDK** e o launcher original: Stiven Melo — [github.com/Stiven0101/StivenLVDK](https://github.com/Stiven0101/StivenLVDK).
- **Larp** (LarpCity), base das features e núcleo AMD: [github.com/larpcity/larp](https://github.com/larpcity/larp).
- **larp-amd**, por iceboerg00: [github.com/iceboerg00/larp-amd](https://github.com/iceboerg00/larp-amd).
- **VODKA**, por skuza (núcleo NVIDIA): [github.com/skuza-oss/vodka](https://github.com/skuza-oss/vodka).
- Correção de luz e sombras para GTX série 16: EkaL (KittyX FPS). MFG Super Motion: sdli1995. NVIDIA Streamline/DLSS, Intel XeSS, AMD FSR.
- **Música de abertura:** faixa `GENKAR` (`bin\assets\genkar.mp3`), adicionada a pedido do autor do tema; os direitos são dos respectivos donos.
- **Ideias de usabilidade da v1.2.0:** launcher do **larp-more-better v0.6.3** (busca de opções, verificação do PC, detecção do display real, backup de configurações e log de erros), reescritas em WPF no tema roxo do Gengar Peek.
- **Inspiração visual da v1.5.0:** layout do launcher da Julia (barra superior com abas, cartões de borda fina, botões em pílula, submenu lateral e rodapé de status), reimplementado em WPF com a paleta roxa do Gengar Peek.

Este repositório contém **apenas o tema alternativo do launcher** — nenhum binário de jogo, shader ou núcleo de geração de quadros é redistribuído aqui; esses arquivos continuam vindo do pacote base do StivenLVDK.

## Licença

GPL-3.0, a mesma do pacote base. Veja [LICENSE.txt](LICENSE.txt).

Gengar é um personagem da Nintendo / Game Freak; este é um tema de fã, sem afiliação com os donos da marca. Projeto de fã, sem ligação com a Rockstar Games.
