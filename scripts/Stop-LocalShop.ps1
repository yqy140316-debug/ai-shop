$ErrorActionPreference='Stop'
$projectRoot=[IO.Path]::GetFullPath((Split-Path -Parent $PSScriptRoot))
foreach($port in @(5173,8080,16389)){
 $connections=Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue
 foreach($ownerId in @($connections.OwningProcess | Select-Object -Unique)){
  if(!$ownerId){continue}
  $processInfo=Get-CimInstance Win32_Process -Filter "ProcessId=$ownerId"
  if(!$processInfo.ExecutablePath -or !$processInfo.ExecutablePath.StartsWith($projectRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw "Port $port belongs to another application; no action taken."}
  if($port -eq 16389){& (Join-Path $projectRoot '.tools/redis/Redis-8.12.2-Windows-x64-msys2/redis-cli.exe') -p 16389 SHUTDOWN SAVE}
  else{Stop-Process -Id $ownerId}
 }
}
Write-Host 'Local shop stopped. Database and Redis data retained.'
