# Funções compartilhadas por qualidade.ps1 e sonar.ps1.
# Compatível com Windows PowerShell 5.1 e PowerShell 7 (CI em Linux).

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$Raiz = Split-Path $PSScriptRoot -Parent
$Ferramentas = Join-Path $Raiz '.ferramentas'
$Relatorios = Join-Path $Raiz 'build/reports'
$NoWindows = [Environment]::OSVersion.Platform -eq 'Win32NT'
# Cobertura mínima de linhas de lib/, em %. Medida em dez/2026: 96,5% (239 testes).
# O mínimo é a medida menos 5 pontos (91,5), arredondado para baixo por ser inteiro.
# Aumente conforme as regras de jogo em Dart puro, com testes, forem criadas; não diminua.
$CoberturaMinimaPadrao = 91

function Get-Flutter {
  $comando = Get-Command flutter -ErrorAction SilentlyContinue
  if (-not $comando) { throw 'flutter não está no PATH. Rode tools\setup.ps1 e abra um terminal novo.' }
  $comando.Source
}

# Executa um programa externo sem que mensagens em stderr interrompam o script
# (comportamento do PowerShell 5.1). Confira $LASTEXITCODE depois.
function Invoke-Programa([string]$programa, [string[]]$argumentos) {
  $anterior = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try { & $programa @argumentos } finally { $ErrorActionPreference = $anterior }
}

# Baixa um arquivo de uma origem oficial e confere o SHA-256 fixado.
function Get-ArquivoVerificado([string]$url, [string]$destino, [string]$sha256) {
  if (-not (Test-Path $destino)) {
    New-Item -ItemType Directory -Force (Split-Path $destino -Parent) | Out-Null
    Write-Host "Baixando $url"
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $url -OutFile "$destino.parcial" -UseBasicParsing
    Move-Item "$destino.parcial" $destino
  }
  $obtido = (Get-FileHash $destino -Algorithm SHA256).Hash
  if ($obtido -ne $sha256) {
    Remove-Item $destino -Force
    throw "SHA-256 inesperado em $destino (obtido $obtido). Arquivo apagado; baixe de novo."
  }
}

# Baixa e extrai um .zip em .ferramentas/<nome>, uma vez só.
function Install-Zip([string]$nome, [string]$url, [string]$sha256) {
  $pasta = Join-Path $Ferramentas $nome
  if (Test-Path $pasta) { return $pasta }
  $zip = Join-Path $Ferramentas "$nome.zip"
  Get-ArquivoVerificado $url $zip $sha256
  $temporaria = "$pasta.extraindo"
  if (Test-Path $temporaria) { Remove-Item $temporaria -Recurse -Force }
  Expand-Archive -Path $zip -DestinationPath $temporaria
  Rename-Item $temporaria $nome
  Remove-Item $zip
  $pasta
}

# Roda os testes com cobertura e gera coverage/lcov.info e build/reports/tests.json.
# Um teste temporário importa todos os arquivos de lib/: sem isso, um arquivo sem
# nenhum teste ficaria fora do relatório e a porcentagem pareceria maior.
# Devolve $true se os testes passaram.
function Invoke-TestesComCobertura([string]$flutter) {
  $pacote = (Select-String -Path (Join-Path $Raiz 'pubspec.yaml') -Pattern '^name:\s*(\S+)').Matches[0].Groups[1].Value
  $lib = Join-Path $Raiz 'lib'
  $importacoes = @()
  $i = 0
  foreach ($arquivo in Get-ChildItem $lib -Recurse -Filter *.dart | Sort-Object FullName) {
    if (Select-String -Path $arquivo.FullName -Pattern '^\s*part of\b' -Quiet) { continue }
    $relativo = $arquivo.FullName.Substring($lib.Length + 1).Replace('\', '/')
    $importacoes += "// ignore: unused_import`nimport 'package:$pacote/$relativo' as i$i;"
    $i++
  }
  $gerado = Join-Path $Raiz 'test/zz_cobertura_gerado_test.dart'
  $conteudo = ($importacoes -join "`n") + "`n`nvoid main() {}`n"
  [IO.File]::WriteAllText($gerado, $conteudo)
  $lcov = Join-Path $Raiz 'coverage/lcov.info'
  if (Test-Path $lcov) { Remove-Item $lcov }
  New-Item -ItemType Directory -Force $Relatorios | Out-Null
  try {
    Invoke-Programa $flutter @('test', '--coverage', '--file-reporter=json:build/reports/tests.json') | Out-Host
    $passou = $LASTEXITCODE -eq 0
    # O arquivo temporário não pode aparecer no relatório enviado ao Sonar.
    $json = Join-Path $Relatorios 'tests.json'
    if (Test-Path $json) {
      $linhas = @(Get-Content $json -Encoding UTF8 | Where-Object { $_ -notmatch 'zz_cobertura_gerado' })
      [IO.File]::WriteAllLines($json, [string[]]$linhas)
    }
    return $passou
  } finally {
    Remove-Item $gerado
  }
}

# Porcentagem de linhas de lib/ cobertas, ou $null sem relatório.
function Get-Cobertura {
  $lcov = Join-Path $Raiz 'coverage/lcov.info'
  if (-not (Test-Path $lcov)) { return $null }
  $total = 0
  $cobertas = 0
  $emLib = $false
  foreach ($linha in Get-Content $lcov) {
    if ($linha -like 'SF:*') { $emLib = $linha.Substring(3).Replace('\', '/') -match '(^|/)lib/' }
    elseif ($emLib -and $linha -match '^DA:\d+,(\d+)') {
      $total++
      if ([long]$Matches[1] -gt 0) { $cobertas++ }
    }
  }
  if ($total -eq 0) { return $null }
  [math]::Round(100.0 * $cobertas / $total, 1)
}
