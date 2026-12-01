Get-MyVariables | Remove-Variable -ErrorAction SilentlyContinue
Set-StrictMode -Version Latest
[System.Console]::Clear()
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
# $Data = Get-Content -Path $PSScriptRoot\DataDemo2.txt -ErrorAction Stop
$Data = Get-Content -Path $PSScriptRoot\Data.txt -ErrorAction Stop

$Result = 0

$Devices = @{}
foreach ($DataLine in $Data) {
$Key, $Values = $DataLine.Split(':').Trim()
	$Devices[$Key] += $Values.Split(' ').Trim()
}

$cache = @{}
function CountPaths($current, $target, $flags) {
  if ($current -eq $target) {
    if ($flags -eq 3) {return 1} else {return 0}
  }
  if ($cache.ContainsKey("$flags,$current")) {return $cache["$flags,$current"]}
  if ($current -eq 'dac') {$flags+=1}
  if ($current -eq 'fft') {$flags+=2}
  $totalPaths = 0
  foreach ($neighbor in $Devices[$current]) {$totalPaths += CountPaths $neighbor $target $flags}
  $cache["$flags,$current"] = $totalPaths
  return $totalPaths
}
$Result = CountPaths 'svr' 'out' 0 #must visit dac and fft

Get-MyVariables
Write-Host 'Time for calculating:', $stopwatch.Elapsed.TotalSeconds
Write-Host 'Calculated answer:', $Result
Write-Host 'Correct answer: 764 (5 for testdata)'
Write-Host 'To run this command on Ubuntu WSL: wsl pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('C:','/mnt/c').Replace('\','/')
Write-Host 'To run this command on Windows:        pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('/mnt/c','C:').Replace('/','\')