// Generated from rule.yaml by tools/build_bicep.py. Edit rule.yaml, not this file.

metadata name = 'Command run on a VM through Azure'
metadata severity = 'Medium'
metadata maturity = '2 (tested)'
metadata attack = 'T1651'
metadata test = 'test.sh'

param workspaceName string = 'law-sentinel-lab'

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {
  name: workspaceName
}

resource rule 'Microsoft.SecurityInsights/alertRules@2024-03-01' = {
  scope: workspace
  name: 'd127f754-6a73-483b-8875-319d2c9f50f0'
  kind: 'Scheduled'
  properties: {
    displayName: 'Command run on a VM through Azure'
    description: 'Someone used Azure Run Command to run a script on a virtual machine. It needs no network access to the VM and\nruns as SYSTEM, so an attacker with Azure rights can use it to take over the machine without logging in to it.\nMaturity: level 2, tested.'
    severity: 'Medium'
    enabled: true
    query: '''
let allowed_callers = dynamic([]);
AzureActivity
| where ingestion_time() > ago(5m)
| where Caller !in~ (allowed_callers)
| where OperationNameValue in~ ("MICROSOFT.COMPUTE/VIRTUALMACHINES/RUNCOMMAND/ACTION", "MICROSOFT.COMPUTE/VIRTUALMACHINES/RUNCOMMANDS/WRITE")
| where ActivityStatusValue =~ "Start"
| extend VM = tostring(split(_ResourceId, "/")[-1])
| summarize TimeGenerated = min(TimeGenerated), LastCall = max(TimeGenerated), Calls = count(), Operations = make_set(OperationNameValue)
    by Caller, CallerIpAddress, VM, ResourceId = _ResourceId
| project TimeGenerated, Caller, CallerIpAddress, VM, ResourceId, Calls, LastCall, Operations
'''
    queryFrequency: 'PT5M'
    queryPeriod: 'PT1H'
    triggerOperator: 'GreaterThan'
    triggerThreshold: 0
    suppressionEnabled: false
    suppressionDuration: 'PT1H'
    tactics: [
      'Execution'
    ]
    techniques: [
      'T1651'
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
        entityType: 'IP'
        fieldMappings: [
          {
            identifier: 'Address'
            columnName: 'CallerIpAddress'
          }
        ]
      }
      {
        entityType: 'AzureResource'
        fieldMappings: [
          {
            identifier: 'ResourceId'
            columnName: 'ResourceId'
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
