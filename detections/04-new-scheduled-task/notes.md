# New scheduled task outside the Microsoft folder

**Catches:** A scheduled task is created (event 4698) anywhere except the built-in `\Microsoft\` task folder. The alert shows the task name and the command it runs.

**Test:** Atomic Red Team T1053.005, test 2, "Scheduled task Local". It runs `SCHTASKS /Create /SC ONCE /TN spawn /TR cmd.exe`.

Event 4698 is only written when the audit policy "Other Object Access Events" is on. `lab/04-sysmon-and-audit.ps1` turns it on.

## What could trigger it by mistake

- Software installers and updaters, such as browsers, Adobe products and GPU drivers, which create their own update tasks.
- Admins scheduling maintenance scripts.

Tune by excluding known task names together with the account that created them.

## How an attacker could avoid it

- Name the task under `\Microsoft\Windows\` so it looks built-in. This rule then ignores it. A follow-up rule should look at the command too.
- Change an existing task (event 4702) instead of creating a new one.
- Create the task directly in the registry, which skips event 4698 ("ghost task", Atomic T1053.005 test 10).
