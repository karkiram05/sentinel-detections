// Generated from rule.yaml by tools/build_bicep.py. Edit rule.yaml, not this file.

metadata name = 'Program set to start at login'
metadata severity = 'Medium'
metadata maturity = '3 (tuned)'
metadata attack = 'T1547.001'
metadata test = 'test.ps1'

param workspaceName string = 'law-sentinel-lab'

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {
  name: workspaceName
}

resource rule 'Microsoft.SecurityInsights/alertRules@2024-03-01' = {
  scope: workspace
  name: 'e5426d9e-013d-48bb-8011-c155b27499ee'
  kind: 'Scheduled'
  properties: {
    displayName: 'Program set to start at login'
    description: 'A value is written under a Run or RunOnce registry key, which makes Windows start that program at every login.\nThis is one of the oldest and most common ways to survive a restart.\nMaturity: level 3, tuned.'
    severity: 'Medium'
    enabled: true
    query: '''
Event
| where ingestion_time() > ago(5m)
| where Source == "Microsoft-Windows-Sysmon" and EventID == 13
| extend Data = parse_xml(EventData).DataItem.EventData.Data
| mv-apply d = Data on (summarize Fields = make_bag(bag_pack(tostring(d["@Name"]), tostring(d["#text"]))))
| extend TargetObject = tostring(Fields.TargetObject), Details = tostring(Fields.Details), Image = tostring(Fields.Image), User = tostring(Fields.User)
| where TargetObject has_any (@"\CurrentVersion\Run\", @"\CurrentVersion\RunOnce\")
| where not(Image endswith @"\userinit.exe" and TargetObject endswith @"\RunOnce\ctfmon.exe" and Details == "ctfmon.exe /n")
| project TimeGenerated, Computer, User, Image, TargetObject, Details
'''
    queryFrequency: 'PT5M'
    queryPeriod: 'PT15M'
    triggerOperator: 'GreaterThan'
    triggerThreshold: 0
    suppressionEnabled: false
    suppressionDuration: 'PT1H'
    tactics: [
      'Persistence'
    ]
    techniques: [
      'T1547'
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
            columnName: 'User'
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
