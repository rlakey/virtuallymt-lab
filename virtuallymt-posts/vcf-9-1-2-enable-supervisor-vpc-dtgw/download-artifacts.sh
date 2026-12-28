#!/usr/bin/env bash
# Downloads the VKR, VCF CLI, Supervisor Service and VKS packages. Run on the offline depot.
# Edit the list below for your environment.
set -euo pipefail

DEPOT_STORE="${DEPOT_STORE:-/opt/vis/data/depot}"
ACTIVATION_CODE_FILE="${ACTIVATION_CODE_FILE:-/opt/vis/config/depot/activation-code}"

# component version
while read -r component version; do
  vcf-download-tool artifacts download \
    --depot-store="$DEPOT_STORE" \
    --depot-download-activation-code-file="$ACTIVATION_CODE_FILE" \
    --sku=VCF --vcf-version=9.1 \
    --component-version "$version" --component "$component" </dev/null
done <<'EOF'
VKR 1.37.3+vmware.7-vkr.1
VCF_CONSUMPTION_CLI 9.1.2.0.25885570
VCF_CONSUMPTION_CLI_PLUGINS 9.1.2.0100.26004146
VKS_STANDARD_PACKAGES 3.8.0+20261118
SUPERVISOR_SERVICE_VKS 3.8.1+v1.37
SUPERVISOR_SERVICE_LCI 9.1.8
SUPERVISOR_SERVICE_CA_CLUSTERISSUER 9.1.2
SUPERVISOR_SERVICE_ARGOCD 1.3.1
SUPERVISOR_SERVICE_CONTOUR 1.33.7
SUPERVISOR_SERVICE_METRICS_AGGREGATOR 9.1.2
SUPERVISOR_SERVICE_NATIVE_OBJECT_STORE 9.1.2-p0000
SUPERVISOR_SERVICE_EXTDNS 0.22.0+vmware.1-vks.1
SUPERVISOR_SERVICE_HARBOR 2.15.4+vmware.2-vks.1
VCF_SERVICE_SECRET_STORE 9.1.2.0.25893141
EOF
