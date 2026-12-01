Get-MyVariables | Remove-Variable -ErrorAction SilentlyContinue
Set-StrictMode -Version Latest
[System.Console]::Clear()
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
$Data = Get-Content -Path $PSScriptRoot\DataDemo.txt -ErrorAction Stop
# $Data = Get-Content -Path $PSScriptRoot\Data.txt -ErrorAction Stop

$Result = 0

foreach ($DataLine in $Data[0]) {
	$LineResult = [Int64]::MaxValue
	if ($DataLine -match '^\[(?<BitString>[.#]*)] (?<ButtonStrings>[(\d,) ]*) {(?<Joltages>[\d,]*)}$') {
		$Buttons = @()
		$Matches.ButtonStrings.Split(' ').TrimStart('(').TrimEnd(')').foreach{
			[int[]]$ButtonsList = $_.Split(',').Trim()
			$Buttons += ,$ButtonsList
		}
		[int[]]$Joltages = $Matches.Joltages.Split(',')
		
		$JoltageInfluencers = @()::new($Joltages.Count)
		0..($Joltages.Count-1) | ForEach-Object { $JoltageInfluencers[$_] = [System.Collections.Generic.List[int]]::new() }
		for ($i = 0; $i -lt $Buttons.Count; $i++) {
			foreach($JoltageInfluencer in $Buttons[$i]) {
				$JoltageInfluencers[$JoltageInfluencer].Add($i)
			}
		}

		$Stack = [System.Collections.Stack]::new() # Keep track of remaining Joltages and pressed buttons
		$Stack.Push(($Joltages, [int[]]::new($Buttons.Count), (1..$Buttons.Count).foreach{$false}, $JoltageInfluencers ))
		While ($Stack.Count -gt 0) {
			$Joltages, $PressedCounts, $PressedStates, $JoltageInfluencers = $Stack.Pop()

			# Find the JoltageInfluencer with the lowest count (lowest amount of influencers)
			$MinimalJoltageInfluencer = [PSCustomObject]@{Index = $null; InfluencerCount = [int]::MaxValue} # This will be Index=0, InfluencerCount=3
			for ($i = 0; $i -lt $JoltageInfluencers.Count; $i++) {
				$JoltageInfluencer = $JoltageInfluencers[$i]
				if ($JoltageInfluencer.Count -lt $MinimalJoltageInfluencer.InfluencerCount -and $JoltageInfluencer.Count -gt 0) {
					$MinimalJoltageInfluencer.Index = $i; $MinimalJoltageInfluencer.InfluencerCount = $JoltageInfluencer.Count
				}
			}
			if ($null -eq $MinimalJoltageInfluencer.Index) {
				Write-Host "We were going to investigate PressedCounts: $PressedCounts. Joltages: $Joltages. StackCount: $($Stack.Count) but there is nothing more to do"
				continue
			}
			
			# Find the first Button and put all the possible amounts of presses for it on the stack.
			$ButtonToPress = $JoltageInfluencers[$MinimalJoltageInfluencer.Index][0] # This will be Button=6
			$PressedStates[$ButtonToPress] = $true
			$JoltageInfluencers[$Buttons[$ButtonToPress]].ForEach{[void]$_.Remove($ButtonToPress)}
			$maxloop = $Joltages[$MinimalJoltageInfluencer.Index]
			for ($i = 0; $i -le $maxloop; $i++) {
				# Prepare new values
				$PressedCounts[$ButtonToPress] = $i
				$NewJoltages = $Joltages.Clone()
				$Buttons[$ButtonToPress].ForEach{$NewJoltages[$_] -= $i}
				# Check if this buttonpress could possibly give a better result
				$NewJoltagesAnalysis = $NewJoltages | Measure-Object -Minimum -Maximum
				if ($NewJoltagesAnalysis.Minimum -lt 0) {break} # Exit loop
				$TotalPressedCounts = ($PressedCounts | Measure-Object -Sum).Sum
				if ($TotalPressedCounts -ge $LineResult) {continue} # Skip to next iteration
				if ($NewJoltagesAnalysis.Maximum -eq 0) {
					$LineResult = $TotalPressedCounts
					Write-Host "We have a new potential winner: $LineResult with these amount of buttonpresses $PressedCounts"
				}
				if ($PressedStates.Contains($false)) {
					$Stack.Push(($NewJoltages, $PressedCounts.Clone(), $PressedStates, $JoltageInfluencers.Clone()))
				}
			}
		}
		$Result += $LineResult
		Write-host "Result of $DataLine is $LineResult"
	} else {throw 'error parsing DataLine. Check regex'}
}

Get-MyVariables
Write-Host 'Time for calculating:', $stopwatch.Elapsed.TotalSeconds
Write-Host 'Calculated answer:', $Result
Write-Host 'Correct answer: ??? (33 for testdata)'
Write-Host 'To run this command on Ubuntu WSL: wsl pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('C:','/mnt/c').Replace('\','/')
Write-Host 'To run this command on Windows:        pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('/mnt/c','C:').Replace('/','\')