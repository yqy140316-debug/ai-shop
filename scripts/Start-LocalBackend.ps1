$ErrorActionPreference='Stop'
$projectRoot=Split-Path -Parent $PSScriptRoot
$runtimeDir=Join-Path $projectRoot '.local/server'
$redisData=Join-Path $projectRoot '.local/redis'
$backend=Join-Path $projectRoot '.tools/backend/dujiao.exe'
$redis=Join-Path $projectRoot '.tools/redis/Redis-8.12.2-Windows-x64-msys2/redis-server.exe'
foreach($binary in @($backend,$redis)){if(!(Test-Path -LiteralPath $binary)){throw "Local runtime missing: $binary"}}
New-Item -ItemType Directory -Force -Path $runtimeDir,$redisData | Out-Null
$configPath=Join-Path $runtimeDir 'config.yml'
function New-LocalSecret {
 $buffer=New-Object byte[] 32
 $rng=[Security.Cryptography.RandomNumberGenerator]::Create()
 try {$rng.GetBytes($buffer)} finally {$rng.Dispose()}
 return ([BitConverter]::ToString($buffer)).Replace('-','').ToLowerInvariant()
}
if(!(Test-Path -LiteralPath $configPath)){
 $config=@{app=@{secret_key=(New-LocalSecret)};jwt=@{secret=(New-LocalSecret);expire_hours=24};user_jwt=@{secret=(New-LocalSecret);expire_hours=24};server=@{host='127.0.0.1';port=8080;mode='release'};database=@{driver='sqlite';dsn=(Join-Path $runtimeDir 'shop.db').Replace('\','/')};bootstrap=@{default_admin_username='owner';default_admin_password=('Local-'+(New-LocalSecret)+'A9')};redis=@{enabled=$true;host='127.0.0.1';port=16389;db=0};queue=@{enabled=$true;host='127.0.0.1';port=16389;db=1;concurrency=5;queues=@{default=5;critical=5}}}
 [IO.File]::WriteAllText($configPath,($config|ConvertTo-Json -Depth 8),[Text.UTF8Encoding]::new($false))
}
function Test-LocalPort([int]$port){
 $client=New-Object Net.Sockets.TcpClient
 try {$task=$client.ConnectAsync('127.0.0.1',$port);return ($task.Wait(500) -and $client.Connected)}catch{return $false}finally{$client.Dispose()}
}
if(!(Test-LocalPort 16389)){
 Start-Process -FilePath $redis -ArgumentList '--bind','127.0.0.1','--port','16389','--appendonly','yes' -WorkingDirectory $redisData -WindowStyle Hidden -RedirectStandardOutput (Join-Path $redisData 'stdout.log') -RedirectStandardError (Join-Path $redisData 'stderr.log') | Out-Null
}
for($i=0;$i -lt 30 -and !(Test-LocalPort 16389);$i++){Start-Sleep -Milliseconds 200}
if(!(Test-LocalPort 16389)){throw 'Redis did not start. Check .local/redis logs.'}
if(!(Test-LocalPort 8080)){
 Start-Process -FilePath $backend -WorkingDirectory $runtimeDir -WindowStyle Hidden -RedirectStandardOutput (Join-Path $runtimeDir 'stdout.log') -RedirectStandardError (Join-Path $runtimeDir 'stderr.log') | Out-Null
}
for($i=0;$i -lt 60 -and !(Test-LocalPort 8080);$i++){Start-Sleep -Milliseconds 200}
if(!(Test-LocalPort 8080)){throw 'Backend did not start. Check .local/server logs.'}
$result=Invoke-RestMethod -Uri 'http://127.0.0.1:8080/api/v1/public/config' -TimeoutSec 10
if($result.status_code -ne 0){throw 'Backend configuration endpoint failed.'}
Write-Host 'Backend ready: http://127.0.0.1:8080 (local database; payments not configured)'
