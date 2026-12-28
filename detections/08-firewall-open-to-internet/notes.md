# Firewall rule opened to the internet

**Catches:** A network security group rule is created or changed to allow inbound traffic from any address: `*`, `0.0.0.0/0`, `::/0`, `Internet` or `Any`. The alert shows who changed it, the rule and the ports.

The Start event of a rule change has no details. The rule's settings are in the `responseBody` of the next event, so the rule reads that and collapses the events of one change into one row.

**Test:** `test.sh`, run from Cloud Shell. It creates a network security group `nsg-open-test` that is not attached to any network card or subnet, so nothing is actually exposed, and adds a rule allowing port 3389 from `*`. `test.sh cleanup` deletes the group.

## ATT&CK ID

ATT&CK v20 moved "disable or modify cloud firewall" from T1562.007 to T1686.001. Sentinel does not know T1686 yet, so `sentinelTechniques` sends T1562, the parent of the old ID, as with rule 6.

**Result, 25 December 2026:** the rule allowing 3389 from `*` was created at 11:06:27 UTC. Sentinel raised a Medium alert at 11:18:47, in the same incident as rule 7. Replaying the rule over the two hours of the test found exactly this one change; deleting the group did not match. Running the test again at 11:20 gave a second alert at 11:23:49.

**Quiet period:** replaying the rule from 25 December 11:30 to 28 December 10:05 UTC found nothing. Moved to maturity level 3.

## What could trigger it by mistake

- A public web server that is meant to accept ports 80 and 443 from everyone. Exclude those ports on known web groups rather than turning the rule off.
- Someone opening a port for a quick test and forgetting to close it. That is exactly what this rule is for.

## How an attacker could avoid it

- Allow a large range such as `0.0.0.0/1` and `128.0.0.0/1`, which covers the internet without matching any of the listed values.
- Add rules inline when creating the whole group (`networkSecurityGroups/write`), which this rule does not read yet.
- Change Azure Firewall or a public IP on a load balancer instead of a network security group.
