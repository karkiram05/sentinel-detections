# Incident report: test attack on my lab computer, 22 December 2026

**This was a planned test.** I attacked my own practice computer on purpose to check that my alarms work. No real attacker was involved, and no real data or other people were affected.

## Summary

On the evening of 22 December I ran five common attacker tricks against `vm-win-lab`, a Windows computer I rent in Microsoft's cloud for practice. Each trick was a small, harmless copy of something real attackers do. All five set off an alarm in Microsoft Sentinel, the security monitoring tool watching that computer, within about 10 minutes. I then removed everything the test had left behind.

I also got one false alarm: a normal login of mine looked like an attack. I fixed that rule the same evening.

## What happened

All times are Danish time.

| Time | What happened |
| --- | --- |
| 20:39 | I logged in to the computer myself by remote desktop. Normal activity |
| 20:48 | **False alarm.** "Program set to start at login" fired because of my own login (see Lessons) |
| 20:58 | Test 1: someone tries 8 wrong passwords for an account called `svc-report`, then gets in |
| 21:00 | Test 2: a hidden PowerShell command runs. PowerShell is the Windows command line, and attackers scramble their commands so people and filters cannot read them |
| 21:02 | Test 3: a new account is created and made an administrator, a way to keep control of the computer |
| 21:05 | Test 4: a program is set to start every time someone logs in, a way to come back after a restart |
| 21:07 | Test 5: a scheduled task is created that runs a program at login, another way to come back |
| 21:08 | Alarms for tests 1, 2 and 3 |
| 21:11 | Alarm for test 4, after I had fixed the false alarm rule |
| 21:11 to 21:14 | I ran tests 2, 4 and 5 again to check the fixed rules. All three fired again |
| 21:16 | Alarm for test 5 |
| 21:23 to 21:26 | Cleanup: removed both test accounts, the scheduled task and the start-up entry |

## How it was found

No one had to be watching. Sentinel checks the computer's logs every 5 minutes with rules I wrote, one rule per trick. When a rule matches, it opens an incident: a case with the evidence attached, ready for someone to look at. The five tests ended up as five incidents, with severity High for the password guessing and the new administrator, and Medium for the rest.

The delay of 6 to 10 minutes comes from two things: logs take a few minutes to reach Sentinel, and each rule only runs every 5 minutes.

## Impact

None. The computer is a practice machine with no real data on it. The "attacks" only did harmless things, like opening the Calculator app. Nothing left the computer.

## Response

Each test has a matching undo step. At 21:23 I ran all five, then checked the computer: the two test accounts are gone, the Administrators group is back to normal, and the scheduled task and start-up entry no longer exist. Sentinel also stayed silent on these rules over two quiet periods (20 December, 20:00 to 22:30, and 22 December before the tests), so the rules are not firing on normal activity.

## Lessons

1. **My own login set off an alarm.** Windows adds a small entry for the keyboard and language bar every time someone logs in, and my rule could not tell it apart from an attacker's start-up entry. I excluded that exact entry. An alarm that goes off for normal use is worse than useless, because people learn to ignore it.
2. **My first test leaked a password into the logs.** Creating the test account with a password typed on the command line meant the password was saved in plain text in Sentinel. The test now sets it in a way that is never written down. The same mistake in a real company would expose real passwords to anyone who can read the logs.
3. **Logs arrive late.** If a rule only looks at the last 5 minutes, it can miss an event that arrives after its check. The rules now look further back while making sure each event is counted only once.
4. **Changing a rule can repeat old alarms.** Updating a rule reset its memory of what it had already reported, so three alarms came twice. Sentinel put the repeats into the same incidents, so this was noise rather than a problem.
5. **What these rules would miss.** An attacker who uses a slow guessing pace, renames PowerShell, or hides a start-up entry somewhere other than the two places I watch would get past them. Each rule's `notes.md` lists these gaps.

## Technical appendix

| Test | ATT&CK | Log source | Rule |
| --- | --- | --- | --- |
| Password guessing, then success | T1110.001 | Security 4625 then 4624 within 15 minutes, 5 or more failures | [02](../detections/02-password-guessing-then-success) |
| Encoded PowerShell | T1059.001 | Security 4688, `-EncodedCommand` and short forms, decoded in the query | [01](../detections/01-encoded-powershell) |
| New local administrator | T1136.001, T1098.007 | Security 4720 joined to 4732 for group `S-1-5-32-544` within 1 hour | [03](../detections/03-new-local-admin) |
| Run key persistence | T1547.001 | Sysmon 13 on `\CurrentVersion\Run\` or `\RunOnce\` | [05](../detections/05-run-key-persistence) |
| Scheduled task | T1053.005 | Security 4698, tasks outside `\Microsoft\` | [04](../detections/04-new-scheduled-task) |

Tests 2 to 5 are Atomic Red Team tests run as SYSTEM through Azure Run Command. Test 1 is my own script using the Windows `LogonUser` function, stopped at 8 tries because the account lockout threshold is 10. Replaying every rule with `detections/check.py` over 20:55 to 21:30 returned exactly one match per rule.
