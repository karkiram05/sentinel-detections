$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$installer = 'https://raw.githubusercontent.com/redcanaryco/invoke-atomicredteam/8af478bb9e4637df568ac1e596553b025b16cd1b/install-atomicredteam.ps1'
$atomicsCommit = 'a0e3f9bc69fed2fd711bd1f1aa87a40c33482fe6'
$atomics = 'C:\AtomicRedTeam\atomics'

Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force | Out-Null
Invoke-Expression (Invoke-WebRequest $installer -UseBasicParsing).Content
Install-AtomicRedTeam -InstallPath 'C:\AtomicRedTeam' -Force

foreach ($t in 'T1059.001', 'T1136.001', 'T1053.005', 'T1547.001', 'T1685.005') {
    New-Item -ItemType Directory -Force -Path "$atomics\$t" | Out-Null
    Invoke-WebRequest "https://raw.githubusercontent.com/redcanaryco/atomic-red-team/$atomicsCommit/atomics/$t/$t.yaml" -OutFile "$atomics\$t\$t.yaml" -UseBasicParsing
}

Import-Module 'C:\AtomicRedTeam\invoke-atomicredteam\Invoke-AtomicRedTeam.psd1' -Force
Get-ChildItem $atomics | Select-Object -ExpandProperty Name
net accounts
