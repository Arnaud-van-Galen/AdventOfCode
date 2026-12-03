Get-MyVariables | Remove-Variable -ErrorAction SilentlyContinue
Set-StrictMode -Version Latest
[System.Console]::Clear()
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
$Data = Get-Content -Path $PSScriptRoot\DataDemo.txt -ErrorAction Stop
# $Data = Get-Content -Path $PSScriptRoot\Data.txt -ErrorAction Stop

$Result = 0

$GridHeight = $Data.Count

for ($y = 0; $y -lt $GridHeight; $y++) {
	$Trees = [regex]::Matches($Data[$y], '#')
	if ($Trees.Count -ge 2) {
		for ($x1 = 0; $x1 -lt $Trees.Count - 1; $x1++) {
			for ($x2 = $x1 + 1; $x2 -lt $Trees.Count; $x2++) {
				$Distance = $Trees[$x2].Index - $Trees[$x1].Index
				if ($y + $Distance -lt $GridHeight -and $Data[$y+$Distance][$Trees[$x1].Index] -eq '#' -and $Data[$y+$Distance][$Trees[$x2].Index] -eq '#') {
					$Result++
				}
			}
		}
	}
}

Get-MyVariables
Write-Host 'Time for calculating:', $stopwatch.Elapsed.TotalSeconds
Write-Host 'Calculated answer:', $Result
Write-Host 'Correct answer: 318 (5 for testdata, but there is a lot more testdata so just add and check via adventofcode webpage)'
Write-Host 'To run this command on Ubuntu WSL: wsl pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('C:','/mnt/c').Replace('\','/')
Write-Host 'To run this command on Windows:        pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('/mnt/c','C:').Replace('/','\')