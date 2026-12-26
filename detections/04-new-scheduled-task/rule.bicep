// Generated from rule.yaml by tools/build_bicep.py. Edit rule.yaml, not this file.

metadata name = 'New scheduled task outside the Microsoft folder'
metadata severity = 'Medium'
metadata maturity = '3 (tuned)'
metadata attack = 'T1053.005'
metadata test = 'test.ps1'

param workspaceName string = 'law-sentinel-lab'

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {
  name: workspaceName
}

resource rule 'Microsoft.SecurityInsights/alertRules@2024-03-01' = {
  scope: workspace
  name: 'bd4f65b5-957c-4a37-8fbc-d949a725ebd1'
  kind: 'Scheduled'
  properties: {
    displayName: 'New scheduled task outside the Microsoft folder'
    description: 'A scheduled task is created anywhere except the built-in \\Microsoft\\ task folder.\nAttackers use scheduled tasks to run their code again later or after a restart.\nMaturity: level 3, tuned.'
    severity: 'Medium'
    enabled: true
    query: '''
SecurityEvent
| where ingestion_time() > ago(5m)
| where EventID == 4698
| extend TaskName = extract(@"<Data Name=""TaskName"">([^<]+)</Data>", 1, tostring(EventData))
| where TaskName !startswith @"\Microsoft\"
| extend Command = extract(@"&lt;Command&gt;([^&]+)&lt;/Command&gt;", 1, tostring(EventData))
| extend Account = strcat(extract(@"<Data Name=""SubjectDomainName"">([^<]+)</Data>", 1, tostring(EventData)), @"\", extract(@"<Data Name=""SubjectUserName"">([^<]+)</Data>", 1, tostring(EventData)))
| project TimeGenerated, Computer, Account, TaskName, Command
'''
    queryFrequency: 'PT5M'
    queryPeriod: 'PT15M'
    triggerOperator: 'GreaterThan'
    triggerThreshold: 0
    suppressionEnabled: false
    suppressionDuration: 'PT1H'
    tactics: [
      'Persistence'
      'Execution'
    ]
    techniques: [
      'T1053'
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
