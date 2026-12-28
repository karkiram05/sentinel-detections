import argparse
import json
import re
import sys

from lab import DETECTIONS, MATURITY, WORKSPACE, body, load_rule, rule_dirs

HEADER = "// Generated from rule.yaml by tools/build_bicep.py. Edit rule.yaml, not this file.\n"
IDENTIFIER = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")


def literal(value, indent=0):
    pad = "  " * indent
    if isinstance(value, dict):
        if not value:
            return "{}"
        lines = [f"{pad}  {key if IDENTIFIER.match(key) else literal(key)}: {literal(item, indent + 1)}"
                 for key, item in value.items()]
        return "{\n" + "\n".join(lines) + f"\n{pad}}}"
    if isinstance(value, list):
        if not value:
            return "[]"
        return "[\n" + "\n".join(f"{pad}  {literal(item, indent + 1)}" for item in value) + f"\n{pad}]"
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, (int, float)):
        return json.dumps(value)
    if value.endswith("\n") and "'''" not in value:
        return "'''\n" + value + "'''"
    return "'" + value.replace("\\", "\\\\").replace("'", "\\'").replace("\n", "\\n") + "'"


def render(rule_dir):
    rule = load_rule(rule_dir)
    test = next((n for n in ("test.sh", "test.ps1") if (rule_dir / n).is_file()), "none")
    resource = body(rule)
    return HEADER + f"""
metadata name = {literal(rule["name"])}
metadata severity = {literal(rule["severity"])}
metadata maturity = {literal(f'{rule["maturity"]} ({MATURITY[rule["maturity"]]})')}
metadata attack = {literal(", ".join(rule["relevantTechniques"]))}
metadata test = {literal(test)}

param workspaceName string = {literal(WORKSPACE)}

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {{
  name: workspaceName
}}

resource rule 'Microsoft.SecurityInsights/alertRules@2024-03-01' = {{
  scope: workspace
  name: {literal(rule["id"])}
  kind: {literal(resource["kind"])}
  properties: {literal(resource["properties"], 1)}
}}
"""


AUTOMATION = DETECTIONS.parent / "automation" / "tag-lab-incidents.bicep"
AUTOMATION_ID = "6ad75adc-bc11-4c11-8d5e-317e434f571b"


def render_automation():
    rules = "\n".join(f"          '${{workspace.id}}/providers/Microsoft.SecurityInsights/alertRules/{load_rule(d)['id']}'"
                      for d in rule_dirs())
    return HEADER + f"""
metadata name = 'Tag incidents from the detection lab'

param workspaceName string = {literal(WORKSPACE)}

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {{
  name: workspaceName
}}

resource tagLabIncidents 'Microsoft.SecurityInsights/automationRules@2024-03-01' = {{
  scope: workspace
  name: {literal(AUTOMATION_ID)}
  properties: {{
    displayName: 'Tag incidents from the detection lab'
    order: 1
    triggeringLogic: {{
      isEnabled: true
      triggersOn: 'Incidents'
      triggersWhen: 'Created'
      conditions: [
        {{
          conditionType: 'Property'
          conditionProperties: {{
            propertyName: 'IncidentRelatedAnalyticRuleIds'
            operator: 'Contains'
            propertyValues: [
{rules}
            ]
          }}
        }}
      ]
    }}
    actions: [
      {{
        order: 1
        actionType: 'ModifyProperties'
        actionConfiguration: {{
          labels: [
            {{
              labelName: 'detection-lab'
            }}
          ]
        }}
      }}
    ]
  }}
}}
"""


def main():
    parser = argparse.ArgumentParser(description="Write each rule's rule.bicep from its rule.yaml, and the automation rule that tags their incidents.")
    parser.add_argument("rules", nargs="*", help="rule folders or numbers; all rules if left out")
    parser.add_argument("--check", action="store_true", help="fail if any rule.bicep is out of date, change nothing")
    args = parser.parse_args()

    stale = []
    for rule_dir in rule_dirs(args.rules):
        target = rule_dir / "rule.bicep"
        text = render(rule_dir)
        if target.is_file() and target.read_text() == text:
            continue
        if args.check:
            stale.append(rule_dir.name)
        else:
            target.write_text(text)
            print(f"wrote  {target.relative_to(rule_dir.parent.parent)}")
    if not args.rules:
        text = render_automation()
        if not (AUTOMATION.is_file() and AUTOMATION.read_text() == text):
            if args.check:
                stale.append(AUTOMATION.name)
            else:
                AUTOMATION.parent.mkdir(exist_ok=True)
                AUTOMATION.write_text(text)
                print(f"wrote  automation/{AUTOMATION.name}")
    if stale:
        sys.exit(f"out of date, run tools/build_bicep.py: {', '.join(stale)}")


if __name__ == "__main__":
    main()
