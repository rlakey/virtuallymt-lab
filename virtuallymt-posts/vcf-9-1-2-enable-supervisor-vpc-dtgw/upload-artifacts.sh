#!/usr/bin/env bash
# Uploads the downloaded artifacts to the Fleet Depot, then lists what is there. Run on the offline depot.
# VKRs are not uploaded: they sync from the offline depot automatically.
set -euo pipefail

DEPOT_STORE="${DEPOT_STORE:-/opt/vis/data/depot}"
OPS_FQDN="${OPS_FQDN:-ops01.vcf.lab}"
OPS_USER="${OPS_USER:-admin}"
OPS_PASSWORD_FILE="${OPS_PASSWORD_FILE:-/opt/vis/config/depot/depotpass}"
DEPOT_FQDN="${DEPOT_FQDN:-fleet.vcf.lab}"

connection=(
  --ops-fqdn="$OPS_FQDN"
  --ops-auth-source=LOCAL
  --ops-user="$OPS_USER"
  --ops-user-password-file="$OPS_PASSWORD_FILE"
  --depot-fqdn="$DEPOT_FQDN"
)

upload() {
  vcf-download-tool depot artifacts upload \
    --depot-store="$DEPOT_STORE" --vcf-version=9.1 "${connection[@]}" "$@"
}

upload --category VCF_CLI

for comp in \
  SUPERVISOR_SERVICE_LCI \
  SUPERVISOR_SERVICE_VKS \
  SUPERVISOR_SERVICE_CA_CLUSTERISSUER \
  SUPERVISOR_SERVICE_ARGOCD \
  SUPERVISOR_SERVICE_CONTOUR \
  SUPERVISOR_SERVICE_METRICS_AGGREGATOR \
  SUPERVISOR_SERVICE_NATIVE_OBJECT_STORE \
  SUPERVISOR_SERVICE_EXTDNS \
  SUPERVISOR_SERVICE_HARBOR \
  VCF_SERVICE_SECRET_STORE \
  VKS_STANDARD_PACKAGES
do
  upload --component "$comp"
done

vcf-download-tool depot artifacts list "${connection[@]}" --sku=VCF --vcf-version=9.1
