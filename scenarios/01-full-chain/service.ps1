param([string]$Mode = 'run')
$name = 'LabUpdater'
if ($Mode -eq 'cleanup') {
    sc.exe delete $name | Out-Null
    Remove-Item C:\Windows\Temp\labupdater.txt -ErrorAction SilentlyContinue
    "Removed service $name"
    return
}
sc.exe create $name binPath= 'C:\Windows\System32\cmd.exe /c echo lab > C:\Windows\Temp\labupdater.txt' start= auto DisplayName= 'Lab Updater' | Out-Null
"Created service $name, set to start with Windows"
