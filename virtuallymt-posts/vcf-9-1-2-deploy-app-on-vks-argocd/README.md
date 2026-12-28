# Deploy a VKS Cluster & GitOps App with Argo CD on VCF 9.1.2

[![Cover image for the post: Deploy a VKS Cluster & GitOps App with Argo CD on VCF 9.1.2](cover.png)](https://virtuallymt.com/posts/vcf-9-1-2-deploy-app-on-vks-argocd/)

Files for [this post](https://virtuallymt.com/posts/vcf-9-1-2-deploy-app-on-vks-argocd/). Written for VCF 9.1.2.0, VKS 3.8.1, Argo CD 3.5.8 and Heimdall 2.15.0.

The post has steps between these files, so follow it for the full order.

- **Lab values:** change the `vcf.lab` names, `172.30.80.x` addresses and `mt-i01-m01-cl01-autoraid` storage class to match your environment.
- **Templates:** copy each `.example.yaml` file, remove `.example` from the name, and replace every `<placeholder>`. Git ignores the copies.

| Order | File | Post section | Where it goes |
| :--- | :--- | :--- | :--- |
| 1 | `supervisor/ca-clusterissuer-values.example.yaml` | 3 | vCenter, **YAML Service Config** |
| 2 | `supervisor/gitea-cert.yaml` | 5 | Supervisor |
| 3 | `supervisor/gitea-deployment.yml` | 5 | Supervisor |
| 4 | `supervisor/harbor-tls-values.example.yaml` (optional) | 6 | vCenter, **YAML Service Config** |
| 5 | `supervisor/argo-tls-cert.yaml` | 8 | Supervisor |
| 6 | `supervisor/argo-instance.yaml` | 8 | Supervisor |
| 7 | `supervisor/argo-vks-registration.yml` | 8 | Supervisor, after the `heimdall-vks` cluster is running |
| 8 | `supervisor/heimdall-secret-store.example.yaml` | 10 | Supervisor, with `vcf secret create` |
| 9 | `vks/eso-secretstore-setup.yaml` | 12 | VKS cluster, after you set `caBundle` |
| 10 | `heimdall-demo/` | 13 | Your `heimdall-demo` Gitea repo |
| 11 | `supervisor/heimdall-application.yaml` | 14 | Supervisor, or create the app in the Argo CD UI |

`heimdall-demo/` has the same layout as the Gitea repo, except for the PostgreSQL chart. Pull the chart with Helm as shown in section 13 and put it in `charts/postgresql/`.

`heimdall-secret-store.yaml` holds plaintext passwords once you fill it in. Delete it after you create the secret.
