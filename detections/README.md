# Detections

One folder per rule. Each folder holds:

| File | What it is |
| --- | --- |
| `rule.yaml` | The Sentinel scheduled rule: query, schedule, severity, ATT&CK mapping and entities |
| `test.ps1` | The attack that should trigger it. `-Mode cleanup` undoes it |
| `notes.md` | What it catches, what could trigger it by mistake, and how an attacker could avoid it |
| `fired.png` | The rule's incident in Sentinel after the test |

## Tools

All three run from Azure Cloud Shell, at the root of the repo.

| Command | What it does |
| --- | --- |
| `python3 detections/deploy.py` | Creates or updates every rule in Sentinel from its `rule.yaml` |
| `./detections/run-tests.sh` | Runs every `test.ps1` on the lab VM, one a minute. `./detections/run-tests.sh cleanup` undoes them |
| `python3 detections/check.py --timespan <start>/<end> --show` | Replays every rule over a past window and lists what it would have caught |

The Atomic Red Team tests need Invoke-AtomicRedTeam on the VM first. `lab/07-install-atomic.ps1` installs it, with the atomics pinned to one commit.

## Late logs

Logs reach the workspace a few minutes after they happen. A rule that runs every 5 minutes and only looks back 5 minutes would miss any event that arrives late. Rules 1, 4 and 5 now look back 15 minutes but only count events that arrived in the last 5, using `ingestion_time()`, so each event is seen once. Rules 2 and 3 look back an hour and use a one-hour suppression instead.
