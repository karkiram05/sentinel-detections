// Generated from rule.yaml by tools/build_bicep.py. Edit rule.yaml, not this file.

metadata name = 'New Windows service installed'
metadata severity = 'Medium'
metadata maturity = '2 (tested)'
metadata attack = 'T1543.003'
metadata test = 'test.ps1'

param workspaceName string = 'law-sentinel-lab'

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {
  name: workspaceName
}

resource rule 'Microsoft.SecurityInsights/alertRules@2024-03-01' = {
  scope: workspace
  name: '19f8f21f-1233-4c35-9c23-817f51f30387'
  kind: 'Scheduled'
  properties: {
    displayName: 'New Windows service installed'
    description: 'A program is registered as a Windows service, recorded by Sysmon when the service\'s ImagePath is written.\nServices run as SYSTEM and start with Windows, so attackers install them to keep access and to run with full rights.\nMaturity: level 2, tested.'
    severity: 'Medium'
    enabled: true
    query: '''
Event
| where ingestion_time() > ago(5m)
| where Source == "Microsoft-Windows-Sysmon" and EventID == 13
| extend Data = parse_xml(EventData).DataItem.EventData.Data
| mv-apply d = Data on (summarize Fields = make_bag(bag_pack(tostring(d["@Name"]), tostring(d["#text"]))))
| extend TargetObject = tostring(Fields.TargetObject), Details = tostring(Fields.Details), Image = tostring(Fields.Image), User = tostring(Fields.User)
| where TargetObject has @"\CurrentControlSet\Services\" and TargetObject endswith @"\ImagePath"
| extend Service = tostring(split(TargetObject, @"\")[-2])
| project TimeGenerated, Computer, User, Image, Service, ServicePath = Details, TargetObject
'''
    queryFrequency: 'PT5M'
    queryPeriod: 'PT1H'
    triggerOperator: 'GreaterThan'
    triggerThreshold: 0
    suppressionEnabled: false
    suppressionDuration: 'PT1H'
    tactics: [
      'Persistence'
      'PrivilegeEscalation'
    ]
    techniques: [
      'T1543'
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
      {
        entityType: 'Process'
        fieldMappings: [
          {
            identifier: 'CommandLine'
            columnName: 'ServicePath'
          }
        ]
      }
    ]
    incidentConfiguration: {
      createIncident: true
      groupingConfiguration: {
        enabled: true
        reopenClosedIncident: false
        lookbackDuration: 'PT5H'
        matchingMethod: 'AllEntities'
      }
    }
  }
}
