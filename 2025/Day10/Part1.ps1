Get-MyVariables | Remove-Variable -ErrorAction SilentlyContinue
Set-StrictMode -Version Latest
[System.Console]::Clear()
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
# $Data = Get-Content -Path $PSScriptRoot\DataDemo.txt -ErrorAction Stop
$Data = Get-Content -Path $PSScriptRoot\Data.txt -ErrorAction Stop

$Result = 0

foreach ($DataLine in $Data) {
	if ($DataLine -match '^\[(?<BitString>[.#]*)] (?<ButtonStrings>[(\d,) ]*) {(?<Joltages>[\d,]*)}$') {
		$BitString = $Matches.BitString.Replace('.',0).Replace('#',1)
		$Bits = [Convert]::ToInt32("$BitString", 2)
		# Write-Host "Bits was calculated as $Bits"
		[int[]]$Buttons = @()
		$Matches.ButtonStrings.Split(' ').TrimStart('(').TrimEnd(')').foreach{
			$ButtonsList = $_.Split(',')
			$ButtonsString = ''
			for ($i = 0; $i -lt $BitString.Length; $i++) {
				if ($i -in $ButtonsList) { $ButtonsString += '1'} else {$ButtonsString += '0'}
			}
			$Buttons += [Convert]::ToInt32("$ButtonsString", 2)
			# Write-Host "$ButtonsString was added. It is $($Buttons[-1])"
		}

		# Bruteforce all the button presses. Given that there are only a few buttons (max 6) this should work fast enough (for part1)
		# ToDo: Optimize to store the already calculated value for Bits so only the new press has to be executed
		$ButtonIndexes = 0..($Buttons.Count-1)
		$Queue = [System.Collections.Generic.Queue[int[]]]::new()
		foreach ($ButtonIndex in $ButtonIndexes) {$Queue.Enqueue(@($ButtonIndex))}
		do {
			$BitsTest = $Bits
			$CurrentIndexes = $Queue.Dequeue()
			foreach ($CurrentIndex in $CurrentIndexes) {
				$BitsTest = $BitsTest -bxor $Buttons[$CurrentIndex]
			}
			if ($BitsTest -ne 0) {
				foreach ($ButtonIndex in $ButtonIndexes) {
					if ($ButtonIndex -ge $CurrentIndexes[-1]) { # No duplicates like 0,1 and 1,0 because they would give the same result
						$NewIndexes = $CurrentIndexes + $ButtonIndex
						$Queue.Enqueue($NewIndexes)
					}
				}
			} else { Write-Host "$CurrentIndexes can be pressed to make $BitString become 0"; $Result += $CurrentIndexes.Count}
		} while ($BitsTest -ne 0)
	} else {throw 'error parsing DataLine. Check regex'}
}

Get-MyVariables
Write-Host 'Time for calculating:', $stopwatch.Elapsed.TotalSeconds
Write-Host 'Calculated answer:', $Result
Write-Host 'Correct answer: ??? (XXX for testdata)'
Write-Host 'To run this command on Ubuntu WSL: wsl pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('C:','/mnt/c').Replace('\','/')
Write-Host 'To run this command on Windows:        pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('/mnt/c','C:').Replace('/','\')