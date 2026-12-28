# Deploy VKS Clusters with Argo CD and GitOps on VCF 9.1.2

[![Cover image for the post: Deploy VKS Clusters with Argo CD and GitOps on VCF 9.1.2](cover.png)](https://virtuallymt.com/posts/vcf-9-1-2-deploy-vks-clusters-argocd-gitops/)

Files for [this post](https://virtuallymt.com/posts/vcf-9-1-2-deploy-vks-clusters-argocd-gitops/). Written for VCF 9.1.2.0, VKS 3.8.1 and Argo CD 3.5.8.

[`argo-vks-demo-repo/`](argo-vks-demo-repo/) has the same layout as the `argo-vks-demo` Gitea repo in the post. Copy its contents into the top level of your own repo. Its [README](argo-vks-demo-repo/README.md) explains the layout and how it works.

The post has steps that aren't in these files, including the bootstrap YAML in section 2, so follow it for the full order.

Change these lab values before you push to your repo. The paths are inside `argo-vks-demo-repo/`:

| Value | Where to change it |
| :--- | :--- |
| Secret Store CA bundle (`caBundle`) | `infrastructure/clusters/argo-vks-demo/dev-cls-01/apps/secret-store-vars.yaml` |
| Storage class, VM class and Kubernetes release | `infrastructure/components/envs/dev/kustomization.yaml` |
| Add-on versions | The `kustomization.yaml` in each add-on folder under `infrastructure/components/envs/dev/` |
| Gitea URL (`repoURL`) | `argocd/root-app.yaml` and the files in `argocd/appsets/` |

Then check that everything builds. You need `kubectl` for this:

```bash
./scripts/validate.sh
```
