import argparse
import json
import pathlib

from lab import RG, WORKSPACE, az


def queries(path):
    blocks = pathlib.Path(path).read_text().split("\n\n")
    for block in blocks:
        lines = block.strip().splitlines()
        title = next((l[3:] for l in lines if l.startswith("// ")), "query")
        body = "\n".join(l for l in lines if not l.startswith("//")).strip()
        if body:
            yield title, body


def main():
    parser = argparse.ArgumentParser(description="Run every query in a .kql hunting file over one time window.")
    parser.add_argument("file")
    parser.add_argument("--start", required=True, help="UTC, such as 2026-12-28T10:00:00Z")
    parser.add_argument("--end", required=True)
    parser.add_argument("--only", type=int, help="run only this query number, counting from 1")
    args = parser.parse_args()

    customer_id = az("monitor", "log-analytics", "workspace", "show", "-g", RG, "-n", WORKSPACE, "--query", "customerId", "-o", "tsv")
    window = f"let start = datetime({args.start}); let end = datetime({args.end});\n"
    for number, (title, body) in enumerate(queries(args.file), 1):
        if args.only and number != args.only:
            continue
        rows = json.loads(az("monitor", "log-analytics", "query", "-w", customer_id, "--analytics-query", window + body, "-o", "json"))
        print(f"\n== {number}. {title} ({len(rows)} rows)")
        for row in rows:
            row.pop("TableName", None)
            print("  " + json.dumps(row, default=str))


if __name__ == "__main__":
    main()
