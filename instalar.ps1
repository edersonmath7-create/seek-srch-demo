# Instala o SEEK.srch demo no MetaTrader 5 do Windows: acha toda pasta MQL5\Indicators (instalacao normal e portatil) e copia o arquivo.
# Uso, no PowerShell: irm https://edersonmath7-create.github.io/seek-srch-demo/instalar.ps1 | iex
$u = 'https://edersonmath7-create.github.io/seek-srch-demo/SEEK.srch-demo.ex5'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$pastas = @()
$t = Join-Path $env:APPDATA 'MetaQuotes\Terminal'
if (Test-Path $t) { $pastas += Get-ChildItem $t -Directory | ForEach-Object { Join-Path $_.FullName 'MQL5\Indicators' } | Where-Object { Test-Path $_ } }
foreach ($p in @($env:ProgramFiles, ${env:ProgramFiles(x86)}, 'C:\')) {
  if ($p -and (Test-Path $p)) { $pastas += Get-ChildItem $p -Directory -ErrorAction SilentlyContinue | ForEach-Object { Join-Path $_.FullName 'MQL5\Indicators' } | Where-Object { Test-Path $_ } }
}
$n = 0
foreach ($d in ($pastas | Select-Object -Unique)) {
  try { Invoke-WebRequest -UseBasicParsing $u -OutFile (Join-Path $d 'SEEK.srch-demo.ex5'); $n++; Write-Host "SEEK instalado em: $d" } catch { }
}
Write-Host ''
if ($n -gt 0) { Write-Host 'PRONTO. Feche o MetaTrader 5, abra de novo e procure o SEEK em Navegador > Indicadores.' }
else { Write-Host 'Nao achei o MetaTrader 5. Instale (https://download.mql5.com/cdn/web/metaquotes.software.corp/mt5/mt5setup.exe), abra uma vez, feche e rode de novo.' }
