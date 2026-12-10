$ErrorActionPreference='Stop'
$projectRoot=Split-Path -Parent $PSScriptRoot
& (Join-Path $PSScriptRoot 'Start-LocalBackend.ps1')
$frontend=Join-Path $projectRoot 'vendor/dujiao-next/frontend/user'
$bundledNode=Join-Path $projectRoot '.tools/node-v24.23.0-win-x64/node.exe'
$nodeBinary=if(Test-Path $bundledNode){$bundledNode}else{(Get-Command node -ErrorAction Stop).Source}
if(!(Test-Path (Join-Path $frontend 'node_modules/vite/bin/vite.js'))){throw 'Install dependencies first: cd vendor/dujiao-next/frontend/user; pnpm install --frozen-lockfile'}
$frontendLogs=Join-Path $projectRoot '.local/frontend'
New-Item -ItemType Directory -Force $frontendLogs | Out-Null
$running=Get-NetTCPConnection -LocalPort 5173 -State Listen -ErrorAction SilentlyContinue
if(!$running){
 Start-Process -FilePath $nodeBinary -ArgumentList 'node_modules/vite/bin/vite.js','--config','vite.preview.config.ts','--host','127.0.0.1' -WorkingDirectory $frontend -WindowStyle Hidden -RedirectStandardOutput (Join-Path $frontendLogs 'stdout.log') -RedirectStandardError (Join-Path $frontendLogs 'stderr.log') | Out-Null
}
$ready=$false
for($i=0;$i -lt 40;$i++){
 try {$response=Invoke-WebRequest 'http://127.0.0.1:5173/preview.html' -UseBasicParsing -TimeoutSec 2;if($response.Content.Contains('/src/preview/main.ts')){$ready=$true;break}}catch{}
 Start-Sleep -Milliseconds 250
}
if(!$ready){throw 'Frontend did not become ready. Check .local/frontend logs or whether port 5173 is occupied.'}
Write-Host 'Local shop is running in background: http://127.0.0.1:5173/preview.html#/products'
Write-Host 'Stop it with scripts/Stop-LocalShop.ps1. Runtime data is retained.'
