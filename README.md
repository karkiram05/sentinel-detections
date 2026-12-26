# sentinel-detections

[![checks](https://github.com/karkiram05/sentinel-detections/actions/workflows/checks.yml/badge.svg)](https://github.com/karkiram05/sentinel-detections/actions/workflows/checks.yml)
[![deploy](https://github.com/karkiram05/sentinel-detections/actions/workflows/deploy.yml/badge.svg)](https://github.com/karkiram05/sentinel-detections/actions/workflows/deploy.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A small lab for catching attacks in Microsoft Sentinel. I run a safe test attack on my own Windows VM, write a KQL rule that catches it, and keep the evidence here. Rules go live in Sentinel through a pull request and a deploy pipeline that stores no secrets. See [how it fits together](docs/architecture.md).

## Status

Started 17 December 2026. The lab is running and its logs reach Sentinel (see [lab](lab)). Rules 1 to 5 were tested on 22 December 2026, rule 6 on 23 December and rules 7 and 8 on 25 December: each one caught its test attack and raised an incident. Rules 1 to 6 also stayed quiet during normal use. Rules 7 and 8 read the Activity log, which only reaches the workspace since 25 December, so their quiet-period check is still to do. The [incident report](reports/2026-12-22-lab-test-attack.md) walks through that test in plain language.

| # | Detection | MITRE ATT&CK | Log | Maturity |
| --- | --- | --- | --- | --- |
| 1 | Encoded PowerShell command | T1059.001 | 4688 | 3, tuned |
| 2 | Many failed logins, then a success | T1110.001 | 4625, 4624 | 3, tuned |
| 3 | New account added to administrators | T1136.001, T1098.007 | 4720, 4732 | 3, tuned |
| 4 | New scheduled task | T1053.005 | 4698 | 3, tuned |
| 5 | Program set to start at login | T1547.001 | Sysmon 13 | 3, tuned |
| 6 | Security log cleared | T1685.005 | 1102 | 3, tuned |
| 7 | Owner role granted in Azure | T1098.003 | AzureActivity | 2, tested |
| 8 | Firewall rule opened to the internet | T1686.001 | AzureActivity | 2, tested |

Level 2 means the rule fired on its test attack. Level 3 means it also stayed quiet during normal use and its false alarms and evasions are written down. The levels are defined in [CONTRIBUTING.md](CONTRIBUTING.md). Each rule's folder in [detections](detections) holds its evidence.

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
| [.github/workflows](.github/workflows) | `checks` must pass before anything is merged into `main`. `deploy` ships changed rules to Sentinel after a merge |
| [docs](docs) | [Architecture](docs/architecture.md), [what broke](docs/what-broke.md) and the [TrustGraph scan](docs/trustgraph.md) |

## Checking the rules

```bash
pip install -r requirements.txt
pytest
```

Every pull request runs the same checks in GitHub Actions, builds every `rule.bicep` and scans the whole history for secrets. `main` only accepts changes through a pull request with those checks passing. The actions are pinned to commit SHAs, the downloaded tools are checked against their SHA-256, and the workflow can only read the repository.

Tested on 25 December 2026: [pull request #1](https://github.com/karkiram05/sentinel-detections/pull/1) removed rule 1's ATT&CK ID on purpose. The check failed and GitHub blocked the merge ([screenshot](docs/blocked-pr.png)). A direct push to `main` was refused with "Changes must be made through a pull request".

## Deploying

A merge into `main` that changes a rule runs `deploy`. It signs in to Azure with OpenID Connect as a managed identity that only holds Microsoft Sentinel Contributor on the lab resource group, and deploys only the rules that changed. No password, key or token is stored in GitHub: the three repository variables are IDs, not secrets. [SECURITY.md](SECURITY.md) lists the rest of the protections.

Tested on 26 December 2026: merging [pull request #3](https://github.com/karkiram05/sentinel-detections/pull/3) changed all eight rules, and `deploy` updated each of them in Sentinel between 11:10 and 11:15 UTC. The Activity log shows every deployment made by the deploy identity, not by my account. The repository has no secrets.

## Working on it

[CONTRIBUTING.md](CONTRIBUTING.md) explains how to change a rule, from branch to Sentinel. [CHANGELOG.md](CHANGELOG.md) lists what changed day by day.

## Scope

This is a personal lab, not a production system. Test attacks only run on machines I own.

Built by Ram Karki.
