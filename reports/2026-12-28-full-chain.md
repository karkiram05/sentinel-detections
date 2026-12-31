# Incident report: four-step intrusion on the lab computer, 28 December 2026

**This was a planned test.** I attacked my own practice computer, `vm-win-lab`, to see whether my rules catch an attack made of several steps, the way a real one is. No real attacker was involved, and no real data or other people were affected.

## Summary

Someone guessed the password of a service account, used it to look around, created a hidden administrator account, and installed a program that starts with Windows. Sentinel raised two High incidents, both tagged automatically. The other two steps raised no alert: one because no rule covers it, and one because a rule had a bug that only showed up under real conditions. Hunting in the logs afterwards found all four steps. Both bugs are fixed.

**Update, 31 December:** the two missing rules were added and the same attack was run again. This time every step raised an alert, and so did the way the commands arrived. See [Retest after the fixes](#retest-after-the-fixes-31-december).

**Verdict:** if this had been real, it was a confirmed intrusion: one account compromised, two ways back in created, and nothing taken that the logs show.

## What happened

Danish time. The computer had been switched off for five days and was started at 11:06.

| Time | Step | Caught by a rule? |
| --- | --- | --- |
| 11:09:51 | 8 wrong passwords for the account `svc-report`, then a successful login | Yes, rule 2. Incident 10, High |
| 11:12:38 | A hidden, scrambled PowerShell command lists the computer's users, administrators and open network ports | **No.** Rule 1 should have caught it (see below) |
| 11:15:14 | A new account, `T1136.001_Admin`, is created and made an administrator | Yes, rule 3. Incident 11, High |
| 11:17:55 | A new service, `LabUpdater`, is installed and set to start with Windows | **No.** No rule covers it |
| 11:31 to 11:33 | The computer's logs finally reach Sentinel, 16 to 27 minutes late | |
| 11:36 and 11:37 | Incidents 10 and 11 open, and the automation rule tags both `detection-lab` | |
| 12:25 | I investigate, using only Sentinel | |

![Both incidents, found by their tag](2026-12-28-full-chain-incidents.png)

## How it was investigated

I started from the two incidents and worked outwards with eight queries, saved in [investigate.kql](../scenarios/01-full-chain/investigate.kql):

1. **The guessed account.** `svc-report` had 8 failed logins and 1 success in the same second, over the network. That is a script, not a person mistyping.
2. **Programs started by a command shell.** A first look at every program that ran was a long list of Windows housekeeping after five days switched off. Narrowing it to programs started by PowerShell or the command prompt showed the attack plainly: `net user` and `net localgroup administrators` at 11:12, the backdoor account at 11:15, and `sc.exe create LabUpdater` at 11:17.
3. **Account changes.** `svc-report` and `T1136.001_Admin` were both created by the computer's system account, and the second was added to Administrators.
4. **The service.** Sysmon recorded `services.exe` registering `LabUpdater` to run `cmd.exe` at every start. A legitimate updater would run its own program from its own folder, not a command prompt.
5. **How the commands got there.** Every step was started by Azure's Run Command, and the Activity log recorded four Run Command calls on the computer between 11:09 and 11:17.

## What I would do to contain it

1. Cut the computer off the network, except for the investigation, using a network rule or Defender's isolation.
2. Disable `svc-report` and `T1136.001_Admin`, and change the password of every account that shared the guessed one.
3. Delete the `LabUpdater` service and check what it was meant to start.
4. Search every other computer for the same two accounts and the same service.
5. Keep the logs, then rebuild the computer instead of trusting a cleaned one.

On the lab computer I did steps 2 and 3 with the scenario's cleanup, and checked afterwards: only `labadmin` is left in Administrators, and the service is gone.

## What the rules missed

1. **The new service, step 4.** No rule watches for new services, and the Windows System log, which records every new service as event 7045, is not collected. Hunting found it in two places that are collected: the `sc.exe create` command (event 4688) and Sysmon's registry event for the service's program. **Fix:** a rule on Sysmon registry writes to `...\Services\*\ImagePath`, with known installers excluded. It needs a quiet period first, because software updates create services too. **Done 31 December:** [rule 9](../detections/09-new-service-installed). Replaying it over the seven days before found only this service.
2. **The scrambled PowerShell, step 2, which rule 1 should have caught.** After five days switched off, the computer's logs arrived 16 to 27 minutes late while the agent caught up. Rule 1 only looked 15 minutes back, so by the time this event arrived, it was already too old for the rule. Rules 2 and 3 look back an hour, which is why they still fired. **Fixed:** rules 1, 4, 5, 6 and 8 now look back an hour. Replaying rule 1 against this exact late event finds nothing with a 15-minute window and catches it with a 1-hour window.
3. **The wrong time on incident 11.** Its alert said the attack started at 10:31, before it happened. Rule 3 did not hand Sentinel the event's own time, so Sentinel used the start of the rule's search window instead. **Fixed:** rule 3 now reports the time the account was added, and a new test refuses any rule that leaves the event time out.
4. **Discovery on its own.** `whoami` and `net user` raise no alert unless they are hidden in scrambled PowerShell. They are too common to alert on one by one. A better rule would look for several of them from one account within a few minutes.
5. **How the commands reached the machine.** Every step arrived through Azure Run Command, which runs scripts as SYSTEM on a VM without logging in. Anyone with enough Azure access can do the same (ATT&CK T1651). The Activity log recorded all four calls, but no rule looks at them. **Fix:** a rule on `RUNCOMMAND/ACTION` from accounts that are not on a short allowed list. In this lab I am the one using Run Command, so the allowed list stays empty and the rule fires on every test. **Done 31 December:** [rule 10](../detections/10-azure-run-command).
6. **Two separate incidents for one attack.** Sentinel did not join incidents 10 and 11. The shared tag and the same computer made them easy to connect by hand, but a person had to do it.

## Retest after the fixes, 31 December

Same four steps, same order, two minutes apart, on the same computer, again started from cold. Rules 9 and 10 were deployed just before.

| Step | Time (UTC) | 28 December | 31 December | Minutes from step to alert |
| --- | --- | --- | --- | --- |
| How the commands arrived: Run Command | 09:36:55 | No rule | Rule 10, incident 12 | 9 |
| 1. Guessed password, then login | 09:37:08 | Rule 2 | Rule 2, incident 14 | 25 |
| 2. Scrambled PowerShell | 09:39:34 | **Missed** (late logs) | Rule 1, incident 15 | 22 |
| 3. Backdoor admin account | 09:42:10 | Rule 3 | Rule 3, incident 16 | 20 |
| 4. New service `LabUpdater` | 09:44:51 | **Missed** (no rule) | Rule 9, incident 13 | 17 |

- **Five of five caught,** against two of four before. Every incident carried the `detection-lab` tag.
- **The cloud side was fastest.** The Activity log reached Sentinel within minutes, so rule 10 raised the first alert at 09:46, before a single log from the computer had arrived. In a real attack through a stolen Azure account, that is the alert an analyst would see first.
- **The computer's logs were late again.** Nothing arrived from it for 23 minutes after the cold start, then everything at once at 09:59. Every rule now looks back an hour, so all four still matched.
- **Two new problems.** One event raised two alerts, and once two incidents: the service step opened incident 13 at 10:01 and incident 17 at 10:05. Every rule now groups alerts with the same entities into one incident. The alert for the service names the computer but no account, because Windows' service manager writes the registry value, not the person who asked for the service. The account is in the `sc.exe create` process event, which a triage step has to join in.
- **Still missing:** the discovery commands on their own, and one incident joining all five alerts. Sentinel's own Fusion engine joined rules 7 and 8 into one incident on 25 December, but did not join these.

## Lessons

- A test right after a deploy is the easy case. The hard case is a computer that has been off, a backlog of logs, and a rule with a short memory. Every rule now looks back at least an hour.
- Hunting caught what the rules missed, but only because Sysmon and process logging were already on. Collecting the right logs matters more than writing more rules.
- Two of four steps raised alerts the first time and all of them after the fixes. That is what this lab is for: finding the gaps before an attacker does, then proving they are closed.

## Technical appendix

| Step | ATT&CK | Evidence |
| --- | --- | --- |
| 1 | T1110.001 | 4625 ×8, 4624 type 3, `svc-report`, 10:09:51 UTC |
| 2 | T1059.001, T1087.001, T1069.001 | 4688 `powershell.exe -NoProfile -NonInteractive -EncodedCommand`, 10:12:38 UTC, ingested 10:33:32 |
| 3 | T1136.001, T1098.007 | 4720 and 4732 to `S-1-5-32-544`, `T1136.001_Admin`, 10:15:14 UTC |
| 4 | T1543.003 | 4688 `sc.exe create LabUpdater`; Sysmon 13 `HKLM\System\CurrentControlSet\Services\LabUpdater\ImagePath`, 10:17:55 UTC |

All four steps ran as SYSTEM through Azure Run Command (Activity log: four `RUNCOMMAND/ACTION` calls, 10:09:29 to 10:17:36 UTC): [scenarios/01-full-chain](../scenarios/01-full-chain). Alerts at 10:36:23 and 10:37:04 UTC. Automation rule: [automation/tag-lab-incidents.bicep](../automation/tag-lab-incidents.bicep).
