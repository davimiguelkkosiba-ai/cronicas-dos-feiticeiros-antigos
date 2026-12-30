<#
.SYNOPSIS
  Portões de qualidade: formatação, análise estática, testes com cobertura e
  código duplicado (PMD CPD). Sai com código diferente de zero se algum falhar.
  Não reescreve nenhum arquivo do projeto.

.DESCRIPTION
  A cobertura mínima padrão está em tools/comum.ps1 ($CoberturaMinimaPadrao).
  O código de renderização precisa de GPU e não é exercitado nos testes de PC.
  O PMD não tem regras para Dart: só o detector de duplicação (CPD) é usado.
  Na primeira execução o PMD é baixado para .ferramentas/ (precisa de Java).

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File tools\qualidade.ps1
  powershell -ExecutionPolicy Bypass -File tools\qualidade.ps1 -Sonar
#>
param(
  # Cobertura mínima de linhas de lib/, em %. 0 usa o padrão do projeto.
  [ValidateRange(0, 100)][int]$MinimoCobertura = 0,
  # Tamanho mínimo, em tokens, de um trecho duplicado.
  [int]$MinimoTokensDuplicados = 100,
  # Também roda a análise do SonarQube (tools/sonar.ps1, precisa de Docker).
  [switch]$Sonar
)

. (Join-Path $PSScriptRoot 'comum.ps1')
if ($MinimoCobertura -eq 0) { $MinimoCobertura = $CoberturaMinimaPadrao }
$falhas = @()

function Write-Etapa($nome) { Write-Host "`n=== $nome ===" }

Push-Location $Raiz
try {
  $flutter = Get-Flutter
  $dart = Join-Path (Split-Path $flutter -Parent) $(if ($NoWindows) { 'dart.bat' } else { 'dart' })

  Write-Etapa 'Dependências'
  Invoke-Programa $flutter @('pub', 'get')
  if ($LASTEXITCODE -ne 0) { throw 'flutter pub get falhou.' }

  Write-Etapa 'Formatação'
  Invoke-Programa $dart @('format', '--output=none', '--set-exit-if-changed', 'lib', 'test', 'hook')
  if ($LASTEXITCODE -ne 0) { $falhas += 'formatação (rode: dart format lib test hook)' }

  Write-Etapa 'Análise estática'
  Invoke-Programa $flutter @('analyze')
  if ($LASTEXITCODE -ne 0) { $falhas += 'análise estática' }

  Write-Etapa 'Testes com cobertura'
  if (-not (Invoke-TestesComCobertura $flutter)) { $falhas += 'testes' }
  $cobertura = Get-Cobertura
  if ($null -eq $cobertura) {
    $falhas += 'cobertura (relatório não foi gerado)'
  } else {
    Write-Host "Cobertura de linhas em lib/: $cobertura% (mínimo $MinimoCobertura%)"
    if ($cobertura -lt $MinimoCobertura) { $falhas += "cobertura $cobertura% abaixo de $MinimoCobertura%" }
  }

  Write-Etapa 'Código duplicado (PMD CPD)'
  if (-not (Get-Command java -ErrorAction SilentlyContinue)) { throw 'Java não encontrado (necessário para o PMD).' }
  $pmd = Install-Zip 'pmd-7.31.0' `
    'https://github.com/pmd/pmd/releases/download/pmd_releases/7.31.0/pmd-dist-7.31.0-bin.zip' `
    'bbffa3d79e76af8079b2c879ef47d1dff083f42b15384d08b54b15263c077925'
  $bin = Join-Path $pmd 'pmd-bin-7.31.0/bin'
  $argumentos = @('cpd', '--language', 'dart', '--minimum-tokens', "$MinimoTokensDuplicados", '--dir', 'lib', '--dir', 'test')
  if ($NoWindows) { Invoke-Programa (Join-Path $bin 'pmd.bat') $argumentos }
  else { Invoke-Programa 'bash' (@((Join-Path $bin 'pmd')) + $argumentos) }
  if ($LASTEXITCODE -ne 0) { $falhas += "código duplicado (CPD saiu com $LASTEXITCODE)" }
  else { Write-Host 'Nenhuma duplicação encontrada.' }

  if ($Sonar) {
    Write-Etapa 'SonarQube'
    & (Join-Path $PSScriptRoot 'sonar.ps1') -MinimoCobertura $MinimoCobertura
    if ($LASTEXITCODE -ne 0) { $falhas += 'SonarQube' }
  }
} finally {
  Pop-Location
}

Write-Host ''
if ($falhas) {
  Write-Host "REPROVADO: $($falhas -join '; ')" -ForegroundColor Red
  exit 1
}
Write-Host 'APROVADO: todos os portões passaram.' -ForegroundColor Green
exit 0
