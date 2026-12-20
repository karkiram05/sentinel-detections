#!/usr/bin/env bash
set -euo pipefail
RG=rg-sentinel-lab
LAW=law-sentinel-lab
az extension add -n log-analytics --upgrade -o none
WS=$(az monitor log-analytics workspace show -g "$RG" -n "$LAW" --query customerId -o tsv)

run() {
  echo "== $1"
  az monitor log-analytics query -w "$WS" --analytics-query "$2" -o table
}

run "Security events per ID, last hour" \
  "SecurityEvent | where TimeGenerated > ago(1h) | summarize Count = count() by EventID | top 10 by Count"
run "Sysmon events per ID, last hour" \
  "Event | where TimeGenerated > ago(1h) and Source == 'Microsoft-Windows-Sysmon' | summarize Count = count() by EventID"
run "Notepad as event 4688" \
  "SecurityEvent | where TimeGenerated > ago(1h) and EventID == 4688 and NewProcessName endswith 'notepad.exe' | project TimeGenerated, Computer, NewProcessName, ParentProcessName"
run "Notepad as Sysmon event 1" \
  "Event | where TimeGenerated > ago(1h) and Source == 'Microsoft-Windows-Sysmon' and EventID == 1 and RenderedDescription has 'notepad.exe' | project TimeGenerated, Computer, EventID"
