<#
.SYNOPSIS
  Recria os modelos 3D provisórios de assets/modelos/ com o Blender, sem MCP.

.DESCRIPTION
  Procura o Blender em $env:BLENDER, no PATH e em "Program Files\Blender
  Foundation" (versão mais nova). Sai com código diferente de zero se o Blender
  não for achado ou se algum script Python falhar. A saída é determinística.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File tools\blender\gerar.ps1
  powershell -ExecutionPolicy Bypass -File tools\blender\gerar.ps1 -Previas C:\tmp\previas
#>
param(
  # Pasta, fora do repositório, onde renderizar imagens de conferência.
  [string]$Previas = ''
)

$ErrorActionPreference = 'Stop'

function Find-Blender {
  if ($env:BLENDER -and (Test-Path $env:BLENDER)) { return $env:BLENDER }
  $comando = Get-Command blender -ErrorAction SilentlyContinue
  if ($comando) { return $comando.Source }
  if ($env:ProgramFiles) {
    $base = Join-Path $env:ProgramFiles 'Blender Foundation'
    $achado = Get-ChildItem -Path $base -Filter 'Blender *' -Directory -ErrorAction SilentlyContinue |
      Sort-Object { [version]($_.Name -replace '[^0-9.]', '') } -Descending |
      ForEach-Object { Join-Path $_.FullName 'blender.exe' } |
      Where-Object { Test-Path $_ } |
      Select-Object -First 1
    if ($achado) { return $achado }
  }
  throw 'Blender não encontrado. Instale (tools\setup.ps1 -ComBlender) ou defina $env:BLENDER.'
}

$blender = Find-Blender
$extras = @()
if ($Previas) {
  $pasta = New-Item -ItemType Directory -Force -Path $Previas
  $extras = @('--', $pasta.FullName)
}

foreach ($script in 'personagens.py', 'academia.py') {
  # O Blender escreve avisos em stderr; o que vale é o código de saída.
  $ErrorActionPreference = 'Continue'
  & $blender --background --factory-startup --python-exit-code 1 `
    --python (Join-Path $PSScriptRoot $script) @extras
  $codigo = $LASTEXITCODE
  $ErrorActionPreference = 'Stop'
  if ($codigo -ne 0) {
    Write-Host "Falha em $script (código $codigo)." -ForegroundColor Red
    exit 1
  }
}
Write-Host 'Modelos gerados em assets\modelos.'
