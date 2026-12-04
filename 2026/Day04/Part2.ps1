Get-MyVariables | Remove-Variable -ErrorAction SilentlyContinue
Set-StrictMode -Version Latest
[System.Console]::Clear()
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
# $Data = Get-Content -Path $PSScriptRoot\DataDemo2.txt -ErrorAction Stop
$Data = Get-Content -Path $PSScriptRoot\Data.txt -ErrorAction Stop

$Result = 0

foreach ($DataLine in $Data -join '') { # Useless loop now, but easy to compare with Part1
	$UniqueChars = @($DataLine.ToCharArray() | Sort-Object -Unique | Where-Object {$_ -ne '?'})
	$MinGroupLength = 1
	if ($UniqueChars.Count -gt $MinGroupLength) {$MinGroupLength = $UniqueChars.Count}
	# Write-Host "DataLine: $DataLine, MinGroupLength: $MinGroupLength, UniqueChars: $($UniqueChars -join '')"
	for ($GroupLength = $MinGroupLength; $GroupLength -le $DataLine.Length; $GroupLength++) {
		$GroupCount = [math]::Ceiling($DataLine.Length / $GroupLength)
		$PaddedDataLine = $DataLine.PadRight( $GroupCount * $GroupLength, '?')
		$AllMatching = $true
		for ($i = 0; $i -lt $GroupCount; $i++) {
			$Group = $PaddedDataLine.Substring($i * $GroupLength, $GroupLength)
			# Write-Host "--Group is $Group"
			$SearchString = '^('
			$SearchString += ($Group.ToCharArray() | ForEach-Object {if ($_ -eq '?') {'.'} else {"[$($_)?]"}}) -join ''
			$SearchString += ')*$'
			if ($PaddedDataLine -notmatch $SearchString) {
				# Write-Host "--failed to match with length $GroupLength, PaddedDataLine = $PaddedDataLine, SearchString = $SearchString"
				$AllMatching = $false
				break
			}
		}
		if ($AllMatching) {
			# Write-Host "--Found a match with length $GroupLength, PaddedDataLine = $PaddedDataLine, SearchString = $SearchString"
			$Result += $GroupLength
			break
		}
	}
}

Get-MyVariables
Write-Host 'Time for calculating:', $stopwatch.Elapsed.TotalSeconds
Write-Host 'Calculated answer:', $Result
Write-Host 'Correct answer: 1628 (16 for testdata)'
Write-Host 'To run this command on Ubuntu WSL: wsl pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('C:','/mnt/c').Replace('\','/')
Write-Host 'To run this command on Windows:        pwsh -NoLogo -NonInteractive -NoProfile -NoProfileLoadTime -File', $PSCommandPath.Replace('/mnt/c','C:').Replace('/','\')