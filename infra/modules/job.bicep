// Deploys a Container App Job in a DIFFERENT resource group than the environment.
// The key is: environmentId uses the full resource ID, not just the name.
// Scoped to: rg-<env>-job

param location string
param jobName string

@description('Full resource ID of the Container Apps Environment (may be in a different resource group)')
param environmentResourceId string

// ── Container App Job ─────────────────────────────────────────────────────────

resource job 'Microsoft.App/jobs@2024-03-01' = {
  name: jobName
  location: location
  properties: {
    // ✅ This is the critical property — using the full resource ID allows the job
    // to reference an environment that lives in a completely different resource group.
    environmentId: environmentResourceId

    configuration: {
      triggerType: 'Manual'
      replicaTimeout: 300
      replicaRetryLimit: 0
      manualTriggerConfig: {
        parallelism: 1
        replicaCompletionCount: 1
      }
    }

    template: {
      containers: [
        {
          name: 'test-job'
          image: 'mcr.microsoft.com/k8se/quickstart-jobs:latest'
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
          env: [
            {
              name: 'ENVIRONMENT_RESOURCE_ID'
              value: environmentResourceId
            }
            {
              name: 'JOB_RESOURCE_GROUP'
              // ARM resourceGroup() refers to the job's own RG — different from the env RG
              value: resourceGroup().name
            }
          ]
        }
      ]
    }
  }
}

// ── Outputs ───────────────────────────────────────────────────────────────────

output jobName string = job.name
output jobResourceId string = job.id
