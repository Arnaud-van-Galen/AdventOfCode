Get-MyVariables | Remove-Variable -ErrorAction SilentlyContinue
Set-StrictMode -Version Latest
[System.Console]::Clear()
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
# $Data = Get-Content -Path $PSScriptRoot\DataDemo2.txt -ErrorAction Stop
# $Data = Get-Content -Path $PSScriptRoot\DataDemo3.txt -ErrorAction Stop
# $Data = Get-Content -Path $PSScriptRoot\DataDemo4.txt -ErrorAction Stop
# $Data = Get-Content -Path $PSScriptRoot\DataDemo5.txt -ErrorAction Stop
$Data = Get-Content -Path $PSScriptRoot\Data.txt -ErrorAction Stop

$Result = 0

$GroupedData = $Data.ToCharArray() | Group-Object -NoElement
$WayPoints = 'roygbv' * 2
$MostValuable = ''
for ($i = ($WayPoints.Length / 2); $i -gt 0; $i--) {
	if ($Data.IndexOf($WayPoints[$i]) -ne -1) {
		$MostValuable += $WayPoints[$i]
		$OccurenceCount = $GroupedData.Where{ $_.Name -eq $WayPoints[$i] }[0].Count
		$Result += ($OccurenceCount - 1) * ($WayPoints.Length / 2)
	}
}

$Result += $WayPoints.IndexOf($MostValuable[0], 1)
for ($i = 1; $i -lt $MostValuable.Length; $i++) {
	$Start = $WayPoints.IndexOf($MostValuable[$i-1])
	$End = $WayPoints.IndexOf($MostValuable[$i], $Start)
	$Result += $End - $Start
}

Get-MyVariables
Write-Host 'Time for calculating:', $stopwatch.Elapsed.TotalSeconds
Write-Host 'Calculated answer:', $Result
Write-Host 'Correct answer: 5599 (32, 33, 55, 103 for testdata)'
Write-Host 'To run this command on Ubuntu WSL: wsl pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('C:','/mnt/c').Replace('\','/')
Write-Host 'To run this command on Windows:        pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('/mnt/c','C:').Replace('/','\')