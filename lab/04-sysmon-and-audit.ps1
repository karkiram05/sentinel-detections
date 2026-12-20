$ErrorActionPreference = 'Stop'
$dir = 'C:\Tools\Sysmon'
New-Item -ItemType Directory -Force -Path $dir | Out-Null

Invoke-WebRequest 'https://download.sysinternals.com/files/Sysmon.zip' -OutFile "$dir\Sysmon.zip" -UseBasicParsing
Expand-Archive "$dir\Sysmon.zip" -DestinationPath $dir -Force
Invoke-WebRequest 'https://raw.githubusercontent.com/SwiftOnSecurity/sysmon-config/1836897f12fbd6a0a473665ef6abc34a6b497e31/sysmonconfig-export.xml' -OutFile "$dir\sysmonconfig.xml" -UseBasicParsing
& "$dir\Sysmon64.exe" -accepteula -i "$dir\sysmonconfig.xml" | Out-Null

auditpol /set /subcategory:"Process Creation" /success:enable | Out-Null
auditpol /set /subcategory:"Other Object Access Events" /success:enable /failure:enable | Out-Null
auditpol /set /subcategory:"User Account Management" /success:enable /failure:enable | Out-Null
auditpol /set /subcategory:"Security Group Management" /success:enable | Out-Null
reg add 'HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\System\Audit' /v ProcessCreationIncludeCmdLine_Enabled /t REG_DWORD /d 1 /f | Out-Null

Get-Service Sysmon64 | Select-Object Name, Status
auditpol /get /subcategory:"Process Creation","Other Object Access Events","User Account Management","Security Group Management"
