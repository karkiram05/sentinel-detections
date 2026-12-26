// Generated from rule.yaml by tools/build_bicep.py. Edit rule.yaml, not this file.

metadata name = 'Owner role granted in Azure'
metadata severity = 'High'
metadata maturity = '2 (tested)'
metadata attack = 'T1098.003'
metadata test = 'test.sh'

param workspaceName string = 'law-sentinel-lab'

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {
  name: workspaceName
}

resource rule 'Microsoft.SecurityInsights/alertRules@2024-03-01' = {
  scope: workspace
  name: '9aa78ecf-caa5-4b1a-b0ed-15843bff4c61'
  kind: 'Scheduled'
  properties: {
    displayName: 'Owner role granted in Azure'
    description: 'Someone gave an account or app the Owner role in Azure. Owner can change anything, including who else has access,\nso attackers grant it to keep control of a subscription.\nMaturity: level 2, tested.'
    severity: 'High'
    enabled: true
    query: '''
let owner_role = "8e3af657-a8ff-443c-a75c-2fe8c4bcb635";
let requests = AzureActivity
    | where OperationNameValue =~ "MICROSOFT.AUTHORIZATION/ROLEASSIGNMENTS/WRITE" and ActivityStatusValue =~ "Start"
    | extend Request = parse_json(tostring(Properties_d.requestbody)).properties
    | where tostring(Request.roleDefinitionId) endswith owner_role
    | project CorrelationId, PrincipalId = tostring(Request.principalId), PrincipalType = tostring(Request.principalType);
AzureActivity
| where ingestion_time() > ago(5m)
| where OperationNameValue =~ "MICROSOFT.AUTHORIZATION/ROLEASSIGNMENTS/WRITE" and ActivityStatusValue =~ "Success"
| join kind=inner requests on CorrelationId
| extend Assignment = tostring(Properties_d.entity)
| extend Scope = extract(@"^(.*)/providers/Microsoft\.Authorization/roleAssignments/", 1, Assignment)
| project TimeGenerated, Caller, PrincipalId, PrincipalType, Scope, Assignment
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
      'T1098'
    ]
    entityMappings: [
      {
        entityType: 'Account'
        fieldMappings: [
          {
            identifier: 'FullName'
            columnName: 'Caller'
          }
        ]
      }
      {
        entityType: 'AzureResource'
        fieldMappings: [
          {
            identifier: 'ResourceId'
            columnName: 'Assignment'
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
