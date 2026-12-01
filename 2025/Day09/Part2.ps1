Get-MyVariables | Remove-Variable -ErrorAction SilentlyContinue
Set-StrictMode -Version Latest
[System.Console]::Clear()
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
# $Data = Get-Content -Path $PSScriptRoot\DataDemo.txt -ErrorAction Stop
# $Data = Get-Content -Path $PSScriptRoot\DataDemo2.txt -ErrorAction Stop
# $Data = Get-Content -Path $PSScriptRoot\DataDemo3.txt -ErrorAction Stop
# $Data = Get-Content -Path $PSScriptRoot\DataDemo4.txt -ErrorAction Stop
# $Data = Get-Content -Path $PSScriptRoot\DataDemo5.txt -ErrorAction Stop
$Data = Get-Content -Path $PSScriptRoot\Data.txt -ErrorAction Stop

$Result = 0

$Tiles = [PSCustomObject[]]::new($Data.Count)
$HorizontalLines = [PSCustomObject[]]::new($Data.Count/2)
$VerticalLines = [PSCustomObject[]]::new($Data.Count/2)

<# Analysis
The red tiles are in a closed loop, nicely arranged as connection points
I have created several extra tests and although my code can solve the real problem (in 3 minutes) it cannot solve DataDemo4
I suspect the real problem is simplified because no x or z coordinate is revisited (Every X and Y only appears twice) 
This challenge is very similar to a "pipe" challenge from 2023 day 10. There was a trick with doubling the walls/grids that I never used
In general the logic is that if you pick a position and you move in any direction and count how many times you hit a barrier odd means inside and even means outside
The exception is a Z shape bend which is basically a "continue straight"
#>

for ($i = 0; $i -lt $Data.Count; $i++) {
	[int[]]$Values = $Data[$i].Split(',')
	$Tiles[$i] = [PSCustomObject]@{ X=$Values[0]; Y=$Values[1] } 
}
$GridXs = $Tiles.X | Measure-Object -Minimum -Maximum
$GridYs = $Tiles.Y | Measure-Object -Minimum -Maximum
# $ClosedLoopCheckX = $Tiles.X | Group-Object -NoElement | Measure-Object -Property Count -Minimum -Maximum
# $ClosedLoopCheckY = $Tiles.Y | Group-Object -NoElement | Measure-Object -Property Count -Minimum -Maximum
# $ClosedLoopCheckX, $ClosedLoopCheckY | Format-List # Should both have a minimum and maximum of 2 for a closed loop
Write-Host "Loaded $($Tiles.Count) Tiles. They are in a grid that ranges from ($($GridXs.Minimum),$($GridYs.Minimum)) to ($($GridXs.Maximum),$($GridYs.Maximum))"


$Vertical, $Horizontal = 0 # Only used for testing if the loop is closed
for ($i = 0; $i -lt $Tiles.Count; $i++) {
	$Tile = $Tiles[$i]
	$NextTile = if ($i -ne $Tiles.Count-1) { $Tiles[$i+1] } else { $Tiles[0] } # Wrap around
	if ($Tile.X -eq $NextTile.X) {
		$Start, $End = $Tile.Y, $NextTile.Y | Sort-Object
		$VerticalLines[[math]::Floor($i/2)] = [PSCustomObject]@{ X=$Tile.X; Start=$Start; End=$End; Direction=($Tile.Y -gt $NextTile.Y) ? 1 : -1  } # 1=Up, -1=Down
		$Vertical += $Tile.Y-$NextTile.Y
	} else {
		$Start, $End = $Tile.X, $NextTile.X | Sort-Object
		$HorizontalLines[[math]::Floor($i/2)] = [PSCustomObject]@{ Y=$Tile.Y; Start=$Start; End=$End; Direction=($Tile.X -gt $NextTile.X) ? -1 : 1} # -1=Left, 1=Right
		$Horizontal += $Tile.X-$NextTile.X
	}
}
Write-Host "Calculated $($HorizontalLines.Count) horizontal and $($VerticalLines.Count) vertical lines."
Write-Host "Total Horizontal: $Horizontal, Total Vertical: $Vertical. A closed loop has the same amount of horizontal and vertical lines and an effective distance of 0"

$TileTypeCache = @{}
function Get-TileType {	
	<#
		.OUTPUTS String 'R' for Red Corners, '-' for Horizontal Lines, '|' for Vertical Lines, 'G' for Green Tiles, '.' for outside tiles and '?' for errors that need to be fixed
	#>
	param ([Int]$X,[int]$Y)
	$CacheKey="$X,$Y"
	if ($TileTypeCache.ContainsKey($CacheKey)) {
		return $TileTypeCache[$CacheKey]
	} else {
		if ($Tiles | Where-Object { $_.X -eq $X -and $_.Y -eq $Y}) { $TileTypeCache[$CacheKey] = 'R'; return 'R'}
		elseif ($VerticalLines		| Where-Object { $_.X -eq $X -and $_.Start -le $Y -and $_.End -ge $Y }) { $TileTypeCache[$CacheKey] = '|'; return '|' }
		elseif ($HorizontalLines	| Where-Object { $_.Y -eq $Y -and $_.Start -le $X -and $_.End -ge $X }) { $TileTypeCache[$CacheKey] = '-'; return '-' }
		else { 
			$CheckAll = '' # 1 of these 4 is enough, but to avoid strange errors I check all 4 of them to see if they all give identical results

			$LinesOnLeft	= $VerticalLines | Where-Object { $_.X -lt $X -and $_.Start -le $Y -and $_.End -ge $Y }
			if (-not $LinesOnLeft) {
				$CheckAll += '.'
			} else {
				$Crossings = 0
				$RedTileCrossings = $LinesOnLeft | Where-Object {$_.Start -eq $Y -or $_.End -eq $Y}
				$NormalCrossings = $LinesOnLeft | Where-Object {$_.Start -ne $Y -and $_.End -ne $Y}
				if ($RedTileCrossings) {$Crossings += ($RedTileCrossings | Measure-Object -Property Direction -Sum).Sum/2}
				if ($NormalCrossings) {$Crossings += ($NormalCrossings.Count)}
				if ($Crossings %2 -eq 0) { $CheckAll += '.'} else { $CheckAll += 'G' }
			}

			# $LinesOnRight	= $VerticalLines | Where-Object { $_.X -gt $X -and $_.Start -le $Y -and $_.End -ge $Y }
			# if (-not $LinesOnRight) {
			# 	$CheckAll += '.'
			# } else {
			# 	$Crossings = 0
			# 	$RedTileCrossings = $LinesOnRight | Where-Object {$_.Start -eq $Y -or $_.End -eq $Y}
			# 	$NormalCrossings = $LinesOnRight | Where-Object {$_.Start -ne $Y -and $_.End -ne $Y}
			# 	if ($RedTileCrossings) {$Crossings += ($RedTileCrossings | Measure-Object -Property Direction -Sum).Sum/2}
			# 	if ($NormalCrossings) {$Crossings += ($NormalCrossings.Count)}
			# 	if ($Crossings %2 -eq 0) { $CheckAll += '.'} else { $CheckAll += 'G' }
			# }

			# $LinesAbove		= $HorizontalLines | Where-Object { $_.Y -lt $Y -and $_.Start -le $X -and $_.End -ge $X }
			# if (-not $LinesAbove) {
			# 	$CheckAll += '.'
			# } else {
			# 	$Crossings = 0
			# 	$RedTileCrossings = $LinesAbove | Where-Object {$_.Start -eq $X -or $_.End -eq $X}
			# 	$NormalCrossings = $LinesAbove | Where-Object {$_.Start -ne $X -and $_.End -ne $X}
			# 	if ($RedTileCrossings) {$Crossings += ($RedTileCrossings | Measure-Object -Property Direction -Sum).Sum/2}
			# 	if ($NormalCrossings) {$Crossings += ($NormalCrossings.Count)}
			# 	if ($Crossings %2 -eq 0) { $CheckAll += '.'} else { $CheckAll += 'G' }
			# }

			# $LinesBelow		= $HorizontalLines | Where-Object { $_.Y -gt $Y -and $_.Start -le $X -and $_.End -ge $X }
			# if (-not $LinesBelow) {
			# 	$CheckAll += '.'
			# } else {
			# 	$Crossings = 0
			# 	$RedTileCrossings = $LinesBelow | Where-Object {$_.Start -eq $X -or $_.End -eq $X}
			# 	$NormalCrossings = $LinesBelow | Where-Object {$_.Start -ne $X -and $_.End -ne $X}
			# 	if ($RedTileCrossings) {$Crossings += ($RedTileCrossings | Measure-Object -Property Direction -Sum).Sum/2}
			# 	if ($NormalCrossings) {$Crossings += ($NormalCrossings.Count)}
			# 	if ($Crossings %2 -eq 0) { $CheckAll += '.'} else { $CheckAll += 'G' }
			# }
			if ($CheckAll -eq 'G') {$TileTypeCache[$CacheKey] = 'G'; return 'G'}
			elseif ($CheckAll -eq '.') {$TileTypeCache[$CacheKey] = '.'; return '.'}
			else {throw "Unclear field at Test Position $CacheKey"; return '?'}
		}
	}
}

#DrawGrid, only use for small grids!
if ($data.Count -lt 100) {
	for ($y = $GridYs.Minimum; $y -le $GridYs.Maximum; $y++) {
		$Line=''
		for ($x = $GridXs.Minimum; $x -le $GridXs.Maximum; $x++) {
			$Line+= Get-TileType -X $x -Y $y
		}
		Write-Host $Line
	}
}

for ($i = 0; $i -lt $Tiles.Count-1; $i++) {
	for ($j = $i+1; $j -lt $Tiles.Count; $j++) {
		$Tile1 = $Tiles[$i]
		$Tile3 = $Tiles[$j]
		$dx = [math]::abs($Tile1.X - $Tile3.X) + 1
		$dy = [math]::abs($Tile1.Y - $Tile3.Y) + 1
		$Area=$dx*$dy
		if ($Area -le $Result) {continue} # Area would be smaller than we found previous
		if ((Get-TileType -X $Tile1.X -Y $Tile3.Y) -in ('.','?')) {continue}
		if ((Get-TileType -X $Tile3.X -Y $Tile1.Y) -in ('.','?')) {continue}
		if ($Area -gt $Result) {
			$X1, $X3 = $Tile1.X, $Tile3.X | Sort-Object
			$Y1, $Y3 = $Tile1.Y, $Tile3.Y | Sort-Object
			$InterSectionFound = $false
			foreach ($Tile in $Tiles) {
				if ($Tile.X -gt $X1 -and $Tile.X -lt $X3 -and $Tile.Y -gt $Y1 -and $Tile.Y -lt $Y3) {
					$InterSectionFound = $true
					$Tile
					break
				}
			}
			foreach ($VerticalLine in $VerticalLines) {
				if ($VerticalLine.X -gt $X1 -and $VerticalLine.X -lt $X3 -and ($VerticalLine.End -gt $Y1 -and $VerticalLine.Start -lt $Y3)) {
					$InterSectionFound = $true
					break
				}
			}
			foreach ($HorizontalLine in $HorizontalLines) {
				if ($HorizontalLine.Y -gt $Y1 -and $HorizontalLine.Y -lt $Y3 -and ($HorizontalLine.End -gt $X1 -and $HorizontalLine.Start -lt $X3)) {
					$InterSectionFound = $true
					break
				}
			}
			if (-not $InterSectionFound) {
				Write-Host "New largest area of size $Area found at $Tile1, $Tile3"
				$Result = $Area
			}
		}
	}
}


Get-MyVariables
Write-Host 'Time for calculating:', $stopwatch.Elapsed.TotalSeconds
Write-Host 'Calculated answer:', $Result
Write-Host 'Correct answer: 1574684850 (24 for testdata)'
Write-Host 'To run this command on Ubuntu WSL: wsl pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('C:','/mnt/c').Replace('\','/')
Write-Host 'To run this command on Windows:        pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('/mnt/c','C:').Replace('/','\')