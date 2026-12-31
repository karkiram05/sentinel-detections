# New Windows service installed

**Catches:** A program registered as a Windows service, seen as Sysmon event 13 writing a service's `ImagePath` under `HKLM\System\CurrentControlSet\Services`. The alert shows the service name and the program it runs.

Windows records new services as event 7045 in the System log and 4697 in the Security log, but this lab collects neither: the System log is not in the data collection rule and 4697 is not audited. Sysmon sees the same change from the registry side, so the rule uses that. The write is always made by `services.exe`, so the alert cannot say who asked for the service. Event 4688 for `sc.exe create`, or for whatever program called the service API, shows that.

**Test:** `test.ps1`, the same script as step 4 of the full-chain scenario. It creates the service `LabUpdater`, set to start with Windows and to run `cmd.exe /c echo lab > C:\Windows\Temp\labupdater.txt`. `test.ps1 cleanup` deletes it.

**Found in the full-chain incident first.** This rule was written because the 28 December incident had no alert for the new service. Replaying it over the seven days before it was written found one match: `LabUpdater` from that incident, and nothing else.
