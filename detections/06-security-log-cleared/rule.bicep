// Generated from rule.yaml by tools/build_bicep.py. Edit rule.yaml, not this file.

metadata name = 'Security log cleared'
metadata severity = 'High'
metadata maturity = '3 (tuned)'
metadata attack = 'T1685.005'
metadata test = 'test.ps1'

param workspaceName string = 'law-sentinel-lab'

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {
  name: workspaceName
}

resource rule 'Microsoft.SecurityInsights/alertRules@2024-03-01' = {
  scope: workspace
  name: '0a8cf51b-c1c0-4433-b50a-1337674928bd'
  kind: 'Scheduled'
  properties: {
    displayName: 'Security log cleared'
    description: 'Someone cleared the Windows Security log. Attackers do this to erase the record of what they did.\nAdmins almost never need to, so every case is worth a look.\nMaturity: level 3, tuned.'
    severity: 'High'
    enabled: true
    query: '''
SecurityEvent
| where ingestion_time() > ago(5m)
| where EventID == 1102
| extend ClearedBy = strcat(extract(@"<SubjectDomainName>([^<]+)</SubjectDomainName>", 1, tostring(EventData)), @"\", extract(@"<SubjectUserName>([^<]+)</SubjectUserName>", 1, tostring(EventData)))
| extend Account = iff(ClearedBy == @"\", Account, ClearedBy)
| project TimeGenerated, Computer, Account, Activity
'''
    queryFrequency: 'PT5M'
    queryPeriod: 'PT15M'
    triggerOperator: 'GreaterThan'
    triggerThreshold: 0
    suppressionEnabled: false
    suppressionDuration: 'PT1H'
    tactics: [
      'DefenseEvasion'
    ]
    techniques: [
      'T1070'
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
