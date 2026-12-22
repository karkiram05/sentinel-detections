param([string]$Mode = 'run')
$user = 'svc-report'
if ($Mode -eq 'cleanup') {
    Remove-LocalUser -Name $user -ErrorAction SilentlyContinue
    "Deleted $user"
    return
}

Add-Type -Namespace Lab -Name Native -MemberDefinition @'
[DllImport("advapi32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
public static extern bool LogonUser(string user, string domain, string password, int logonType, int provider, out IntPtr token);
[DllImport("kernel32.dll")]
public static extern bool CloseHandle(IntPtr handle);
'@

$chars = [char[]]'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789'
$password = (-join (1..20 | ForEach-Object { $chars | Get-Random })) + '!9a'
$secure = ConvertTo-SecureString $password -AsPlainText -Force
if (Get-LocalUser -Name $user -ErrorAction SilentlyContinue) {
    Set-LocalUser -Name $user -Password $secure
} else {
    New-LocalUser -Name $user -Password $secure -PasswordNeverExpires | Out-Null
}

$network = 3
$token = [IntPtr]::Zero
$failed = 0
foreach ($i in 1..8) {
    if (-not [Lab.Native]::LogonUser($user, '.', "wrong-$i", $network, 0, [ref]$token)) { $failed++ }
}
$ok = [Lab.Native]::LogonUser($user, '.', $password, $network, 0, [ref]$token)
if ($ok) { [void][Lab.Native]::CloseHandle($token) }
"Made $failed failed logins and $([int]$ok) successful login for $user"
