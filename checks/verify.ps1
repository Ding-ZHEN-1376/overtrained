param([string]$Game = '肌肉战争.exe')
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$exe = (Resolve-Path -LiteralPath (Join-Path $root $Game)).Path
foreach ($spec in @('release --main','east --east --fps','series --series')) {
    $id, $flags = $spec.Split(' ',2)
    $folder = Join-Path $root "shots\$id"
    New-Item -ItemType Directory -Path $folder -Force | Out-Null
    $log = Join-Path $PSScriptRoot "$id.log"
    $argsLine = "--log-file `"$log`" --fixed-fps 30 --quit-after 12000 -- --qa `"$folder`" $flags"
    $gameProcess = Start-Process -FilePath $exe -ArgumentList $argsLine -WindowStyle Hidden -Wait -PassThru
    $output = Get-Content -LiteralPath $log -Raw
    if ($gameProcess.ExitCode -ne 0 -or $output -match 'ERROR|QA_FAIL' -or $output -notmatch 'QA_PASS') { throw "Failed $id. See $log" }
    if ($id -eq 'east' -and $output -notmatch 'RESUMED_FROM_DISK 4 112') { throw "Checkpoint not restored" }
    if ($id -eq 'series' -and $output -notmatch 'REWARD_PASS') { throw "Reward not restored" }
    Write-Output "$id passed"
}
