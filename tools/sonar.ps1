<#
.SYNOPSIS
  Análise do projeto em um SonarQube local e próprio (docker-compose.sonar.yml,
  http://127.0.0.1:9010). Sai com código diferente de zero se o Quality Gate
  reprovar.

.DESCRIPTION
  Na primeira execução baixa o plugin sonar-flutter e o sonar-scanner para
  .ferramentas/, troca a senha padrão do administrador por uma aleatória e cria
  um token. Os dois ficam só em .sonar-local.json (fora do Git). As variáveis
  SONAR_TOKEN e SONAR_HOST_URL do computador são ignoradas.
  Para recomeçar do zero (apaga o histórico só deste projeto):
    docker compose -f docker-compose.sonar.yml down -v
  e apague .sonar-local.json.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File tools\sonar.ps1 -Parar
#>
param(
  [ValidateRange(0, 100)][int]$MinimoCobertura = 0,
  # Para o servidor ao terminar (por padrão ele fica ligado para consulta).
  [switch]$Parar
)

. (Join-Path $PSScriptRoot 'comum.ps1')
if ($MinimoCobertura -eq 0) { $MinimoCobertura = $CoberturaMinimaPadrao }

$Url = 'http://127.0.0.1:9010'
$Projeto = 'cronicas-dos-feiticeiros'
$Gate = 'Cronicas'
$ArquivoLocal = Join-Path $Raiz '.sonar-local.json'
$Compose = Join-Path $Raiz 'docker-compose.sonar.yml'

function Get-Cabecalho($senha) {
  @{ Authorization = 'Basic ' + [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes("admin:$senha")) }
}

function Invoke-Sonar($metodo, $caminho, $senha, $corpo) {
  $parametros = @{ Method = $metodo; Uri = "$Url/$caminho"; Headers = (Get-Cabecalho $senha); UseBasicParsing = $true }
  if ($corpo) { $parametros.Body = $corpo }
  Invoke-RestMethod @parametros
}

# Senha que atende à política do SonarQube (maiúscula, minúscula, número e símbolo).
function New-Senha {
  $bytes = New-Object byte[] 24
  $gerador = [Security.Cryptography.RandomNumberGenerator]::Create()
  $gerador.GetBytes($bytes)
  $gerador.Dispose()
  'Aa1!' + ([Convert]::ToBase64String($bytes) -replace '\+', '-' -replace '/', '_')
}

function Save-Local($dados) { [IO.File]::WriteAllText($ArquivoLocal, ($dados | ConvertTo-Json)) }

# Senha e token deste servidor local; cria na primeira execução.
function Get-Credenciais {
  if (Test-Path $ArquivoLocal) {
    $local = Get-Content $ArquivoLocal -Raw | ConvertFrom-Json
  } else {
    $local = [pscustomobject]@{ senha = (New-Senha); token = '' }
    Save-Local $local
  }
  $valida = (Invoke-Sonar Get 'api/authentication/validate' $local.senha).valid
  if (-not $valida) {
    try {
      Invoke-Sonar Post 'api/users/change_password' 'admin' @{ login = 'admin'; previousPassword = 'admin'; password = $local.senha } | Out-Null
      Write-Host 'Senha padrão do administrador trocada.'
    } catch {
      throw "A senha em .sonar-local.json não abre este servidor. Recomece: docker compose -f docker-compose.sonar.yml down -v e apague .sonar-local.json. ($_)"
    }
  }
  $tokenValido = $false
  if ($local.token) {
    $cabecalho = @{ Authorization = 'Bearer ' + $local.token }
    $tokenValido = (Invoke-RestMethod -Uri "$Url/api/authentication/validate" -Headers $cabecalho -UseBasicParsing).valid
  }
  if (-not $tokenValido) {
    $nome = 'scanner-' + (Get-Date -Format 'yyyyMMddHHmmss')
    $local.token = (Invoke-Sonar Post 'api/user_tokens/generate' $local.senha @{ name = $nome; type = 'GLOBAL_ANALYSIS_TOKEN' }).token
    Save-Local $local
  }
  $local
}

# O gate padrão ("Sonar way") só avalia código novo e não reprova a primeira
# análise de um servidor recém-criado. Este avalia o código inteiro.
function Set-QualityGate($senha) {
  $existe = (Invoke-Sonar Get 'api/qualitygates/list' $senha).qualitygates | Where-Object { $_.name -eq $Gate }
  if (-not $existe) { Invoke-Sonar Post 'api/qualitygates/create' $senha @{ name = $Gate } | Out-Null }
  $atuais = (Invoke-Sonar Get "api/qualitygates/show?name=$Gate" $senha).conditions
  $condicoes = @(
    @('violations', 'GT', '0'),
    @('security_hotspots_reviewed', 'LT', '100'),
    @('coverage', 'LT', "$MinimoCobertura"),
    @('duplicated_lines_density', 'GT', '3'),
    @('test_failures', 'GT', '0'),
    @('test_errors', 'GT', '0')
  )
  foreach ($c in $condicoes) {
    $corpo = @{ metric = $c[0]; op = $c[1]; error = $c[2] }
    $atual = $atuais | Where-Object { $_.metric -eq $c[0] }
    if ($atual) {
      $corpo.id = $atual.id
      Invoke-Sonar Post 'api/qualitygates/update_condition' $senha $corpo | Out-Null
    } else {
      $corpo.gateName = $Gate
      Invoke-Sonar Post 'api/qualitygates/create_condition' $senha $corpo | Out-Null
    }
  }
  # O SonarQube cria condições próprias em gates novos (ex.: 80% de cobertura em
  # código novo, inalcançável no código de renderização). Valem só as acima.
  $desejadas = $condicoes | ForEach-Object { $_[0] }
  foreach ($atual in $atuais) { if ($desejadas -notcontains $atual.metric) { $extra = $atual.id; Invoke-Sonar Post 'api/qualitygates/delete_condition' $senha @{ id = $extra } | Out-Null } }
  Invoke-Sonar Post 'api/qualitygates/set_as_default' $senha @{ name = $Gate } | Out-Null
}

$codigo = 1
$iniciado = $false
Push-Location $Raiz
try {
  if (-not (Get-Command docker -ErrorAction SilentlyContinue)) { throw 'Docker não encontrado.' }
  if (-not $NoWindows) { throw 'sonar.ps1 só foi preparado para Windows (o CI não roda o Sonar).' }
  $flutter = Get-Flutter
  $dart = Join-Path (Split-Path $flutter -Parent) 'dart.bat'

  Get-ArquivoVerificado `
    'https://github.com/insideapp-fr/sonar-flutter/releases/download/0.7.0/sonar-flutter-plugin-0.7.0.jar' `
    (Join-Path $Ferramentas 'sonar-plugins/sonar-flutter-plugin-0.7.0.jar') `
    '1508b1faa0de0e82a178f95cf1d2335392c3afc0d558369e390ed0e206a37f0c'
  # Scanner próprio: não herda a configuração global de outros projetos.
  $scanner = Install-Zip 'sonar-scanner-6.2.1.4610' `
    'https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-6.2.1.4610-windows-x64.zip' `
    'b7de8d75c43093e0353e6a3147c3720cafac1c38da96bc61123657197086a1c9'
  $scanner = Join-Path $scanner 'sonar-scanner-6.2.1.4610-windows-x64/bin/sonar-scanner.bat'

  Write-Host 'Iniciando o SonarQube do projeto...'
  Invoke-Programa 'docker' @('compose', '-f', $Compose, 'up', '-d')
  if ($LASTEXITCODE -ne 0) { throw 'docker compose up falhou (o Docker está aberto? a porta 9010 está livre?).' }
  $iniciado = $true
  $limite = (Get-Date).AddMinutes(8)
  while ($true) {
    $estado = $null
    try { $estado = (Invoke-RestMethod -Uri "$Url/api/system/status" -UseBasicParsing -TimeoutSec 10).status } catch {}
    if ($estado -eq 'UP') { break }
    if ((Get-Date) -gt $limite) { throw "O SonarQube não ficou pronto (estado: $estado). Veja: docker logs cronicas-sonarqube" }
    Start-Sleep -Seconds 5
  }
  $local = Get-Credenciais
  Set-QualityGate $local.senha

  Write-Host 'Gerando relatórios (testes, cobertura e análise do Dart)...'
  Invoke-Programa $flutter @('pub', 'get')
  if ($LASTEXITCODE -ne 0) { throw 'flutter pub get falhou.' }
  # Testes com falha ainda são enviados: o Quality Gate os reprova.
  $testesOk = Invoke-TestesComCobertura $flutter
  # O plugin recebe o relatório pronto (modo MANUAL): assim não precisa achar o
  # Dart nem substitui o analysis_options.yaml do projeto.
  $analise = @(Invoke-Programa $dart @('analyze', '--format=machine'))
  $saidaAnalise = $LASTEXITCODE
  if ($saidaAnalise -ne 0 -and -not ($analise -match '^\w+\|')) { throw "dart analyze falhou ($saidaAnalise)." }
  [IO.File]::WriteAllLines((Join-Path $Relatorios 'dart-analyze.txt'), [string[]]$analise)

  $antes = @{}
  foreach ($nome in 'SONAR_TOKEN', 'SONAR_HOST_URL', 'SONAR_USER_HOME', 'SONAR_SCANNER_OPTS', 'SONARQUBE_SCANNER_PARAMS', 'SONAR_SCANNER_JSON_PARAMS') {
    $antes[$nome] = [Environment]::GetEnvironmentVariable($nome)
    [Environment]::SetEnvironmentVariable($nome, $null)
  }
  try {
    $env:SONAR_TOKEN = $local.token
    $env:SONAR_USER_HOME = Join-Path $Ferramentas 'sonar-cache'
    Invoke-Programa $scanner @("-Dsonar.host.url=$Url")
    $codigo = $LASTEXITCODE
  } finally {
    foreach ($nome in $antes.Keys) { [Environment]::SetEnvironmentVariable($nome, $antes[$nome]) }
  }

  try {
    $resultado = (Invoke-Sonar Get "api/qualitygates/project_status?projectKey=$Projeto" $local.senha).projectStatus
    Write-Host "`nQuality Gate: $($resultado.status)"
    foreach ($c in $resultado.conditions) {
      Write-Host ("  {0,-28} {1,-6} valor={2} limite={3}" -f $c.metricKey, $c.status, $c.actualValue, $c.errorThreshold)
    }
    $problemas = (Invoke-Sonar Get "api/issues/search?componentKeys=$Projeto&resolved=false&ps=100" $local.senha)
    Write-Host "Apontamentos abertos: $($problemas.total)"
    foreach ($p in $problemas.issues) { Write-Host "  [$($p.severity)] $($p.component):$($p.line) $($p.rule) - $($p.message)" }
    Write-Host "Painel: $Url/dashboard?id=$Projeto (usuário admin, senha em .sonar-local.json)"
  } catch {
    Write-Warning "Não foi possível ler o resultado: $_"
  }
  if ($codigo -eq 0 -and -not $testesOk) { $codigo = 1 }
} catch {
  Write-Host "Falha na análise do Sonar: $_" -ForegroundColor Red
  $codigo = 1
} finally {
  if ($Parar -and $iniciado) { Invoke-Programa 'docker' @('compose', '-f', $Compose, 'stop') }
  Pop-Location
}
exit $codigo
