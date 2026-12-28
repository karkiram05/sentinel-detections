# Encoded PowerShell command

**Catches:** PowerShell started with `-EncodedCommand` or a short form of it (`-e`, `-ec`, `-enc` and so on), followed by a Base64 string. The rule decodes the string, so the analyst can read the command straight away.

**Test:** Atomic Red Team T1059.001, test 17, "PowerShell Command Execution". It runs `powershell.exe -e` with an encoded `Write-Host "Hello, from PowerShell!"`.

**Missed in the full-chain incident, 28 December 2026:** the event arrived 21 minutes late after the VM had been off for five days, and the rule only looked back 15 minutes. The look-back is now an hour. Replaying the rule against that exact event: 0 matches with 15 minutes, 1 with an hour.

## What could trigger it by mistake

- Management and deployment tools, such as SCCM, Intune scripts and some backup agents, send encoded commands so that quotes survive the trip.
- Admins who encode one-liners to avoid quoting problems in scheduled tasks.

Tune by excluding a known parent process and command together, never the parent process alone.

## How an attacker could avoid it

- Pass the script through a file, standard input or `-Command` with string tricks instead of `-EncodedCommand`.
- Use a renamed copy of `powershell.exe`. The rule checks the file name, so a copy called `update.exe` is missed. Sysmon event 1 records the original file name, which would close this gap.
- Run PowerShell inside another program without starting `powershell.exe` at all.
