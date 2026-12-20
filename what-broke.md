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
