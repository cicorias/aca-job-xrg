# aca-job-xrg

**Proof-of-concept**: Azure Container App Job in a **different resource group** than its Container Apps Environment.

## What this deploys

| Resource | Resource Group |
|---|---|
| Log Analytics Workspace | `rg-<env>-environment` |
| Container Apps Environment | `rg-<env>-environment` |
| Container App Job | `rg-<env>-job` ← different RG |

The job references the environment via its **full resource ID** in the `environmentId` property — this is the mechanism that allows cross-resource-group deployment.

## Prerequisites

- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli)
- [Azure Developer CLI (azd)](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/install-azd)
- An Azure subscription

## Quick start

```bash
# 1. Clone / unzip this project
cd aca-job-xrg

# 2. Log in
az login
azd auth login

# 3. Initialise azd environment
azd env new dev

# 4. Set your region (eastus is the default)
azd env set AZURE_LOCATION eastus

# 5. Deploy everything
azd up
```

`azd up` will:
1. Create `rg-dev-environment` and deploy the Container Apps Environment into it.
2. Create `rg-dev-job` and deploy the Container App Job into it, passing the environment's full resource ID.

## Verify the cross-RG setup

After deployment, confirm the two resource groups exist:

```bash
az group list --query "[?starts_with(name,'rg-dev-')].name" -o tsv
# Expected output:
# rg-dev-environment
# rg-dev-job
```

Confirm the job's `environmentId` points to the other resource group:

```bash
JOB_NAME=$(azd env get-values | grep JOB_NAME | cut -d= -f2 | tr -d '"')
JOB_RG=$(azd env get-values | grep JOB_RG | cut -d= -f2 | tr -d '"')

az containerapp job show \
  --name "$JOB_NAME" \
  --resource-group "$JOB_RG" \
  --query "properties.environmentId" \
  -o tsv
# Expected: .../resourceGroups/rg-dev-environment/providers/Microsoft.App/managedEnvironments/...
```

## Run the job manually and check output

```bash
# Trigger a job execution
az containerapp job start \
  --name "$JOB_NAME" \
  --resource-group "$JOB_RG"

# List executions
az containerapp job execution list \
  --name "$JOB_NAME" \
  --resource-group "$JOB_RG" \
  -o table

# Stream logs (replace <execution-name> with output from above)
az containerapp job execution logs show \
  --name "$JOB_NAME" \
  --resource-group "$JOB_RG" \
  --execution-name <execution-name> \
  --container test-job \
  --follow
```

The logs will print the job's own resource group and the environment resource ID, confirming they are different.

## How the cross-RG reference works

In `infra/modules/job.bicep`:

```bicep
resource job 'Microsoft.App/jobs@2024-03-01' = {
  name: jobName
  location: location
  properties: {
    // Full resource ID — not just a name — so ARM can resolve it across RGs
    environmentId: environmentResourceId
    ...
  }
}
```

The `environmentResourceId` output from `environment.bicep` is:
```
/subscriptions/<subId>/resourceGroups/rg-<env>-environment/providers/Microsoft.App/managedEnvironments/cae-<env>
```

## Tear down

```bash
azd down --purge
```

This deletes both resource groups and all resources within them.

## Project structure

```
aca-job-xrg/
├── azure.yaml                        # azd project config
├── infra/
│   ├── main.bicep                    # subscription-scope; creates both RGs
│   ├── main.parameters.bicepparam    # azd parameter bindings
│   └── modules/
│       ├── environment.bicep         # CAE + Log Analytics → rg-<env>-environment
│       └── job.bicep                 # Container App Job  → rg-<env>-job
└── src/
    └── job/
        ├── Dockerfile
        └── run.sh                    # Prints RG names to confirm cross-RG setup
```
