# Security log cleared

**Catches:** The Windows Security log is cleared (event 1102). Windows writes this event as the first entry of the new, empty log, so it survives the clear itself. The alert shows which account did it.

**Test:** Atomic Red Team T1685.005, test 1, "Clear Logs", with `log_name` set to `Security`. It runs `wevtutil cl Security`. There is nothing to clean up: a cleared log cannot be put back. The events cleared from the VM were already in Sentinel.

**Result, 23 December 2026:** the log was cleared at 11:33:58 UTC by `NT AUTHORITY\SYSTEM`, and Sentinel raised a High incident at 11:39:41. Replaying the rule over the 7 days before the test found nothing. The incident only lists the host as an entity: Sentinel does not create an account entity for SYSTEM, so the account is only in the alert's results.

## ATT&CK ID

ATT&CK v20 moved this behaviour from T1070.001 to T1685.005, so `relevantTechniques` uses the new ID. Sentinel does not know T1685 yet and rejects the rule with "No valid tactic corresponding to the technique T1685", whatever tactic it is given. `sentinelTechniques` sends T1070 to Sentinel instead, which is the parent of the old ID for the same behaviour. When Sentinel catches up, the field can go.

## What could trigger it by mistake

- An admin clearing a full log during troubleshooting. That should be rare and announced in advance, so every alert is worth a question.
- Rebuilding a machine from an image that clears its logs on first boot.

Event 1102 only covers the Security log. Clearing the System or Application log writes event 104 to the System log instead, and the lab does not collect the System log yet.

## How an attacker could avoid it

- Stop the Event Log service or the agent first, so the 1102 event is never sent. A rule that alerts when a machine stops sending logs (the Heartbeat table goes quiet) would cover that.
- Delete single events instead of the whole log, with tools that edit the log file directly. That writes no 1102.
- Clear only the Sysmon or System log, which this rule does not watch.
