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
		
		$ButtonOrder = [System.Collections.Generic.List[int]]::new() ; $ButtonCount=$Buttons.Count
		do {
			$Random =	Get-Random -Minimum 0 -Maximum $ButtonCount
			if (-not $ButtonOrder.Contains($Random)) {$ButtonOrder.Add($Random)}
		} while (	$ButtonOrder.Count -lt $ButtonCount)

		$Stack = [System.Collections.Stack]::new() # Keep track of remaining Joltages and pressed buttons
		$Stack.Push(($Joltages, [int[]]::new($Buttons.Count), $ButtonOrder[0] ))
		While ($Stack.Count -gt 0) {
			$Joltages, $PressedButtons, $ButtonToPress = $Stack.Pop()

			$maxloop = [int]::MaxValue
			for ($i = 0; $i -le $maxloop; $i++) {
				# Prepare new values
				$PressedButtons[$ButtonToPress] = $i
				$NewJoltages = $Joltages.Clone()
				$Buttons[$ButtonToPress].ForEach{$NewJoltages[$_] -= $i}
				# Check if this buttonpress could possibly give a better result
				$NewJoltagesAnalysis = $NewJoltages | Measure-Object -Minimum -Maximum
				if ($NewJoltagesAnalysis.Minimum -lt 0) {break} # Exit loop
				$TotalPressedButtons = ($PressedButtons | Measure-Object -Sum).Sum
				if ($TotalPressedButtons -ge $LineResult) {continue} # Skip to next iteration
				if ($NewJoltagesAnalysis.Maximum -eq 0) {
					$LineResult = $TotalPressedButtons
					Write-Host "We have a new potential winner: $LineResult with these amount of buttonpresses $PressedButtons"
				}
				if ($PressedState.Contains($false)) {
					$Stack.Push(($NewJoltages, $PressedButtons.Clone(), $PressedState| convertto-json | convertfrom-json))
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