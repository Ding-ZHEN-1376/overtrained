param([string[]]$Cases=@("startup","direct","flow","seats","circuit","tour","story","work"),[string]$Game="")
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
if(!$Game){$Game=Join-Path $root "我好像练过头了.exe"}
$expected=@{startup="BREAKER_READY";flow="FLOW_PASS";seats="SEATS_PASS";direct="DIRECT_PASS";circuit="CIRCUIT_PASS";tour="TOUR_PASS";story="PERK_PASS";work="WORK_PASS";unpack="BREAKER_READY"}
function Start-BayRun($id){
    $log=Join-Path $PSScriptRoot "$id.log"
    $folder=Join-Path $root "shots\$id"
    New-Item -ItemType Directory -Force $folder | Out-Null
    $params=@("--log-file",('"'+$log+'"'),"--fixed-fps","30")
    if($id -in "startup","unpack"){$params+=@("--quit-after","100")}
    else{$params+=@("--quit-after","12500","--","--qa",('"'+$folder+'"'),$id)}
    $proc=Start-Process -FilePath $Game -WorkingDirectory (Split-Path -Parent $Game) -ArgumentList $params -WindowStyle Hidden -PassThru
    return @{name=$id;log=$log;process=$proc}
}
$bad=$false
# Warm the shader cache once before starting two processes on fresh installations.
$batch=1
for($index=0;$index -lt $Cases.Count;$index+=$batch){
    $batch=if($index -eq 0){1}else{2}
    $runs=@()
    foreach($id in $Cases[$index..([Math]::Min($Cases.Count-1,$index+$batch-1))]){$runs+=(Start-BayRun $id)}
    foreach($run in $runs){
        $run.process.WaitForExit()
        $id=$run.name
        $data=Get-Content -LiteralPath $run.log -Raw
        Write-Output "$id exit $($run.process.ExitCode)"
        Get-Content -LiteralPath $run.log | Select-String 'PASS|ERROR|FAIL|WARNING|READY|PAID|OBJECTS' | ForEach-Object {$_.Line.Substring(0,[Math]::Min(126,$_.Line.Length))}
        $failed=($run.process.ExitCode -ne 0 -or $data -match "ERROR|QA_FAIL" -or $data -notmatch $expected[$id])
        if($id -eq 'flow' -and ([regex]::Matches($data,'WEIGHT_PASS')).Count -lt 5){$failed=$true}
        if($id -eq 'story' -and ($data -notmatch 'MOON_PASS' -or $data -notmatch 'RESTORE_PASS')){$failed=$true}
        if($id -eq 'circuit' -and ([regex]::Matches($data,'MOVE_PASS')).Count -ne 15){$failed=$true}
        if($id -eq 'work' -and ([regex]::Matches($data,'PAID ')).Count -ne 5){$failed=$true}
        if($id -eq 'tour' -and ([regex]::Matches($data,'LIFT_PASS')).Count -ne 8){$failed=$true}
        if($failed){Write-Output "UNCONFIRMED $id"; $bad=$true}
    }
}
if($bad){throw 'One or more checks failed'}
