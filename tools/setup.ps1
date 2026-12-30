<#
.SYNOPSIS
  Prepara um computador Windows para compilar e executar o jogo e para usar o
  Claude Code com os MCPs e skills do projeto. Pode ser executado várias vezes.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File tools\setup.ps1
  powershell -ExecutionPolicy Bypass -File tools\setup.ps1 -ComBlender
#>
param(
  # Onde clonar o Flutter, se não houver um compatível.
  [string]$FlutterDir = (Join-Path $HOME 'flutter'),
  # Instala também o Blender e o add-on do MCP (modelagem 3D, cerca de 1,5 GB).
  [switch]$ComBlender
)

$ErrorActionPreference = 'Stop'
$FlutterMinimo = [version]'3.50.4'
$Raiz = Split-Path $PSScriptRoot -Parent

function Test-Comando($nome) { [bool](Get-Command $nome -ErrorAction SilentlyContinue) }

function Update-CaminhoDaSessao {
  $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
    [Environment]::GetEnvironmentVariable('Path', 'User')
}

function Install-ComWinget($id, $comando) {
  if ($comando -and (Test-Comando $comando)) { return }
  Write-Host "Instalando $id..."
  winget install --id $id -e --accept-source-agreements --accept-package-agreements
  Update-CaminhoDaSessao
}

function Get-VersaoFlutter($exe) {
  # A primeira execução baixa o Dart e mistura mensagens na saída.
  & $exe --version | Out-Host
  $saida = & $exe --version --machine | Out-String
  $json = $saida.Substring($saida.IndexOf('{')) | ConvertFrom-Json
  [version]($json.frameworkVersion -replace '-.*')
}

# Vale o PATH salvo, mesmo num terminal aberto antes de uma execução anterior.
Update-CaminhoDaSessao

if (-not (Test-Comando winget)) { throw 'winget não encontrado. Instale o "Instalador de Aplicativo" pela Microsoft Store.' }

Install-ComWinget 'Git.Git' 'git'
Install-ComWinget 'astral-sh.uv' 'uvx'
# JDK para o PMD CPD (tools/qualidade.ps1 procura `java` no PATH).
Install-ComWinget 'Microsoft.OpenJDK.21' 'java'
if (-not (Test-Comando java)) {
  Write-Warning 'java não está no PATH; os portões de qualidade vão falhar. Instale um JDK e abra um terminal novo.'
}

# --- Flutter ---------------------------------------------------------------
$flutter = (Get-Command flutter -ErrorAction SilentlyContinue).Source
if (-not $flutter -or (Get-VersaoFlutter $flutter) -lt $FlutterMinimo) {
  $flutter = Join-Path $FlutterDir 'bin\flutter.bat'
  if (-not (Test-Path $flutter)) {
    git clone --filter=blob:none -b stable https://github.com/flutter/flutter.git $FlutterDir
    if ($LASTEXITCODE -ne 0) { throw 'Falha ao clonar o Flutter.' }
  }
  if ((Get-VersaoFlutter $flutter) -lt $FlutterMinimo) {
    throw "O Flutter em $FlutterDir é anterior a $FlutterMinimo. Atualize-o ou use -FlutterDir com uma pasta nova."
  }
  $bin = Split-Path $flutter -Parent
  $usuario = [Environment]::GetEnvironmentVariable('Path', 'User')
  if (($usuario -split ';') -notcontains $bin) {
    [Environment]::SetEnvironmentVariable('Path', "$bin;$usuario", 'User')
    Write-Host "Adicionado ao PATH do usuário: $bin"
  }
  $env:Path = "$bin;$env:Path"
}

# --- Android ---------------------------------------------------------------
$sdk = @($env:ANDROID_HOME, (Join-Path $env:LOCALAPPDATA 'Android\Sdk')) |
  Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if (-not $sdk) {
  Install-ComWinget 'Google.AndroidStudio' $null
  Write-Warning 'Abra o Android Studio uma vez, conclua o assistente (baixa o SDK) e rode este script de novo.'
  exit 1
}
if (-not (Test-Path (Join-Path $sdk 'cmdline-tools\*\bin\sdkmanager.bat'))) {
  Write-Warning ("Faltam as Command-line Tools em $sdk; sem elas não dá para aceitar as licenças. " +
    'No Android Studio, abra SDK Manager > SDK Tools, marque "Android SDK Command-line Tools (latest)", ' +
    'clique em Apply e rode este script de novo.')
} elseif ([Console]::IsInputRedirected) {
  Write-Warning 'Terminal não interativo. Para aceitar as licenças do Android, rode: flutter doctor --android-licenses'
} else {
  Write-Host 'Leia e aceite as licenças do Android SDK, se forem exibidas:'
  & $flutter doctor --android-licenses
}

# --- Dependências do jogo --------------------------------------------------
Push-Location $Raiz
try {
  & $flutter pub get

  # --- Claude Code: MCP e skills -------------------------------------------
  if (Test-Comando claude) {
    claude plugin marketplace add flutter/agent-plugins --scope project
    claude plugin install dart-flutter@dart-flutter --scope project
  } else {
    Write-Warning 'Claude Code não encontrado. Instale-o (https://claude.com/claude-code) e rode o script de novo.'
  }

  if ($ComBlender) {
    Install-ComWinget 'BlenderFoundation.Blender' $null
    # Um Blender recém-instalado ainda não criou a pasta de add-ons.
    $blender = Get-ChildItem "$env:ProgramFiles\Blender Foundation\Blender *\blender.exe" |
      Sort-Object { [version]($_.Directory.Name -replace '^Blender ') } | Select-Object -Last 1
    if (-not $blender) { throw 'Blender não encontrado após a instalação.' }
    $versao = $blender.Directory.Name -replace '^Blender '
    $env:BLENDERMCP_ADDONS_DIR = Join-Path $env:APPDATA "Blender Foundation\Blender\$versao\scripts\addons"
    New-Item -ItemType Directory -Force $env:BLENDERMCP_ADDONS_DIR | Out-Null
    uvx 'mcp-for-blender==2.7.1' install-addon
  }

  & $flutter doctor
} finally {
  Pop-Location
}

if (-not (Test-Comando docker)) {
  Write-Warning 'Docker não encontrado. Só é preciso para tools\qualidade.ps1 -Sonar (Docker Desktop).'
}

# Em terminais novos o PATH da máquina vem antes do PATH do usuário.
$pastaFlutter = Split-Path $flutter -Parent
foreach ($entrada in [Environment]::GetEnvironmentVariable('Path', 'Machine') -split ';') {
  $pasta = $entrada.Trim().Trim('"').TrimEnd('\')
  if ($pasta -and $pasta -ne $pastaFlutter -and (Test-Path -LiteralPath "$pasta\flutter.bat")) {
    Write-Warning ("O PATH da máquina tem outro Flutter ($pasta), que terá prioridade sobre $pastaFlutter. " +
      'Remova essa entrada em "Editar as variáveis de ambiente do sistema" (exige administrador).')
  }
}

Write-Host ''
Write-Host 'Pronto. Abra um terminal novo (para o PATH valer) e siga o CONTRIBUTING.md.'
