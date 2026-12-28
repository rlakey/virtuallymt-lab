#!/usr/bin/env bash
# Creates the depot Service, Endpoints and ClusterDomainResolutionEntry that VCFA would normally create.
# Run on the Supervisor control plane VM. Usage: ./create-depot-discovery.sh <harbor-loadbalancer-ip>
set -euo pipefail

HARBOR_IP="${1:?Usage: $0 <harbor-loadbalancer-ip>}"

kubectl --kubeconfig=/etc/kubernetes/admin.conf apply -f - <<EOF
apiVersion: v1
kind: Service
metadata:
  name: depot
  namespace: kube-system
  labels:
    registry.supervisor.vmware.com/name: regional-harbor
spec:
  clusterIP: None
  ports:
    - protocol: TCP
      port: 443
      targetPort: 443
---
apiVersion: v1
kind: Endpoints
metadata:
  name: depot
  namespace: kube-system
  labels:
    registry.supervisor.vmware.com/name: regional-harbor
subsets:
  - addresses:
      - ip: ${HARBOR_IP}
    ports:
      - port: 443
---
apiVersion: containerregistry.vmware.com/v1alpha1
kind: ClusterDomainResolutionEntry
metadata:
  name: depot.kube-system.svc
  labels:
    registry.supervisor.vmware.com/name: regional-harbor
spec:
  domainEntries:
    - domainName: depot.kube-system.svc
      ip: ${HARBOR_IP}
      systemManaged: true
EOF
