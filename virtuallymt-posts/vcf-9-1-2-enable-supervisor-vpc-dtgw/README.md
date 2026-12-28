# Enable vSphere Supervisor with VPC Networking on VCF 9.1.2

[![Cover image for the post: Enable vSphere Supervisor with VPC Networking on VCF 9.1.2](cover.png)](https://virtuallymt.com/posts/vcf-9-1-2-enable-supervisor-vpc-dtgw/)

Files for [this post](https://virtuallymt.com/posts/vcf-9-1-2-enable-supervisor-vpc-dtgw/). Written for VCF 9.1.2.0 and VCF Download Tool 9.1.2.0.

Run both scripts on the offline depot, in this order:

| File | Post section | What it does |
| :--- | :--- | :--- |
| `download-artifacts.sh` | 1 | Downloads the VKR, VCF CLI, Supervisor Service and VKS packages |
| `upload-artifacts.sh` | 2 | Uploads them to the Fleet Depot, then lists the contents |

Edit the component list in each script to choose what you need. The paths and host names have lab defaults that you can override:

```bash
OPS_FQDN=ops.example.com DEPOT_FQDN=fleet.example.com ./upload-artifacts.sh
```

The scripts read your Broadcom activation code from `/opt/vis/config/depot/activation-code` and your VCF Operations password from `/opt/vis/config/depot/depotpass`.
