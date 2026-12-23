import argparse
import json

from lab import RG, WORKSPACE, az, load_rule, rule_dirs


def main():
    parser = argparse.ArgumentParser(description="Replay each rule over a past time window and count the hits. The live-only ingestion_time() filter is dropped.")
    parser.add_argument("--timespan", default="PT1H", help="ISO 8601 duration or start/end interval")
    parser.add_argument("rules", nargs="*", help="rule folders or numbers, such as 06; all rules if left out")
    parser.add_argument("--show", action="store_true", help="print the matching rows")
    args = parser.parse_args()

    customer_id = az("monitor", "log-analytics", "workspace", "show", "-g", RG, "-n", WORKSPACE, "--query", "customerId", "-o", "tsv")
    for rule_dir in rule_dirs(args.rules):
        rule = load_rule(rule_dir)
        query = "\n".join(line for line in rule["query"].splitlines() if "ingestion_time()" not in line)
        rows = json.loads(az("monitor", "log-analytics", "query", "-w", customer_id,
                             "--analytics-query", query, "--timespan", args.timespan, "-o", "json"))
        print(f"{len(rows):>4}  {rule_dir.name}")
        if args.show:
            for row in rows:
                row.pop("TableName", None)
                print("      " + json.dumps(row))


if __name__ == "__main__":
    main()
