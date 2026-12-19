param([string[]]$Cases=@("startup","weights","survey","direct","east","west","stride"),[string]$Game="")
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
if(!$Game){$Game=Join-Path $root "肌肉战争2.exe"}
foreach($id in $Cases){
    $log=Join-Path $PSScriptRoot "$id.log"
    $folder=Join-Path $root "shots\$id"
    New-Item -ItemType Directory -Force $folder | Out-Null
    $params=@("--log-file","`"$log`"","--fixed-fps","30")
    if($id -eq "startup"){$params+=@("--quit-after","88")}
    else{$params+=@("--quit-after","5500","--","--qa","`"$folder`"",$id)}
    $proc=Start-Process -FilePath $Game -ArgumentList $params -WindowStyle Hidden -Wait -PassThru
    $data=Get-Content -LiteralPath $log -Raw
    $pass=@{startup='BREAKER_READY';weights='CONTROLS_PASS';survey='CLUB_PASS';direct='QA_PASS';stride='QA_PASS';east='PERK_PASS';west='PERK_PASS'}
    Write-Output "$id exit $($proc.ExitCode)"
    Get-Content -LiteralPath $log | Select-String 'PASS|ERROR|FAIL|WARNING|SINGLE|STATION|PERK|READY|RESUME|GIANT' | ForEach-Object Line
    if($proc.ExitCode -ne 0 -or $data -match "ERROR|QA_FAIL" -or $data -notmatch $pass[$id]){
        Write-Output "UNCONFIRMED $id"
        $bad=$true
    }
}
if($bad){throw 'One or more checks failed'}
