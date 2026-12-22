param([string]$Mode = 'run')
$ErrorActionPreference = 'Stop'
Import-Module C:\AtomicRedTeam\invoke-atomicredteam\Invoke-AtomicRedTeam.psd1 -Force
$atomics = 'C:\AtomicRedTeam\atomics'
if ($Mode -eq 'cleanup') {
    Invoke-AtomicTest T1053.005 -TestGuids af9fd58f-c4ac-4bf2-a9ba-224b71ff25fd -PathToAtomicsFolder $atomics -Cleanup
} else {
    Invoke-AtomicTest T1053.005 -TestGuids af9fd58f-c4ac-4bf2-a9ba-224b71ff25fd -PathToAtomicsFolder $atomics
}
