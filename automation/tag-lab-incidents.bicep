// Generated from rule.yaml by tools/build_bicep.py. Edit rule.yaml, not this file.

metadata name = 'Tag incidents from the detection lab'

param workspaceName string = 'law-sentinel-lab'

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {
  name: workspaceName
}

resource tagLabIncidents 'Microsoft.SecurityInsights/automationRules@2024-03-01' = {
  scope: workspace
  name: '6ad75adc-bc11-4c11-8d5e-317e434f571b'
  properties: {
    displayName: 'Tag incidents from the detection lab'
    order: 1
    triggeringLogic: {
      isEnabled: true
      triggersOn: 'Incidents'
      triggersWhen: 'Created'
      conditions: [
        {
          conditionType: 'Property'
          conditionProperties: {
            propertyName: 'IncidentRelatedAnalyticRuleIds'
            operator: 'Contains'
            propertyValues: [
          '${workspace.id}/providers/Microsoft.SecurityInsights/alertRules/bae709e6-9cbd-4f8f-9f6e-0139004da8e6'
          '${workspace.id}/providers/Microsoft.SecurityInsights/alertRules/b3fc4b6a-7c59-4c6d-852a-3612d654a8f5'
          '${workspace.id}/providers/Microsoft.SecurityInsights/alertRules/a96e0d65-ab5d-474a-a7f6-a47afcdb0083'
          '${workspace.id}/providers/Microsoft.SecurityInsights/alertRules/bd4f65b5-957c-4a37-8fbc-d949a725ebd1'
          '${workspace.id}/providers/Microsoft.SecurityInsights/alertRules/e5426d9e-013d-48bb-8011-c155b27499ee'
          '${workspace.id}/providers/Microsoft.SecurityInsights/alertRules/0a8cf51b-c1c0-4433-b50a-1337674928bd'
          '${workspace.id}/providers/Microsoft.SecurityInsights/alertRules/9aa78ecf-caa5-4b1a-b0ed-15843bff4c61'
          '${workspace.id}/providers/Microsoft.SecurityInsights/alertRules/e9cdf836-620c-447c-9373-1b0e09736a4c'
          '${workspace.id}/providers/Microsoft.SecurityInsights/alertRules/19f8f21f-1233-4c35-9c23-817f51f30387'
          '${workspace.id}/providers/Microsoft.SecurityInsights/alertRules/d127f754-6a73-483b-8875-319d2c9f50f0'
            ]
          }
        }
      ]
    }
    actions: [
      {
        order: 1
        actionType: 'ModifyProperties'
        actionConfiguration: {
          labels: [
            {
              labelName: 'detection-lab'
            }
          ]
        }
      }
    ]
  }
}
