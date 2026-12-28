# VCF 9 Supervisor-Only GitOps VKS Fleet (`argo-vks-demo`)

Declarative, zero-VCFA GitOps workflow for provisioning and managing VMware vSphere Kubernetes Service (VKS) workload clusters, label-gated VKS add-ons, per-cluster `AddonConfig` values overrides, automatic Argo CD cluster registration, and External Secrets Operator (ESO) integration with the VCF Secret Store Service (OpenBao).

![VCF 9 Supervisor-Only GitOps VKS Cluster Workflow](docs/architecture.png)

---

## Architecture & Control Loop

This repository uses **Argo CD `ApplicationSet` generators** running in Supervisor namespace `heimdall-demo` (`heimdall-argocd`) together with the VCF **`ManagedEntity`** CRD to drive the full cluster lifecycle from Git:

1. **Git Sync (`Gitea` → `heimdall-demo`):**
   `argo-vks-demo-root` continuously reconciles `argocd/appsets/` into four `ApplicationSet` controllers inside `heimdall-demo`.
2. **Namespace & Cluster Reconciliation (`heimdall-demo` → `argo-vks-demo`):**
   * `namespace-resources` watches cluster secrets labeled `type=supervisor-ns` and deploys shared, label-gated `AddonInstall` resources (`shared-contour`, `shared-cert-manager`, `shared-external-secrets`) into `argo-vks-demo`.
   * `cluster-provisioning` pairs each `supervisor-ns` cluster secret with every directory under `infrastructure/clusters/<namespace>/*` (excluding `namespace-resources`) and renders each cluster's `cluster.x-k8s.io/v1beta2` `Cluster` manifest (plus any per-cluster `AddonConfig` overrides) into `argo-vks-demo`.
3. **Auto-Registration (`cluster-registration` → `ManagedEntity`):**
   Using the same Git directory matrix, `cluster-registration` renders `argocd/charts/managed-entity` into `heimdall-demo`, creating a `ManagedEntity` per cluster. Once the cluster API server is reachable, the Argo CD Supervisor Service automatically mints a cluster Secret labeled `type=workload,namespace=argo-vks-demo,env=dev`.
4. **VKS Provisioning & Label-Gated Add-ons (`argo-vks-demo` → Workload Clusters):**
   Cluster API provisions each VKS cluster using `builtin-generic-v3.8.0` (`vmware-system-vks-public`) and VKr `v1.37.3+vmware.7-vkr.1`. Clusters carrying `addons.kubernetes.vmware.com/<addon>: "enabled"` automatically match the shared `AddonInstall` resources and reconcile `ClusterAddon`s using any matching `<cluster>-<addon>` `AddonConfig`. Removing a label cleanly deletes that add-on (`stopMatchingBehavior: Delete`).
5. **In-Cluster Platform Bootstrap (`cluster-apps` → Workload Clusters):**
   Once a `type=workload` cluster Secret exists, `cluster-apps` automatically syncs `infrastructure/clusters/<ns>/<cluster>/apps` into that workload cluster—deploying `ServiceAccount/eso-secret-store-sa`, `ClusterRoleBinding/eso-secret-store-auth-delegator`, and `ClusterSecretStore/vcf-secret-store` with exponential retry backoff while ESO CRDs initialize.
6. **Secret Store Wiring (`Workload Cluster` ↔ `svc-secret-store`):**
   On the Supervisor, `namespace-init-webhook` detects each new cluster's kubeconfig secret and configures an OpenBao Kubernetes auth mount (`kubernetes-argo-vks-demo-<cluster>`) and policy (`secret/data/argo-vks-demo/<cluster>*`). Inside the workload cluster, ESO authenticates via `vks-vault-injector`'s `secret-store-service:8200` proxy using `TokenReview`.

---

## Repository Layout

```text
.
├── argocd/
│   ├── root-app.yaml                               # App-of-Apps entry point (argo-vks-demo-root)
│   ├── appsets/
│   │   ├── namespace-resources.yaml                # Shared AddonInstalls per Supervisor namespace
│   │   ├── cluster-provisioning.yaml               # VKS Cluster + AddonConfigs per cluster folder
│   │   ├── cluster-registration.yaml               # ManagedEntity auto-registration per cluster
│   │   └── cluster-apps.yaml                       # In-cluster ESO & platform manifests
│   └── charts/managed-entity/                      # Local Helm chart templating ManagedEntity CRs
├── apps/
│   ├── base/secret-store/                          # ESO SA, ClusterRoleBinding, ClusterSecretStore base
│   └── components/secret-store-injector/           # Injects caBundle, mountPath, and role
├── infrastructure/
│   ├── base/
│   │   ├── cluster/                                # Generic v1beta2 Cluster skeleton + CIDRs
│   │   ├── addons/                                 # Shared label-gated AddonInstall bases
│   │   └── addon-configs/                          # Reusable AddonConfig bases (custom values)
│   ├── components/
│   │   ├── addons/                                 # Patches addons.kubernetes.vmware.com/* labels
│   │   ├── cluster-var-injector/                   # Injects clusterName into Cluster & AddonConfigs
│   │   └── envs/dev/                               # Pins ClusterClass, VKr, VM/StorageClass, AddonReleases
│   ├── profiles/dev/                               # Composes cluster base + dev env + default add-ons
│   └── clusters/argo-vks-demo/
│       ├── namespace-resources/                    # Renders shared AddonInstalls for argo-vks-demo
│       └── dev-cls-01/
│           ├── cluster-details.yaml                # Local-config ConfigMap (clusterName)
│           ├── kustomization.yaml                  # Cluster + optional AddonConfig entry point
│           └── apps/                               # Per-cluster ESO vars & in-cluster apps
├── docs/
│   └── architecture.png                            # Workflow diagram
└── scripts/
    └── validate.sh                                 # Pre-commit Kustomize & placeholder check
```

---

## Environment Defaults (`dev` Profile)

| Setting | Value |
| :--- | :--- |
| **Supervisor Namespace** | `argo-vks-demo` |
| **Argo CD Namespace / Instance** | `heimdall-demo` / `heimdall-argocd` (`applicationSet.enabled: true`) |
| **ClusterClass** | `builtin-generic-v3.8.0` (`vmware-system-vks-public`) |
| **Kubernetes Release (VKr)** | `v1.37.3+vmware.7-vkr.1` |
| **Topology & VM Class** | 1 Control Plane + 2 Workers (`best-effort-medium`) |
| **StorageClass & Default PVC SC** | `mt-i01-m01-cl01-autoraid` |
| **Network CIDRs** | Services `10.96.0.0/12`, Pods `10.95.0.0/16` |
| **Pinned Add-on Releases** | `contour` `1.33.8-vmware.1-vks.1`, `cert-manager` `1.21.3-vmware.1-vks.1`, `external-secrets` `2.14.0-vmware.1-vks.1` |

---

## One-Time Supervisor Prerequisites

1. **Enable the ApplicationSet controller** in `heimdall-argocd` (`heimdall-demo`):
   ```yaml
   spec:
     applicationSet:
       enabled: true
       replicas: 1
   ```
2. **Apply Supervisor RBAC & Namespace Registrations (`bootstrap-argo-vks-demo.yaml`):**
   Grants `system:serviceaccount:heimdall-demo:argocd-k8s-sa` `edit`, `argocd-manage-vks`, and `argocd-vks-gitops-manager` (`clusters`, `addoninstalls`, `addonconfigs`) in `argo-vks-demo`; grants `argocd-managedentity-manager` (`managedentities`, `applicationsets`, `applications`, `appprojects`) in `heimdall-demo`; and registers both namespaces as `ManagedEntity` resources.
3. **Apply the Root Application:**
   ```bash
   kubectl apply -f argocd/root-app.yaml -n heimdall-demo
   ```

---

## Day-2 Operations Quick Reference

### Validate Before Every Commit

```bash
./scripts/validate.sh
```

Builds every `namespace-resources`, cluster, and cluster `apps/` directory with `kubectl kustomize` and fails if any unresolved `replace-me` or `REPLACEME` placeholder remains.

### Add a New Cluster (`dev-cls-02`)

1. Copy `infrastructure/clusters/argo-vks-demo/dev-cls-01/` to `infrastructure/clusters/argo-vks-demo/dev-cls-02/`.
2. Update `clusterName: dev-cls-02` in `dev-cls-02/cluster-details.yaml`.
3. Update `mountPath: kubernetes-argo-vks-demo-dev-cls-02` and `role: argo-vks-demo-dev-cls-02` in `dev-cls-02/apps/secret-store-vars.yaml`.
4. Run `./scripts/validate.sh`, commit, and push to `main`.

### Upgrade Kubernetes or Add-on Versions Fleet-Wide

* **VKr / VM Class / StorageClass:** Edit `infrastructure/components/envs/dev/kustomization.yaml`.
* **Add-on Releases:** Update the pinned `AddonRelease` name in `infrastructure/components/envs/dev/<addon>/kustomization.yaml`.

### Verify Live State

```bash
# Supervisor: Argo CD Applications & ManagedEntities
kubectl --context supervisor01 get application.argoproj.io,managedentity -n heimdall-demo

# Supervisor: Clusters, AddonInstalls, AddonConfigs, and ClusterAddons
kubectl --context supervisor01 get cluster,addoninstall,addonconfig,clusteraddon -n argo-vks-demo

# Inside a workload cluster: ESO Secret Store status
kubectl get clustersecretstore vcf-secret-store
```