// Generated from rule.yaml by tools/build_bicep.py. Edit rule.yaml, not this file.

metadata name = 'New account added to administrators'
metadata severity = 'High'
metadata maturity = '3 (tuned)'
metadata attack = 'T1136.001, T1098.007'
metadata test = 'test.ps1'

param workspaceName string = 'law-sentinel-lab'

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {
  name: workspaceName
}

resource rule 'Microsoft.SecurityInsights/alertRules@2024-03-01' = {
  scope: workspace
  name: 'a96e0d65-ab5d-474a-a7f6-a47afcdb0083'
  kind: 'Scheduled'
  properties: {
    displayName: 'New account added to administrators'
    description: 'A local account is created and added to the Administrators group within an hour.\nAttackers do this to keep admin access even if the account they broke into is fixed.\nMaturity: level 3, tuned.'
    severity: 'High'
    enabled: true
    query: '''
let created = SecurityEvent
    | where EventID == 4720
    | project CreatedTime = TimeGenerated, Computer, NewAccount = TargetUserName, NewAccountSid = TargetSid, CreatedBy = SubjectUserName;
SecurityEvent
| where EventID == 4732 and TargetSid == "S-1-5-32-544"
| project AddedTime = TimeGenerated, Computer, MemberSid, AddedBy = SubjectUserName
| join kind=inner created on Computer, $left.MemberSid == $right.NewAccountSid
| where AddedTime between (CreatedTime .. (CreatedTime + 1h))
| project TimeGenerated = AddedTime, Computer, NewAccount, NewAccountSid, CreatedBy, AddedBy, CreatedTime
'''
    queryFrequency: 'PT5M'
    queryPeriod: 'PT1H'
    triggerOperator: 'GreaterThan'
    triggerThreshold: 0
    suppressionEnabled: true
    suppressionDuration: 'PT1H'
    tactics: [
      'Persistence'
      'PrivilegeEscalation'
    ]
    techniques: [
      'T1098'
      'T1136'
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
            columnName: 'NewAccount'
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
