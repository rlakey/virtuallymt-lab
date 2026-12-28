# Enable Harbor Supervisor Service without VCFA on VCF 9.1.2

[![Cover image for the post: Enable Harbor Supervisor Service without VCFA on VCF 9.1.2](cover.png)](https://virtuallymt.com/posts/vcf-9-1-2-enable-harbor-supervisor-service-without-vcfa/)

Files for [this post](https://virtuallymt.com/posts/vcf-9-1-2-enable-harbor-supervisor-service-without-vcfa/). Written for VCF 9.1.2.0 and Harbor 2.15.4+vmware.2-vks.1.

| File | Post section | What it does |
| :--- | :--- | :--- |
| `supervisor-service-harbor-data-values-v2.15.4.example.yml` | 4 | Harbor settings to paste into **YAML Service Config** |
| `create-depot-discovery.sh` | 8 | Lets the VCF CLI and VKS find Harbor. Run it on the Supervisor control plane VM |

- **Lab values:** change the host names and storage class to match your environment.
- **Secrets:** copy the `.example.yml` file, remove `.example` from the name, and use your own value for every `<placeholder>`. Git ignores the copy. `secretKey` must be exactly 16 characters and `xsrfKey` exactly 32.
- **Harbor's IP address:** once Harbor has a LoadBalancer IP, pass it to the script, and add it to `ipAddresses` under `tlsCertificate.signingSettings` in the Harbor service config:

```bash
./create-depot-discovery.sh 172.30.80.9
```

The Harbor service definition and `manage-depot-image-proxy.sh` come from Broadcom. The post links to the script and shows the image path to change in the service definition.
