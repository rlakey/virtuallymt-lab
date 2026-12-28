# virtuallymt-lab

Automation and supporting files for the VirtuallyMT lab and the posts on [virtuallymt.com](https://virtuallymt.com/).

| Folder | What's in it |
| :--- | :--- |
| [lab/](lab/) | Files for setting up and running the lab |
| [virtuallymt-posts/](virtuallymt-posts/) | Files that go with each blog post, in folders named after the post |

## Posts

| Files | Post |
| :--- | :--- |
| [Supervisor with VPC networking](virtuallymt-posts/vcf-9-1-2-enable-supervisor-vpc-dtgw/) | [Read](https://virtuallymt.com/posts/vcf-9-1-2-enable-supervisor-vpc-dtgw/) |
| [Harbor without VCFA](virtuallymt-posts/vcf-9-1-2-enable-harbor-supervisor-service-without-vcfa/) | [Read](https://virtuallymt.com/posts/vcf-9-1-2-enable-harbor-supervisor-service-without-vcfa/) |
| [App on VKS with Argo CD](virtuallymt-posts/vcf-9-1-2-deploy-app-on-vks-argocd/) | [Read](https://virtuallymt.com/posts/vcf-9-1-2-deploy-app-on-vks-argocd/) |

## Before you use these files

- They contain values from my lab, such as `vcf.lab` names, `172.30.80.x` addresses and the `mt-i01-m01-cl01-autoraid` storage class. Change them to match yours.
- Files with `.example.` in the name are templates. Copy one, remove `.example` from the name, and replace every `<placeholder>`. Git ignores the copies so real secrets aren't committed.
- Supervisor Service definitions, container images and Helm charts aren't included. Each post covers where to get them.
