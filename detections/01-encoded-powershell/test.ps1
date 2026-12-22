param([string]$Mode = 'run')
$ErrorActionPreference = 'Stop'
Import-Module C:\AtomicRedTeam\invoke-atomicredteam\Invoke-AtomicRedTeam.psd1 -Force
$atomics = 'C:\AtomicRedTeam\atomics'
if ($Mode -eq 'cleanup') {
    Invoke-AtomicTest T1059.001 -TestGuids a538de64-1c74-46ed-aa60-b995ed302598 -PathToAtomicsFolder $atomics -Cleanup
} else {
    Invoke-AtomicTest T1059.001 -TestGuids a538de64-1c74-46ed-aa60-b995ed302598 -PathToAtomicsFolder $atomics
}
