param([string]$Mode = 'run')
$ErrorActionPreference = 'Stop'
Import-Module C:\AtomicRedTeam\invoke-atomicredteam\Invoke-AtomicRedTeam.psd1 -Force
$atomics = 'C:\AtomicRedTeam\atomics'
if ($Mode -eq 'cleanup') {
    Invoke-AtomicTest T1136.001 -TestGuids fda74566-a604-4581-a4cc-fbbe21d66559 -PathToAtomicsFolder $atomics -Cleanup
} else {
    Invoke-AtomicTest T1136.001 -TestGuids fda74566-a604-4581-a4cc-fbbe21d66559 -PathToAtomicsFolder $atomics
}
