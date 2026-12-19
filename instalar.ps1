# Instala o SEEK.srch demo no MetaTrader 5 do Windows e, se a pessoa aceitar, liga a busca de novidades uma vez por dia.
# Uso, no PowerShell: irm https://edersonmath7-create.github.io/seek-srch-demo/instalar.ps1 | iex
$raiz = Join-Path $env:LOCALAPPDATA 'SEEK'
$tarefa = 'SEEK atualiza'
New-Item -ItemType Directory -Force $raiz | Out-Null
$script = Join-Path $raiz 'atualizar.ps1'
@'
# Troca o SEEK.srch-demo.ex5 quando sai uma nova no site. Baixa somente esse arquivo e confere o SHA-256 antes de trocar.
# Parar: Unregister-ScheduledTask -TaskName 'SEEK atualiza' -Confirm:$false
param([switch]$Instalar)
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
$base = 'https://edersonmath7-create.github.io/seek-srch-demo'
$nome = 'SEEK.srch-demo.ex5'
$log = Join-Path $PSScriptRoot 'atualiza.log'
function Anota($m) { Add-Content -Path $log -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm') + ' ' + $m) -Encoding UTF8; if ($Instalar) { Write-Host $m } }
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$tmp = Join-Path $PSScriptRoot 'baixado.tmp'
try {
  Invoke-WebRequest -UseBasicParsing "$base/versao.txt" -OutFile $tmp -TimeoutSec 60
  $v, $sha = ([IO.File]::ReadAllText($tmp).Trim()) -split '\s+'
  if ($v -notmatch '^\d+\.\d+$' -or $sha -notmatch '^[0-9a-fA-F]{64}$') { throw 'versao.txt fora do formato' }
  $pastas = @()
  $t = Join-Path $env:APPDATA 'MetaQuotes\Terminal'
  if (Test-Path $t) { $pastas += Get-ChildItem $t -Directory | ForEach-Object { Join-Path $_.FullName 'MQL5\Indicators' } }
  foreach ($p in @($env:ProgramFiles, ${env:ProgramFiles(x86)}, 'C:\')) {
    if ($p -and (Test-Path $p)) { $pastas += Get-ChildItem $p -Directory -ErrorAction SilentlyContinue | ForEach-Object { Join-Path $_.FullName 'MQL5\Indicators' } }
  }
  $pastas = @($pastas | Select-Object -Unique | Where-Object { Test-Path $_ -ErrorAction SilentlyContinue })
  # Na rotina do dia, mexe somente onde o SEEK existe: quem apagou continua sem ele.
  if (-not $Instalar) { $pastas = @($pastas | Where-Object { Test-Path (Join-Path $_ $nome) }) }
  if ($pastas.Count -eq 0) { Anota 'MetaTrader 5 com SEEK ausente. Instale o MT5, abra uma vez, feche e rode de novo.'; exit 2 }
  $velhas = @($pastas | Where-Object { $f = Join-Path $_ $nome; -not (Test-Path $f) -or (Get-FileHash $f -Algorithm SHA256).Hash -ne $sha })
  if ($velhas.Count -gt 0) {
    Invoke-WebRequest -UseBasicParsing "$base/$nome" -OutFile $tmp -TimeoutSec 180
    if ((Get-FileHash $tmp -Algorithm SHA256).Hash -ne $sha) { throw 'arquivo baixado com SHA-256 diferente: nada foi trocado' }
    $falhas = 0
    foreach ($d in $velhas) {
      try { Copy-Item $tmp (Join-Path $d $nome) -Force; Anota "SEEK $v em: $d" } catch { $falhas++; Anota "falhou em: $d ($($_.Exception.Message))" }
    }
    if ($falhas -eq $velhas.Count) { exit 1 }
  } elseif ($Instalar) { Anota "SEEK $v em dia." }
  exit 0
} catch { Anota "erro: $($_.Exception.Message)"; exit 1 }
finally { Remove-Item $tmp -Force -ErrorAction SilentlyContinue }
'@ | Set-Content -Path $script -Encoding UTF8
$ps = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
& $ps -NoProfile -ExecutionPolicy Bypass -File $script -Instalar
if ($LASTEXITCODE -eq 0) {
  $r = Read-Host 'Quer que o SEEK se atualize sozinho, uma vez por dia? (S/N)'
  if ($r -match '^\s*[sS]') {
    $a = New-ScheduledTaskAction -Execute $ps -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$script`""
    $g = New-ScheduledTaskTrigger -Daily -At '12:00' -RandomDelay (New-TimeSpan -Minutes 30)
    $c = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 15)
    try {
      Register-ScheduledTask -TaskName $tarefa -Action $a -Trigger $g -Settings $c -Force -ErrorAction Stop | Out-Null
      Write-Host "Ligado. Para parar: Unregister-ScheduledTask -TaskName '$tarefa' -Confirm:`$false"
    } catch { Write-Host "O Windows recusou a tarefa: $($_.Exception.Message)" }
  }
  Write-Host 'PRONTO. Feche o MetaTrader 5, abra de novo e procure o SEEK em Navegador > Indicadores.'
}
