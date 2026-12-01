Get-MyVariables | Remove-Variable -ErrorAction SilentlyContinue
Set-StrictMode -Version Latest
[System.Console]::Clear()
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
# $Data = Get-Content -Path $PSScriptRoot\DataDemo.txt -ErrorAction Stop
$Data = Get-Content -Path $PSScriptRoot\Data.txt -ErrorAction Stop

$Result = 0

$Devices = @{}
foreach ($DataLine in $Data) {
	$Key, $Values = $DataLine.Split(':').Trim()
	$Devices[$Key] += $Values.Split(' ').Trim()
}

$cache = @{}
function CountPaths($current, $target) {
  if ($current -eq $target) {return 1}
  if ($cache.ContainsKey($current)) {return $cache[$current]}
  $totalPaths = 0
  foreach ($neighbor in $Devices[$current]) {$totalPaths += CountPaths $neighbor $target}
  $cache[$current] = $totalPaths
  return $totalPaths
}
$Result = CountPaths 'you' 'out'

Get-MyVariables
Write-Host 'Time for calculating:', $stopwatch.Elapsed.TotalSeconds
Write-Host 'Calculated answer:', $Result
Write-Host 'Correct answer: 764 (5 for testdata)'
Write-Host 'To run this command on Ubuntu WSL: wsl pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('C:','/mnt/c').Replace('\','/')
Write-Host 'To run this command on Windows:        pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('/mnt/c','C:').Replace('/','\')