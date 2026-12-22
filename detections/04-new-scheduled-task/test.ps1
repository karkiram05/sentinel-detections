param([string]$Mode = 'run')
$ErrorActionPreference = 'Stop'
Import-Module C:\AtomicRedTeam\invoke-atomicredteam\Invoke-AtomicRedTeam.psd1 -Force
$atomics = 'C:\AtomicRedTeam\atomics'
if ($Mode -eq 'cleanup') {
    Invoke-AtomicTest T1053.005 -TestGuids 42f53695-ad4a-4546-abb6-7d837f644a71 -PathToAtomicsFolder $atomics -Cleanup
} else {
    Invoke-AtomicTest T1053.005 -TestGuids 42f53695-ad4a-4546-abb6-7d837f644a71 -PathToAtomicsFolder $atomics
}
