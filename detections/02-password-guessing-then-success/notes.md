# Many failed logins, then a success

**Catches:** At least 5 failed logins (event 4625) from one IP address to one account on one machine, followed by a successful login (event 4624) from the same place within 15 minutes.

**Test:** Atomic Red Team has no password guessing test for a standalone Windows machine. Its Windows tests target a domain controller. So `test.ps1` creates a throwaway local account with a random password, calls the Windows `LogonUser` function 8 times with wrong passwords, then once with the right one. These are network logins (logon type 3) from the machine itself, so the source IP shows as `-`. It stops at 8 because the VM locks an account after 10 wrong passwords. The cleanup deletes the account.

My first two versions used `net use` and then `New-SmbMapping` against `\\127.0.0.1`. Both hung inside Run Command (see `docs/what-broke.md`). The first also put the account's password in the command line, where event 4688 logged it in plain text. This version sets the password with `New-LocalUser` and a SecureString, so it never appears in a log.

## What could trigger it by mistake

- A user who forgets a recently changed password and gets it right on the sixth try.
- A service or mapped drive still using an old password, which fails in a loop until someone fixes it, and then succeeds.

A threshold of 5 suits a quiet lab. In a company I would start at 10 to 20 and tune from there.

## How an attacker could avoid it

- Guess slowly, with fewer than 5 tries per hour.
- Spread the guesses over many IP addresses, or try one password against many accounts (password spraying, T1110.003). This rule groups by account and IP, so spraying is missed.
- Log in with a stolen password straight away, with no failures at all.
