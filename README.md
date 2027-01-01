# sentinel-detections

[![checks](https://github.com/karkiram05/sentinel-detections/actions/workflows/checks.yml/badge.svg)](https://github.com/karkiram05/sentinel-detections/actions/workflows/checks.yml)
[![deploy](https://github.com/karkiram05/sentinel-detections/actions/workflows/deploy.yml/badge.svg)](https://github.com/karkiram05/sentinel-detections/actions/workflows/deploy.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Detection engineering in Microsoft Sentinel, built and tested end to end. I attack my own Windows machine in Azure, write KQL rules that catch it, prove each rule fires and stays quiet, and ship the rules through a pipeline that stores no secrets.

## The problem

A rule that is never tested is a guess. Many SOC rules have never seen the attack they are meant to catch, fire on normal activity until people ignore them, or were edited by hand in the portal with no record of why. This lab treats a detection like code: every rule has a test attack, saved proof that it fired, a quiet period of normal use, written false alarms and evasions, and it only reaches Sentinel through a reviewed pull request.

## How it works

```mermaid
flowchart LR
    subgraph Azure["Azure: rg-sentinel-lab"]
        VM["Windows VM<br/>Sysmon, audit policy"] -->|Azure Monitor Agent| LAW["Log Analytics"]
        ACT["Activity log"] --> LAW
        LAW --> SEN["Microsoft Sentinel<br/>10 rules"]
        SEN --> INC["Incidents"]
        AUTO["Automation rule"] -->|tag| INC
    end
    subgraph GitHub
        PR["Pull request"] --> CHK["checks"] -->|required| MAIN["main"] --> DEP["deploy"]
    end
    DEP -->|OpenID Connect, no secret| SEN
    DEP --> AUTO
    ATT["Atomic Red Team<br/>and Cloud Shell tests"] --> VM
    ATT --> ACT
```

More detail in [docs/architecture.md](docs/architecture.md).

## Results

| # | Detection | MITRE ATT&CK | Log | Maturity |
| --- | --- | --- | --- | --- |
| 1 | Encoded PowerShell command | T1059.001 | 4688 | 3, tuned |
| 2 | Many failed logins, then a success | T1110.001 | 4625, 4624 | 3, tuned |
| 3 | New account added to administrators | T1136.001, T1098.007 | 4720, 4732 | 3, tuned |
| 4 | New scheduled task | T1053.005 | 4698 | 3, tuned |
| 5 | Program set to start at login | T1547.001 | Sysmon 13 | 3, tuned |
| 6 | Security log cleared | T1685.005 | 1102 | 3, tuned |
| 7 | Owner role granted in Azure | T1098.003 | AzureActivity | 3, tuned |
| 8 | Firewall rule opened to the internet | T1686.001 | AzureActivity | 3, tuned |
| 9 | New Windows service installed | T1543.003 | Sysmon 13 | 2, tested |
| 10 | Command run on a VM through Azure | T1651 | AzureActivity | 2, tested |

Level 3 means the rule fired on its test attack, stayed quiet during normal use, and its false alarms and evasions are written down. Rules 9 and 10 were added on 31 December and have not had their quiet period yet. The levels are defined in [CONTRIBUTING.md](CONTRIBUTING.md). Technique IDs follow ATT&CK v20.1.

- Every rule fired on its own test attack, 3 to 12 minutes after the attack. Each folder in [detections](detections) holds the screenshot and the numbers.
- Replaying the rules over quiet periods found no false alarms after tuning. One false alarm found in testing, Windows' own `ctfmon.exe` login entry, is excluded in rule 5.
- A [four-step attack chain](reports/2026-12-28-full-chain.md) first raised alerts for two of its four steps. Hunting found all four. The report names six gaps, among them a new service and Azure Run Command use that no rule covered, and two bugs in my own rules that only showed up under real conditions.
- After two new rules and the two bug fixes, the same attack was run again on 31 December: **all four steps and the Run Command delivery raised alerts**, 9 to 25 minutes after each step.
- The retest found one more problem, one event raising two alerts, and every rule now groups repeats into one incident.
- A pull request that removed an ATT&CK ID [was blocked](docs/blocked-pr.png), and a direct push to `main` was refused.
- Every merge deploys the changed rules to Sentinel through the pipeline, signed in by the deploy identity, with no secret stored in GitHub.

## Limits

- One Windows Server VM and one subscription. No domain controller, so no Kerberos or Active Directory attacks yet.
- The tests are simulations from Atomic Red Team and my own scripts, run as SYSTEM through Azure Run Command. A real attacker would move between accounts and machines.
- The Windows System log is not collected, so service installs (event 7045) are seen only through Sysmon's registry event, which does not say who asked for the service.
- After a cold start the VM's logs reach Sentinel 15 to 25 minutes late. The rules cope by looking back an hour, but an analyst sees those alerts that much later.
- Rule 9 can still open two incidents for one service install even with grouping on. The cause is not found yet.
- Quiet periods are hours to days of a quiet lab, not months of a busy company network. Real false-alarm rates would be higher.
- Sentinel does not know ATT&CK v20's new IDs T1685 and T1686 yet, so rules 6 and 8 send the old parent IDs to Sentinel.

## Repository layout

| Folder or file | What it holds |
| --- | --- |
| [detections](detections) | One folder per rule: `rule.yaml`, the generated `rule.bicep`, the test attack, notes and a screenshot of it firing |
| [scenarios](scenarios) | Multi-step attacks that test the rules together, with the hunting queries used afterwards |
| [reports](reports) | Incident reports, written for a reader outside IT |
| [automation](automation) | The Sentinel automation rule that tags lab incidents |
| [lab](lab) | Scripts that build the Azure lab, with tested results |
| [tools](tools) | Deploy, test and replay scripts |
| [tests](tests) | Checks on every rule file, run with pytest |
| [.github/workflows](.github/workflows) | `checks` gates every pull request. `deploy` ships changed rules after a merge |
| [docs](docs) | [Architecture](docs/architecture.md), [what broke](docs/what-broke.md), the [TrustGraph scan](docs/trustgraph.md) and the [demo script](docs/demo-script.md) |
| [kql-practice](kql-practice) | Queries I wrote while learning KQL |

## Try it

```bash
pip install -r requirements.txt
pytest                                   # checks every rule file
python3 tools/check.py 02 --timespan P1D --show    # replay a rule over the last day (needs Azure access)
```

Building the lab from scratch takes the scripts in [lab](lab), in order, and about an hour. Every change after that goes through a pull request: [CONTRIBUTING.md](CONTRIBUTING.md) walks through it, and [SECURITY.md](SECURITY.md) lists how the pipeline is protected. [CHANGELOG.md](CHANGELOG.md) has the history, and [docs/what-broke.md](docs/what-broke.md) has every problem I hit and how I fixed it.

## Scope

A personal lab, not a production system. Test attacks only run on machines and resources I own.

Built by Ram Karki.
