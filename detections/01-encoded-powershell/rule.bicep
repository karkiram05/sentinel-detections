// Generated from rule.yaml by tools/build_bicep.py. Edit rule.yaml, not this file.

metadata name = 'Encoded PowerShell command'
metadata severity = 'Medium'
metadata maturity = '3 (tuned)'
metadata attack = 'T1059.001'
metadata test = 'test.ps1'

param workspaceName string = 'law-sentinel-lab'

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {
  name: workspaceName
}

resource rule 'Microsoft.SecurityInsights/alertRules@2024-03-01' = {
  scope: workspace
  name: 'bae709e6-9cbd-4f8f-9f6e-0139004da8e6'
  kind: 'Scheduled'
  properties: {
    displayName: 'Encoded PowerShell command'
    description: 'PowerShell started with -EncodedCommand or one of its short forms, such as -e or -enc.\nAttackers encode commands to hide them from people and from simple keyword filters.\nMaturity: level 3, tuned.'
    severity: 'Medium'
    enabled: true
    query: '''
SecurityEvent
| where ingestion_time() > ago(5m)
| where EventID == 4688
| where NewProcessName has_any (@"\powershell.exe", @"\pwsh.exe")
| where CommandLine matches regex @"(?i)\s[-/]e(c|nc?o?d?e?d?c?o?m?m?a?n?d?)?\s+[A-Za-z0-9+/]{16,}={0,2}"
| extend Encoded = extract(@"([A-Za-z0-9+/]{16,}={0,2})\s*$", 1, CommandLine)
| extend Decoded = replace_string(base64_decode_tostring(Encoded), "\u0000", "")
| project TimeGenerated, Computer, Account, ParentProcessName, NewProcessName, CommandLine, Decoded
'''
    queryFrequency: 'PT5M'
    queryPeriod: 'PT15M'
    triggerOperator: 'GreaterThan'
    triggerThreshold: 0
    suppressionEnabled: false
    suppressionDuration: 'PT1H'
    tactics: [
      'Execution'
    ]
    techniques: [
      'T1059'
    ]
    entityMappings: [
      {
        entityType: 'Host'
        fieldMappings: [
          {
            identifier: 'FullName'
            columnName: 'Computer'
          }
        ]
      }
      {
        entityType: 'Account'
        fieldMappings: [
          {
            identifier: 'FullName'
            columnName: 'Account'
          }
        ]
      }
    ]
    incidentConfiguration: {
      createIncident: true
      groupingConfiguration: {
        enabled: false
        reopenClosedIncident: false
        lookbackDuration: 'PT5H'
        matchingMethod: 'AllEntities'
      }
    }
  }
}
