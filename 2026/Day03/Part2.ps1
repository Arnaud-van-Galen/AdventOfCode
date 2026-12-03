Get-MyVariables | Remove-Variable -ErrorAction SilentlyContinue
Set-StrictMode -Version Latest
[System.Console]::Clear()
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
# $Data = Get-Content -Path $PSScriptRoot\DataDemo.txt -ErrorAction Stop
$Data = Get-Content -Path $PSScriptRoot\Data.txt -ErrorAction Stop

$Result = 0

$GridHeight = $Data.Count
$GridWidth = $Data[0].Length

$Trees = [regex]::Matches($Data -join '', '#')
$Squares = @{}
for ($Tree1 = 0; $Tree1 -lt $Trees.Count - 1; $Tree1++) {
	$Tree1Index = $Trees[$Tree1].Index
	$Tree1X = $Tree1Index % $GridWidth
	$Tree1Y = [math]::Floor($Tree1Index / $GridWidth)
	for ($Tree2 = $Tree1 + 1; $Tree2 -lt $Trees.Count; $Tree2++) {
		$Tree2Index = $Trees[$Tree2].Index
		$Tree2X = $Tree2Index % $GridWidth
		$Tree2Y = [math]::Floor($Tree2Index / $GridWidth)
		$CenterX = ($Tree1X + $Tree2X) / 2
		$CenterY = ($Tree1Y + $Tree2Y) / 2
		$HorizontalDistance = $CenterX - $Tree1X
		$VerticalDistance = $CenterY - $Tree1Y
		$SquareTrees = @()
		$SquareTrees += [PSCustomObject]@{X = $CenterX - $HorizontalDistance; Y = $CenterY - $VerticalDistance}
		$SquareTrees += [PSCustomObject]@{X = $CenterX + $VerticalDistance; Y = $CenterY - $HorizontalDistance}
		$SquareTrees += [PSCustomObject]@{X = $CenterX + $HorizontalDistance; Y = $CenterY + $VerticalDistance}
		$SquareTrees += [PSCustomObject]@{X = $CenterX - $VerticalDistance; Y = $CenterY + $HorizontalDistance}
		$SquareTreesValid = $SquareTrees.Where{$_.X %1 -eq 0 -and $_.Y %1 -eq 0 -and $_.X -ge 0 -and $_.X -lt $GridWidth -and $_.Y -ge 0 -and $_.Y -lt $GridHeight -and $Data[$_.Y][$_.X] -eq '#'}
		if ($SquareTreesValid.Count -eq 4) {
			$Squares[($SquareTreesValid.ForEach{ [int]($_.Y * $GridWidth + $_.X) } | Sort-Object) -join ',']++
		}
	}
}
$Result = $Squares.Count

Get-MyVariables
Write-Host 'Time for calculating:', $stopwatch.Elapsed.TotalSeconds
Write-Host 'Calculated answer:', $Result
Write-Host 'Correct answer: 1284 (196 for testdata, but there is a lot more testdata so just add and check via adventofcode webpage)'
Write-Host 'To run this command on Ubuntu WSL: wsl pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('C:','/mnt/c').Replace('\','/')
Write-Host 'To run this command on Windows:        pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('/mnt/c','C:').Replace('/','\')