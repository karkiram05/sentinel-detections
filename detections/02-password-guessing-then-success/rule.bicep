// Generated from rule.yaml by tools/build_bicep.py. Edit rule.yaml, not this file.

metadata name = 'Many failed logins, then a success'
metadata severity = 'High'
metadata maturity = '3 (tuned)'
metadata attack = 'T1110.001'
metadata test = 'test.ps1'

param workspaceName string = 'law-sentinel-lab'

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {
  name: workspaceName
}

resource rule 'Microsoft.SecurityInsights/alertRules@2024-03-01' = {
  scope: workspace
  name: 'b3fc4b6a-7c59-4c6d-852a-3612d654a8f5'
  kind: 'Scheduled'
  properties: {
    displayName: 'Many failed logins, then a success'
    description: 'One source IP fails to log in to the same account several times, then succeeds within 15 minutes.\nThis is what a password guess that worked looks like.\nMaturity: level 3, tuned.'
    severity: 'High'
    enabled: true
    query: '''
let threshold = 5;
let failed = SecurityEvent
    | where EventID == 4625
    | summarize Failures = count(), FirstFail = min(TimeGenerated), LastFail = max(TimeGenerated)
        by TargetAccount = tolower(TargetUserName), IpAddress, Computer
    | where Failures >= threshold;
SecurityEvent
| where EventID == 4624
| extend TargetAccount = tolower(TargetUserName)
| join kind=inner failed on TargetAccount, IpAddress, Computer
| where TimeGenerated between (LastFail .. (LastFail + 15m))
| project TimeGenerated, Computer, TargetAccount, IpAddress, LogonType, Failures, FirstFail, LastFail
'''
    queryFrequency: 'PT5M'
    queryPeriod: 'PT1H'
    triggerOperator: 'GreaterThan'
    triggerThreshold: 0
    suppressionEnabled: true
    suppressionDuration: 'PT1H'
    tactics: [
      'CredentialAccess'
    ]
    techniques: [
      'T1110'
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
            identifier: 'Name'
            columnName: 'TargetAccount'
          }
        ]
      }
      {
        entityType: 'IP'
        fieldMappings: [
          {
            identifier: 'Address'
            columnName: 'IpAddress'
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
