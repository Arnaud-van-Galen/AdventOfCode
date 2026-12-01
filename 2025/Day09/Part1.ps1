Get-MyVariables | Remove-Variable -ErrorAction SilentlyContinue
Set-StrictMode -Version Latest
[System.Console]::Clear()
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
# $Data = Get-Content -Path $PSScriptRoot\DataDemo.txt -ErrorAction Stop
$Data = Get-Content -Path $PSScriptRoot\Data.txt -ErrorAction Stop

$Result = 0

$Tiles = [PSCustomObject[]]::new($Data.Count)

for ($i = 0; $i -lt $Data.Count; $i++) {
	[int[]]$Values = $Data[$i].Split(',')
	$Tiles[$i] = [PSCustomObject]@{ X=$Values[0]; Y=$Values[1] } 
}

for ($i = 0; $i -lt $Tiles.Count-1; $i++) {
	for ($j = $i+1; $j -lt $Tiles.Count; $j++) {
		$dx = [math]::abs($Tiles[$i].X - $Tiles[$j].X) + 1
		$dy = [math]::abs($Tiles[$i].Y - $Tiles[$j].Y) + 1
		$Area=$dx*$dy
		if ($Area -gt $Result) {$Result = $Area}
	}
}

Get-MyVariables
Write-Host 'Time for calculating:', $stopwatch.Elapsed.TotalSeconds
Write-Host 'Calculated answer:', $Result
Write-Host 'Correct answer: 4750176210 (50 for testdata)'
Write-Host 'To run this command on Ubuntu WSL: wsl pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('C:','/mnt/c').Replace('\','/')
Write-Host 'To run this command on Windows:        pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('/mnt/c','C:').Replace('/','\')