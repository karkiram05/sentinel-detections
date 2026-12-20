Start-Process notepad.exe
Start-Sleep -Seconds 3
Stop-Process -Name notepad -Force
"Notepad started and stopped at $((Get-Date).ToUniversalTime().ToString('u'))"
