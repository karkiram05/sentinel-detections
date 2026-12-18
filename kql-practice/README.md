# KQL practice

The seven KQL operators I use most, practised on a small made-up Windows login log before the real lab exists.

## How to run

1. Open any KQL editor, such as [KC7](https://kc7cyber.com) or the free [Azure Data Explorer](https://dataexplorer.azure.com) cluster.
2. Paste `sample-logins.kql`.
3. Paste one query from `day2-operators.kql` directly under it, with no blank line between, and run it.

## The sample data

13 logins on 17 December 2026. Event 4624 is a successful login and 4625 a failed one. The story: someone at 203.0.113.50 fails six times against SRV01, then gets in as `admin` over Remote Desktop (logon type 10). The other failures are normal typos.

The IP addresses come from ranges reserved for documentation, so none of them are real.

## Results

Each query was run on 18 December 2026 and gave these results.

| # | Operator | Question | Result |
| --- | --- | --- | --- |
| 1 | `where` | Which logins failed? | 9 rows |
| 2 | `project` | Same, with only time, account and IP | 9 rows, 3 columns |
| 3 | `extend` | Add Success or Failed in words | 13 rows, 4 Success and 9 Failed |
| 4 | `summarize` | Failed logins per IP | 203.0.113.50 has 6, three others have 1 |
| 5 | `bin` | Failed logins per 30 minutes | 09:00 has 6, 09:30 has 1, 10:00 has 2 |
| 6 | `let` | Which IPs failed at least 3 times? | 203.0.113.50 |
| 7 | `join` | Which noisy IP then logged in? | `admin` on SRV01 at 09:14, logon type 10 |

## Limits

- Query 7 counts failures over the whole log. A real rule needs a time window, or an IP that failed last week and logged in today would match.
- `bob` failed once and then logged in from 10.0.0.22. The threshold of 3 ignores that on purpose, because one typo is normal.
- This data is made up. Real `SecurityEvent` rows in Sentinel use the same event IDs but have many more columns.
