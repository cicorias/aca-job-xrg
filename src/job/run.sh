#!/bin/sh
set -e

echo "============================================"
echo " Container App Job — Cross-RG Test"
echo "============================================"
echo ""
echo "Job resource group  : ${JOB_RESOURCE_GROUP:-unknown}"
echo "Environment ID      : ${ENVIRONMENT_RESOURCE_ID:-unknown}"
echo ""
echo "✅ If you can see this output, the job ran successfully."
echo "   The Container App Job and its Environment are in DIFFERENT resource groups."
echo ""
echo "Done."
