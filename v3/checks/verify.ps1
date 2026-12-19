param([string[]]$Cases=@("startup","walk","loop","circuit","east"),[string]$Game="")
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
if(!$Game){$Game=Join-Path $root "肌肉战争3.exe"}
foreach($id in $Cases){
    $log=Join-Path $PSScriptRoot "$id.log"
    $folder=Join-Path $root "shots\$id"
    New-Item -ItemType Directory -Force $folder | Out-Null
    $params=@("--log-file","`"$log`"","--fixed-fps","30")
    if($id -in "startup","unpack"){$params+=@("--quit-after","88")}
    else{$params+=@("--quit-after","6900","--","--qa","`"$folder`"",$id)}
    $proc=Start-Process -FilePath $Game -WorkingDirectory (Split-Path -Parent $Game) -ArgumentList $params -WindowStyle Hidden -Wait -PassThru
    $data=Get-Content -LiteralPath $log -Raw
    $pass=@{startup='BREAKER_READY';unpack='BREAKER_READY';loop='LOOP_PASS';walk='WALK_PASS';circuit='CIRCUIT_PASS';east='PERK_PASS'}
    Write-Output "$id exit $($proc.ExitCode)"
    Get-Content -LiteralPath $log | Select-String 'PASS|ERROR|FAIL|WARNING|READY|RETRAIN|DELIVERY' | ForEach-Object {$_.Line.Substring(0,[Math]::Min(88,$_.Line.Length))}
    if($proc.ExitCode -ne 0 -or $data -match "ERROR|QA_FAIL" -or $data -notmatch $pass[$id]){
        Write-Output "UNCONFIRMED $id"
        $bad=$true
    }
    if($id -eq 'east' -and ($data -notmatch 'MOON_PASS' -or $data -notmatch 'RESTORE_PASS')){$bad=$true}
    if($id -eq 'circuit' -and ([regex]::Matches($data,'MOVE_PASS')).Count -ne 11){$bad=$true}
}
if($bad){throw 'One or more checks failed'}
