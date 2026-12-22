# Many failed logins, then a success

**Catches:** At least 5 failed logins (event 4625) from one IP address to one account on one machine, followed by a successful login (event 4624) from the same place within 15 minutes.

**Test:** Atomic Red Team has no password guessing test for a standalone Windows machine. Its Windows tests target a domain controller. So `test.ps1` creates a throwaway local account with a random password, makes 8 SMB logins with wrong passwords, then one with the right password, all to `\\127.0.0.1`. It stops at 8 because the VM locks an account after 10 wrong passwords. The cleanup deletes the account.

## What could trigger it by mistake

- A user who forgets a recently changed password and gets it right on the sixth try.
- A service or mapped drive still using an old password, which fails in a loop until someone fixes it, and then succeeds.

A threshold of 5 suits a quiet lab. In a company I would start at 10 to 20 and tune from there.

## How an attacker could avoid it

- Guess slowly, with fewer than 5 tries per hour.
- Spread the guesses over many IP addresses, or try one password against many accounts (password spraying, T1110.003). This rule groups by account and IP, so spraying is missed.
- Log in with a stolen password straight away, with no failures at all.
