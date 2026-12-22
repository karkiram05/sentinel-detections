param([string]$Mode = 'run')
$user = 'svc-report'
$share = '\\127.0.0.1\IPC$'
if ($Mode -eq 'cleanup') {
    Remove-SmbMapping -RemotePath $share -Force -ErrorAction SilentlyContinue
    net user $user /delete | Out-Null
    "Deleted $user"
    return
}
$chars = [char[]]'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789'
$password = (-join (1..20 | ForEach-Object { $chars | Get-Random })) + '!9a'
net user $user $password /add | Out-Null
$failed = 0
foreach ($i in 1..8) {
    try { New-SmbMapping -RemotePath $share -UserName $user -Password "wrong-$i" -ErrorAction Stop | Out-Null }
    catch { $failed++ }
}
New-SmbMapping -RemotePath $share -UserName $user -Password $password -ErrorAction Stop | Out-Null
Remove-SmbMapping -RemotePath $share -Force
"Made $failed failed logins and 1 successful login for $user"
