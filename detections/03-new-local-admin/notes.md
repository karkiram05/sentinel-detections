# New account added to administrators

**Catches:** A local account is created (event 4720) and then added to the built-in Administrators group (event 4732, group SID `S-1-5-32-544`) within an hour. The two events are matched on the new account's SID, not its name.

**Test:** Atomic Red Team T1136.001, test 8, "Create a new Windows admin user". It runs `net user /add` and `net localgroup administrators /add`.

**Fixed after the full-chain incident, 28 December 2026:** the query did not output `TimeGenerated`, so Sentinel dated the alert at the start of its one-hour search window, 43 minutes before the account existed. It now outputs the time the account was added, and `tests/test_rules.py` refuses any rule without `TimeGenerated`.

## What could trigger it by mistake

- An admin setting up a new server, or a new colleague's admin account.
- Break-glass or deployment scripts that create a local admin on purpose.

Each alert should still be checked against a change ticket, so I would not exclude these. A short allowlist of approved account names is the most I would add.

## How an attacker could avoid it

- Add an existing account to Administrators instead of creating a new one. This rule needs both events.
- Wait more than an hour between creating the account and adding it.
- Use a group with admin rights other than the built-in Administrators group, such as Remote Desktop Users plus a privilege escalation.
