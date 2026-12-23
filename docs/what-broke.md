# What broke

Problems I ran into while building this lab, and how I solved them.

| Date | Problem | Cause | Fix |
| --- | --- | --- | --- |
| 17 Dec 2026 | Two MITRE technique IDs in my plan were out of date | ATT&CK replaced T1070.001 and T1562.007 | Switched to T1685.005 and T1686.001 |
| 17 Dec 2026 | My Azure subscription only allows certain regions | A region policy denies everything else | Will deploy the whole lab in Sweden Central |
| 20 Dec 2026 | Turning on Sentinel failed with `MissingSubscriptionRegistration` | The subscription was not registered for `Microsoft.OperationsManagement` | Registered it. The workspace script now registers every provider it needs first |
| 20 Dec 2026 | `Standard_B2s` was not offered in Sweden Central | The old B-series sizes are retired there | Listed the sizes with no restrictions and used `Standard_B2als_v2` |
| 20 Dec 2026 | The Sysmon config download returned 404, but `az vm run-command` still reported success | sysmon-modular no longer keeps a built config in the repo, and Run Command does not pass on the script's failure | Switched to the SwiftOnSecurity config pinned to one commit. I now read the Run Command output instead of trusting the exit code |
| 20 Dec 2026 | My first Notepad test never reached Sentinel | I ran it before the agent had started collecting. The agent does not send events from before it began | Ran the test again once data was arriving |
| 20 Dec 2026 | The Windows Server 2022 image showed a deprecation warning | The image will be blocked for new VMs after 1 February 2027 | Kept it for now. The next rebuild uses Windows Server 2025 |
| 22 Dec 2026 | The VM would not start: `AllocationFailed` | Azure had no free capacity for `Standard_B2als_v2` in Sweden Central at that moment | Tried again a minute later and it started. The fallback is to resize to another small size |
| 22 Dec 2026 | My password guessing test hung twice and blocked every other command | After a wrong password, `net use` waits for someone to type new credentials, and Run Command has no keyboard. My second try, `New-SmbMapping` to the same machine with other credentials, hung too. Azure runs one VM extension task at a time, so even a restart queued behind it | Ended the stuck processes from a remote desktop session. Rewrote the test to call the Windows `LogonUser` function directly, which needs no network and cannot prompt |
| 22 Dec 2026 | The test account's password showed up in plain text in Sentinel | `net user <name> <password> /add` puts the password in the command line, and event 4688 records every command line | The test now sets the password with `New-LocalUser` and a SecureString. Real scripts should never pass secrets as arguments |
| 22 Dec 2026 | The Atomic scheduled task test failed with "No mapping between account names and security IDs was done" | Atomic T1053.005 test 2 creates the task for the logged-in user. Run Command runs as SYSTEM, which has no such user | Switched to test 4, which registers the task for the Administrators group and works as SYSTEM |
| 22 Dec 2026 | The scheduled task alert had an empty Account column | For event 4698 the agent leaves `Account` and `SubjectUserName` empty. The names are only inside the raw `EventData` XML | The rule now pulls `SubjectDomainName` and `SubjectUserName` out of `EventData` |
| 22 Dec 2026 | The Run key rule fired when I logged in by remote desktop | Windows writes `ctfmon.exe` to a RunOnce key at every interactive login. That is normal, not persistence | Excluded that one value, written by `userinit.exe`. Rechecked a quiet window with a login in it: zero hits |
| 22 Dec 2026 | Three rules fired a second time for attacks they had already reported | Redeploying a rule resets its suppression timer, so the same events were alerted on again | Only redeploy between test runs. Sentinel grouped the repeats into the existing incidents, so nothing was lost |
