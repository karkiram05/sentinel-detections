param([string]$Mode = 'run')
if ($Mode -eq 'cleanup') { 'Nothing to undo: discovery only reads.'; return }
$commands = 'whoami /groups; net user; net localgroup administrators; Get-NetTCPConnection -State Listen | Select-Object -First 5 LocalPort'
$encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($commands))
powershell.exe -NoProfile -NonInteractive -EncodedCommand $encoded | Out-Null
'Ran encoded discovery commands'
