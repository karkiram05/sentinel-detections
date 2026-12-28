import argparse

from build_bicep import AUTOMATION, render, render_automation
from lab import RG, az, rule_dirs


def main():
    parser = argparse.ArgumentParser(description="Deploy rules to Sentinel from their rule.bicep. Redeploying resets a rule's suppression, so name only the rules you changed.")
    parser.add_argument("rules", nargs="*", help="rule folders or numbers, such as 06; all rules if left out")
    parser.add_argument("--automation", action="store_true", help="deploy only the automation rule that tags lab incidents")
    args = parser.parse_args()

    if args.automation:
        if not AUTOMATION.is_file() or AUTOMATION.read_text() != render_automation():
            raise SystemExit(f"{AUTOMATION} is missing or out of date, run tools/build_bicep.py first")
        az("deployment", "group", "create", "-g", RG, "-n", "automation-tag-lab", "-f", str(AUTOMATION), "-o", "none")
        print(f"deployed  automation/{AUTOMATION.name}")
        return

    for rule_dir in rule_dirs(args.rules):
        bicep = rule_dir / "rule.bicep"
        if not bicep.is_file() or bicep.read_text() != render(rule_dir):
            raise SystemExit(f"{bicep} is missing or out of date, run tools/build_bicep.py first")
        az("deployment", "group", "create", "-g", RG, "-n", f"rule-{rule_dir.name[:2]}", "-f", str(bicep), "-o", "none")
        print(f"deployed  {rule_dir.name}")


if __name__ == "__main__":
    main()
