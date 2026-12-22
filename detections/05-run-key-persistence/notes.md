# Program set to start at login

**Catches:** A value written under any `Run` or `RunOnce` registry key, in a user's hive or in `HKLM`, recorded by Sysmon event 13. The alert shows the key, the program it points to and the process that wrote it.

**Test:** Atomic Red Team T1547.001, test 1, "Reg Key Run". It adds the value `Atomic Red Team` under `HKCU\Software\Microsoft\Windows\CurrentVersion\Run`.

## What could trigger it by mistake

- Normal software that starts with Windows, such as OneDrive, Teams, Zoom and printer tools, writes these keys when installed or updated.
- RunOnce values written during Windows updates.

Tune by excluding the writing process and value name together for known software.

## How an attacker could avoid it

- Use another autostart location, such as the Startup folder, Winlogon values, services or scheduled tasks. Rule 4 covers tasks.
- Write the key with a tool that Sysmon's config does not record. This lab uses the SwiftOnSecurity config, which records these keys, but a weaker config might not.
