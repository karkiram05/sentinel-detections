param([string]$Mode = 'run')
$ErrorActionPreference = 'Stop'
Import-Module C:\AtomicRedTeam\invoke-atomicredteam\Invoke-AtomicRedTeam.psd1 -Force
$atomics = 'C:\AtomicRedTeam\atomics'
if ($Mode -eq 'cleanup') {
    Invoke-AtomicTest T1547.001 -TestGuids e55be3fd-3521-4610-9d1a-e210e42dcf05 -PathToAtomicsFolder $atomics -Cleanup
} else {
    Invoke-AtomicTest T1547.001 -TestGuids e55be3fd-3521-4610-9d1a-e210e42dcf05 -PathToAtomicsFolder $atomics
}
