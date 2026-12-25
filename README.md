# sentinel-detections

A small lab for catching attacks in Microsoft Sentinel. I run a safe test attack on my own Windows VM, write a KQL rule that catches it, and keep the evidence here.

## Status

Started 17 December 2026. The lab is running and its logs reach Sentinel (see [lab](lab)). Rules 1 to 5 were tested on 22 December 2026, rule 6 on 23 December and rules 7 and 8 on 25 December: each one caught its test attack and raised an incident. Rules 1 to 6 also stayed quiet during normal use. Rules 7 and 8 read the Activity log, which only reaches the workspace since 25 December, so their quiet-period check is still to do. The [incident report](reports/2026-12-22-lab-test-attack.md) walks through that test in plain language.

| # | Detection | MITRE ATT&CK | Log | Status |
| --- | --- | --- | --- | --- |
| 1 | Encoded PowerShell command | T1059.001 | 4688 | [Tested, fired](detections) |
| 2 | Many failed logins, then a success | T1110.001 | 4625, 4624 | [Tested, fired](detections) |
| 3 | New account added to administrators | T1136.001, T1098.007 | 4720, 4732 | [Tested, fired](detections) |
| 4 | New scheduled task | T1053.005 | 4698 | [Tested, fired](detections) |
| 5 | Program set to start at login | T1547.001 | Sysmon 13 | [Tested, fired](detections) |
| 6 | Security log cleared | T1685.005 | 1102 | [Tested, fired](detections) |
| 7 | Owner role granted in Azure | T1098.003 | AzureActivity | [Fired](detections), quiet check pending |
| 8 | Firewall rule opened to the internet | T1686.001 | AzureActivity | [Fired](detections), quiet check pending |

Technique IDs follow ATT&CK v20.1.

## Repository layout

| Folder or file | What it holds |
| --- | --- |
| [lab](lab) | Scripts that build the Azure lab, with tested results |
| [detections](detections) | One folder per rule: the rule, the test attack, notes and a screenshot of it firing |
| [reports](reports) | Incident reports written after each test |
| [kql-practice](kql-practice) | Queries I used to learn KQL, with sample data and tested results |
| [tools](tools) | Scripts that deploy the rules, run the tests and replay rules over past logs |
| [tests](tests) | Checks on every rule file, run with pytest |
| [.github/workflows](.github/workflows) | The checks that must pass before anything is merged into `main` |
| [docs/what-broke.md](docs/what-broke.md) | Every problem I hit while building, its cause and the fix |

## Checking the rules

```bash
pip install -r requirements.txt
pytest
```

Every pull request runs the same checks in GitHub Actions, builds every `rule.bicep` and scans the whole history for secrets. `main` only accepts changes through a pull request with those checks passing. The actions are pinned to commit SHAs, the downloaded tools are checked against their SHA-256, and the workflow can only read the repository.

Tested on 25 December 2026: [pull request #1](https://github.com/karkiram05/sentinel-detections/pull/1) removed rule 1's ATT&CK ID on purpose. The check failed and GitHub blocked the merge ([screenshot](docs/blocked-pr.png)). A direct push to `main` was refused with "Changes must be made through a pull request".

## When a rule counts as done

1. The test attack ran on the lab VM.
2. The rule fired, and the result is saved here.
3. It stayed quiet during normal use.
4. Known false alarms and ways around it are written down.

## Scope

This is a personal lab, not a production system. Test attacks only run on machines I own.

Built by Ram Karki.
