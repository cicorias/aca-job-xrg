targetScope = 'subscription'

@description('Azure region for all resources')
param location string = 'eastus'

@description('Environment name used by azd (e.g. dev, prod)')
param environmentName string

// ── Resource Groups ──────────────────────────────────────────────────────────
// The whole point of this project: environment and job live in DIFFERENT RGs.

resource rgEnvironment 'Microsoft.Resources/resourceGroups@2022-09-01' = {
  name: 'rg-${environmentName}-environment'
  location: location
}

resource rgJob 'Microsoft.Resources/resourceGroups@2022-09-01' = {
  name: 'rg-${environmentName}-job'
  location: location
}

// ── Container Apps Environment (in rgEnvironment) ────────────────────────────

module environment './modules/environment.bicep' = {
  name: 'environment'
  scope: rgEnvironment
  params: {
    location: location
    environmentName: 'cae-${environmentName}'
  }
}

// ── Container App Job (in rgJob, references environment by full resource ID) ──

module job './modules/job.bicep' = {
  name: 'job'
  scope: rgJob
  params: {
    location: location
    jobName: 'job-${environmentName}-test'
    // Pass the full resource ID so the job can reference an env in another RG
    environmentResourceId: environment.outputs.environmentResourceId
  }
  dependsOn: [environment]
}

// ── Outputs ───────────────────────────────────────────────────────────────────

output ENVIRONMENT_RG string = rgEnvironment.name
output JOB_RG string = rgJob.name
output ENVIRONMENT_NAME string = environment.outputs.environmentName
output ENVIRONMENT_RESOURCE_ID string = environment.outputs.environmentResourceId
output JOB_NAME string = job.outputs.jobName
