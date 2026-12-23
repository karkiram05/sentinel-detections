# Detections

One folder per rule. Each folder holds:

| File | What it is |
| --- | --- |
| `rule.yaml` | The Sentinel scheduled rule: query, schedule, severity, ATT&CK mapping and entities |
| `test.ps1` | The attack that should trigger it. `-Mode cleanup` undoes it |
| `notes.md` | What it catches, what could trigger it by mistake, and how an attacker could avoid it |
| `fired.png` | The rule's incident in Sentinel after the test |

## Running them

See [tools](../tools) for deploying, testing and replaying rules. The Atomic Red Team tests need Invoke-AtomicRedTeam on the VM first: `lab/07-install-atomic.ps1` installs it, with the atomics pinned to one commit.

`tests/test_rules.py` checks every folder before a deploy: all four files present, valid metadata, a schedule that makes sense, and every mapped entity column in the query's output.

## Technique IDs

`relevantTechniques` follows ATT&CK v20.1. Sentinel's own list sometimes lags behind, so a rule can add `sentinelTechniques` with the ID Sentinel accepts. Only rule 6 needs it.

## Late logs

Logs reach the workspace a few minutes after they happen. A rule that runs every 5 minutes and only looks back 5 minutes would miss any event that arrives late. Rules 1, 4, 5 and 6 look back 15 minutes but only count events that arrived in the last 5, using `ingestion_time()`, so each event is seen once. Rules 2 and 3 look back an hour and use a one-hour suppression instead.
