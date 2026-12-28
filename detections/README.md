# Detections

One folder per rule. Each folder holds:

| File | What it is |
| --- | --- |
| `rule.yaml` | The Sentinel scheduled rule: query, schedule, severity, ATT&CK mapping and entities. This is the file to edit |
| `rule.bicep` | The same rule as a Bicep template, generated from `rule.yaml` by `tools/build_bicep.py`. This is what gets deployed |
| `test.ps1` or `test.sh` | The attack that should trigger it: `test.ps1` runs on the lab VM, `test.sh` runs against Azure from Cloud Shell. Cleanup mode undoes it |
| `notes.md` | What it catches, what could trigger it by mistake, and how an attacker could avoid it |
| `fired.png` | The rule's incident in Sentinel after the test |

## Maturity

Each `rule.yaml` has a `maturity` level from 1 (draft) to 3 (tuned), defined in [CONTRIBUTING.md](../CONTRIBUTING.md). The tests refuse a level that the folder's evidence does not back up.

## Running them

See [tools](../tools) for deploying, testing and replaying rules. The Atomic Red Team tests need Invoke-AtomicRedTeam on the VM first: `lab/07-install-atomic.ps1` installs it, with the atomics pinned to one commit.

`tests/test_rules.py` checks every folder before a deploy: all files present, valid metadata with at least one ATT&CK ID, a schedule that makes sense, every mapped entity column in the query's output, and a `rule.bicep` that matches `rule.yaml`. GitHub Actions runs it on every pull request.

## Technique IDs

`relevantTechniques` follows ATT&CK v20.1. Sentinel's own list sometimes lags behind, so a rule can add `sentinelTechniques` with the ID Sentinel accepts. Rules 6 and 8 need it.

## Late logs

Logs reach the workspace a few minutes after they happen, and much later when a machine has been switched off. On 28 December, after five days off, events arrived 16 to 27 minutes late while the agent caught up. Rule 1 looked back only 15 minutes and missed an encoded PowerShell command because of it ([report](../reports/2026-12-28-full-chain.md)).

Every rule now looks back an hour. Rules 1, 4, 5, 6 and 8 also only alert on events that arrived in the last 5 minutes (`ingestion_time()`), so a late event is caught once and not reported twice. Rules 2, 3 and 7 join two events and use a one-hour suppression instead.
