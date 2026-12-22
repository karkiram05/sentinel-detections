param([string]$Mode = 'run')
$user = 'svc-report'
if ($Mode -eq 'cleanup') {
    net user $user /delete | Out-Null
    "Deleted $user"
    return
}
$chars = [char[]]'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789'
$password = (-join (1..20 | ForEach-Object { $chars | Get-Random })) + '!9a'
net user $user $password /add | Out-Null
foreach ($i in 1..8) {
    net use \\127.0.0.1\IPC$ /user:$user "wrong-$i" 2>$null | Out-Null
}
net use \\127.0.0.1\IPC$ /user:$user $password | Out-Null
net use \\127.0.0.1\IPC$ /delete | Out-Null
"Made 8 failed logins and 1 successful login for $user"
