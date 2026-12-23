param([string]$Mode = 'run')
$ErrorActionPreference = 'Stop'
if ($Mode -eq 'cleanup') {
    'Nothing to undo: a cleared log cannot be restored, and the events are already in Sentinel.'
    return
}
Import-Module C:\AtomicRedTeam\invoke-atomicredteam\Invoke-AtomicRedTeam.psd1 -Force
Invoke-AtomicTest T1685.005 -TestGuids e6abb60e-26b8-41da-8aae-0c35174b0967 -InputArgs @{ log_name = 'Security' } -PathToAtomicsFolder C:\AtomicRedTeam\atomics
