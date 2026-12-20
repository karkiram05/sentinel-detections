# sentinel-detections

A small lab for catching attacks in Microsoft Sentinel. I run a safe test attack on my own Windows VM, write a KQL rule that catches it, and keep the evidence here.

## Status

Started 17 December 2026. The lab is running and its logs reach Sentinel (see [lab](lab)). No rules are built yet.

| # | Detection | MITRE ATT&CK | Log | Status |
| --- | --- | --- | --- | --- |
| 1 | Encoded PowerShell command | T1059.001 | Sysmon 1 or 4688 | Planned |
| 2 | Many failed logins, then a success | T1110.001 | 4625, 4624 | Planned |
| 3 | New account added to administrators | T1136.001, T1098.007 | 4720, 4732 | Planned |
| 4 | New scheduled task | T1053.005 | 4698 | Planned |
| 5 | Program set to start at login | T1547.001 | Sysmon 13 | Planned |
| 6 | Security log cleared | T1685.005 | 1102 | Planned |
| 7 | Owner role granted in Azure | T1098.003 | AzureActivity | Planned |
| 8 | Firewall rule opened to the internet | T1686.001 | AzureActivity | Planned |

Technique IDs follow ATT&CK v20.1.

## Repository layout

| Folder or file | What it holds |
| --- | --- |
| [lab](lab) | Scripts that build the Azure lab, with tested results |
| [kql-practice](kql-practice) | Queries I used to learn KQL, with sample data and tested results |
| [what-broke.md](what-broke.md) | Every problem I hit while building, its cause and the fix |

## When a rule counts as done

1. The test attack ran on the lab VM.
2. The rule fired, and the result is saved here.
3. It stayed quiet during normal use.
4. Known false alarms and ways around it are written down.

## Scope

This is a personal lab, not a production system. Test attacks only run on machines I own.

Built by Ram Karki.
