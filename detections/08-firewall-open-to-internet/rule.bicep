// Generated from rule.yaml by tools/build_bicep.py. Edit rule.yaml, not this file.

metadata name = 'Firewall rule opened to the internet'
metadata severity = 'Medium'
metadata maturity = '2 (tested)'
metadata attack = 'T1686.001'
metadata test = 'test.sh'

param workspaceName string = 'law-sentinel-lab'

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {
  name: workspaceName
}

resource rule 'Microsoft.SecurityInsights/alertRules@2024-03-01' = {
  scope: workspace
  name: 'e9cdf836-620c-447c-9373-1b0e09736a4c'
  kind: 'Scheduled'
  properties: {
    displayName: 'Firewall rule opened to the internet'
    description: 'A network security group rule now allows inbound traffic from any address on the internet.\nOne wrong rule like this exposes remote desktop, SSH or a database to the whole world.\nMaturity: level 2, tested.'
    severity: 'Medium'
    enabled: true
    query: '''
let open_sources = dynamic(["*", "0.0.0.0/0", "::/0", "internet", "any"]);
AzureActivity
| where ingestion_time() > ago(5m)
| where OperationNameValue =~ "MICROSOFT.NETWORK/NETWORKSECURITYGROUPS/SECURITYRULES/WRITE"
| extend Rule = parse_json(tostring(Properties_d.responseBody)).properties
| where tostring(Rule.direction) =~ "Inbound" and tostring(Rule.access) =~ "Allow"
| extend Sources = array_concat(pack_array(tostring(Rule.sourceAddressPrefix)), todynamic(Rule.sourceAddressPrefixes))
| mv-expand Source = Sources to typeof(string)
| where tolower(Source) in (open_sources)
| extend Ports = strcat_array(array_concat(pack_array(tostring(Rule.destinationPortRange)), todynamic(Rule.destinationPortRanges)), " ")
| summarize arg_min(TimeGenerated, Caller, Source, Ports) by NsgRule = tostring(Properties_d.entity), CorrelationId
| project TimeGenerated, Caller, NsgRule, Source, Ports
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
      'T1562'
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
            columnName: 'NsgRule'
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
