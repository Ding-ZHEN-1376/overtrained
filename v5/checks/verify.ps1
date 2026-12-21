# Run from PowerShell 7. No profile or save from an earlier edition is used.
[CmdletBinding()]
param(
    [string[]]$Cases = @('district','views','circuit','traffic','orders','dispatch_save','reach','iron','atlas','free','giant','grand','skyline'),
    [string]$Game = '',
    [string]$Godot = '',
    [switch]$Headless,
    [ValidateRange(1,3)][int]$Workers = 1,
    [ValidateRange(60,3600)][int]$TimeoutSec = 720,
    [ValidatePattern('^[a-z0-9_]+$')][string]$Prefix = 'checked'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$project = Join-Path $root 'game'
if ($Godot -and $Game) { throw 'Choose either -Godot or -Game.' }
if ($Godot) { $Game = $Godot }
if (!$Game) { $Game = Join-Path $root '我好像练过头了.exe' }
$Game = (Resolve-Path -LiteralPath $Game).Path
$expected = @{
    district=@('DISTRICT_PASS 14')
    views=@('VIEWS_PASS')
    circuit=@('CIRCUIT_PASS','WEIGHTS_RESTORED','RESET_PASS')
    traffic=@('HIT_PASS','FLIP_PASS','WALKER_PASS','PARKED_PASS')
    orders=@('ORDER_PASS jobs=5')
    dispatch_save=@('ORDER_RESTORE_PASS','RESTORED_PAYMENT')
    reach=@('FOCUS_PASS 8','NO_SPOT []','ACCESS_PASS')
    iron=@('IRON_PASS','IRON_SAVE_PASS','IRON_RACK_PASS')
    atlas=@('ATLAS_PASS sites=12','ATLAS_WALK_PASS','ATLAS_DETAIL_PASS','ATLAS_COMPARE_PASS')
    free=@('WALK_PASS','REVERSAL_PASS','MOTOR_PASS')
    giant=@('TRUCK_PASS','GIANT_PASS')
    grand=@('RESTORE_PASS','MOON_PASS','PERK_PASS')
    skyline=@('SKYLINE_PASS 15')
}
$counts = @{
    views=@{'VIEW_CHECK '=18}
    skyline=@{'TOWER_PASS '=15}
    circuit=@{'EXERCISE_PASS '=15}
    dispatch_save=@{'RELOAD_OK '=10}
    orders=@{'ORDER_BILL '=5}
    giant=@{'LIFT_PASS '=8}
    iron=@{'IRON_MACHINE_PASS '=10;'IRON_TREE_PASS '=2}
    atlas=@{'ATLAS_ARRIVE '=12;'ATLAS_DELIVERY_PASS '=2}
}
$queue = [Collections.Generic.Queue[string]]::new()
$chosen = $Cases -split ',' | ForEach-Object { $_.Trim() } | Select-Object -Unique
foreach ($id in $chosen) {
    if (!$expected.ContainsKey($id)) { throw "Unknown case $id" }
    $queue.Enqueue($id)
}
$waiting = [Collections.ArrayList]::new()
$failed = [Collections.ArrayList]::new()
function Start-BayCheck([string]$id) {
    $log=Join-Path $PSScriptRoot "$($Prefix)_$id.log"
    $folder=Join-Path $root "shots\$id"
    New-Item -ItemType Directory -Force -Path $folder | Out-Null
    $params=@()
    if ($Headless) { $params+='--headless' }
    if ($Godot) { $params+=@('--path',('"'+$project+'"')) }
    $params+=@('--log-file',('"'+$log+'"'),'--disable-vsync','--fixed-fps','30','--quit-after','24000','--','--qa',('"'+$folder+'"'),$id)
    if ($id -eq 'atlas') { $params+='--walk-atlas' }
    $proc=Start-Process -FilePath $Game -WorkingDirectory (Split-Path -Parent $Game) -ArgumentList $params -WindowStyle Hidden -PassThru
    return @{ id=$id; log=$log; process=$proc; folder=$folder; time=[Diagnostics.Stopwatch]::StartNew() }
}
Write-Output "Checking $Game"
Write-Output ("SHA256 "+(Get-FileHash -LiteralPath $Game -Algorithm SHA256).Hash)
while ($queue.Count -or $waiting.Count) {
    while ($queue.Count -and $waiting.Count -lt $Workers) {
        $id=$queue.Dequeue()
        [void]$waiting.Add((Start-BayCheck $id))
        Write-Output "Started $id"
    }
    foreach ($run in @($waiting)) {
        $proc=$run.process
        if (!$proc.WaitForExit(350)) {
            if ($run.time.Elapsed.TotalSeconds -lt $TimeoutSec) { continue }
            $proc.Kill()
            $proc.WaitForExit()
        }
        $run.time.Stop()
        $id=$run.id
        $waiting.Remove($run)
        $data=if (Test-Path -LiteralPath $run.log) { [IO.File]::ReadAllText($run.log) } else { '' }
        $bad=$proc.ExitCode -ne 0 -or $data -match 'ERROR|WARNING|_FAIL|FATAL'
        foreach ($token in $expected[$id]) {
            if (!$data.Contains($token)) { $bad=$true; Write-Output "Missing $token" }
        }
        if ($counts.ContainsKey($id)) {
            foreach ($entry in $counts[$id].GetEnumerator()) {
                $n=[regex]::Matches($data,[regex]::Escape($entry.Key)).Count
                if ($n -ne $entry.Value) { $bad=$true; Write-Output "Count $($entry.Key) $n / $($entry.Value)" }
            }
        }
        $summary=$data -split '\r?\n' | Where-Object { $_ -match 'ERROR|WARNING|_FAIL|_PASS' }
        $summary | Select-Object -Last 5 | ForEach-Object { Write-Output $_ }
        if ($bad) { [void]$failed.Add($id) }
        $result=if($bad){'FAIL'}else{'PASS'}
        Write-Output ("{0} {1}  exit={2}  elapsed={3:0.0}s" -f $result,$id,$proc.ExitCode,$run.time.Elapsed.TotalSeconds)
        $proc.Dispose()
    }
}
if ($failed.Count) { throw ('Failed cases: '+($failed -join ', ')) }
Write-Output "Verified $(@($chosen).Count) cases."
