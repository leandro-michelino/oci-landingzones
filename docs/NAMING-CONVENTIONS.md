# Cloud Naming Conventions (OCI, Azure, AWS, GCP)

These naming conventions are mandatory for this repository.

## OCI Format

```text
<org>-<env>-<region-key>-<resource-type>[-<description>[-<index>]]
```

Rules:

- Use lowercase names.
- Use hyphens as delimiters.
- Do not use underscores.
- Keep human owner names such as `Leandro_Michelino` in tags or metadata, not
  in provider resource-name segments.
- Keep names below 100 characters.
- Prefer stable semantic descriptions over delivery details.

Terraform code uses `local.name_prefix` for the shared OCI prefix only:

```hcl
name_prefix = "${var.org}-${var.environment}-${var.region_key}"
```

Blueprint or service scope belongs after the resource-type segment, not inside
`local.name_prefix`. For example, use `acme-prod-fra-bkt-agents-source`, not
`acme-prod-fra-agents-source`.

## Segments

| Segment | Example | Notes |
|---|---|---|
| `org` | `acme` | Short organization prefix. |
| `env` | `prod` | `dev`, `uat`, `prod`, `nonprod`, or `dr`. |
| `region-key` | `fra` | Short OCI region code. |
| `resource-type` | `vcn` | Abbreviation from the resource type table. |
| `description` | `hub` | Optional workload, role, or tier label. |
| `index` | `01` | Optional two-digit sequence. |

## Region Keys

| OCI Region | Key |
|---|---|
| `eu-frankfurt-1` | `fra` |
| `uk-london-1` | `lhr` |
| `af-johannesburg-1` | `jnb` |
| `sa-saopaulo-1` | `gru` |
| `eu-amsterdam-1` | `ams` |
| `us-ashburn-1` | `iad` |
| `us-phoenix-1` | `phx` |
| `me-dubai-1` | `dxb` |
| `eu-madrid-1` | `mad` |
| `ap-sydney-1` | `syd` |
| `ap-tokyo-1` | `nrt` |

## Resource Type Abbreviations

| Resource | Abbreviation |
|---|---|
| Compartment | `cmp` |
| VCN | `vcn` |
| OCVS software-defined data center | `sddc` |
| Subnet | `sn` |
| Network Security Group | `nsg` |
| Security List | `sl` |
| Dynamic Routing Gateway | `drg` |
| DRG Attachment | `drga` |
| Internet Gateway | `igw` |
| NAT Gateway | `nat` |
| Service Gateway | `sgw` |
| Route Table | `rt` |
| VNIC | `vnic` |
| Backend Set | `bset` |
| Listener | `lis` |
| Network Firewall | `nfw` |
| Network Firewall Policy | `nfwpol` |
| Network Load Balancer | `nlb` |
| Network Appliance | `nva` |
| IAM Group | `grp` |
| IAM Policy | `pol` |
| Dynamic Group | `dgrp` |
| Identity Domain | `idd` |
| Tag Namespace | `tns` |
| Budget | `bgt` |
| Budget Alert Rule | `bgtal` |
| Vault | `vlt` |
| Encryption Key | `key` |
| Bucket | `bkt` |
| Secret | `sec` |
| Bastion | `bst` |
| Log Group | `lg` |
| Log | `log` |
| Saved Search | `log-search` |
| Alarm | `alm` |
| Notification Topic | `top` |
| OKE Cluster | `oke` |
| Node Pool | `np` |
| Oracle Function | `fn` |
| Function Application | `app` |
| Container Instance | `ci` |
| Container Repository | `repo` |
| Compute Instance | `inst` |
| Instance Pool | `ip` |
| Load Balancer | `lb` |
| API Gateway | `apigw` |
| API Gateway Deployment | `apidep` |
| CPE | `cpe` |
| IPSec Connection | `vpn` |
| FastConnect Circuit | `fc` |
| ZPR Namespace | `zpr` |
| Event Rule | `evt` |
| Service Connector | `sch` |
| Stream | `stream` |
| Stream Pool | `streampool` |
| Queue | `queue` |
| DevOps Repository | `repo` |
| DevOps Project | `proj` |
| DevOps Build Pipeline | `build` |
| DevOps Deploy Pipeline | `deploy` |
| Private Endpoint | `pe` |
| AI Project | `aip` |
| AI Cluster | `cluster` |
| AI Model | `model` |
| GenAI Agent | `agent` |
| GenAI Knowledge Base | `kb` |
| GenAI Endpoint | `ep` |
| GenAI Data Source | `ds` |
| GenAI Job | `job` |
| GenAI Tool | `tool` |
| Oracle Analytics Cloud | `oac` |
| Oracle Integration Cloud | `oic` |
| Private Access Channel | `pac` |
| Autonomous Database | `adb` |
| Database System | `db` |
| Redis Cluster | `redis` |
| Exadata Infrastructure | `exa` |
| Data Safe Target | `dst` |
| Cloud Guard | `cg` |
| Security Zone | `sz` |
| Vulnerability Scanning | `vss` |
| Optimizer | `opt` |
| Workload | `wl` |

## Examples

```text
acme-prod-fra-cmp-network
acme-prod-fra-grp-network-admins
acme-prod-fra-vcn-hub
acme-prod-fra-sn-hub-dmz
acme-prod-fra-drg
acme-prod-fra-nfw-hub
acme-prod-fra-cmp-oe-finance
acme-prod-fra-bkt-agents-source
acme-prod-mad-fn-payments-01
lz-dev-jnb-oke-hello-a1b2c3
lz-dev-jnb-np-hello-a1b2c3
```

Use at most 32 characters for OKE node pool names. Keep the names OCI assigns
to managed worker nodes so the cluster lifecycle can track them. A VCN or
subnet DNS label starts with a letter and uses only letters and digits, up to
15 characters. See [the December 29 OKE lab](OKE-HELLO-API-VALIDATION-20261229.md),
[OKE worker name formats](https://docs.oracle.com/en-us/iaas/Content/ContEng/Reference/contenggeneratednodenames.htm),
and [OCI VCN DNS labels](https://docs.oracle.com/en-us/iaas/Content/Network/Concepts/dns.htm).

## Validation

Run the naming guard before committing broad blueprint changes:

```bash
./scripts/check-naming-conventions.sh
```

The repository contract check also runs this guard through
`./scripts/check-repo-contracts.sh`.

The guard checks Terraform source and `terraform.tfvars.example` files by
default. To include ignored local deployment inputs in a focused review, run:

```bash
CHECK_LOCAL_TFVARS=1 ./scripts/check-naming-conventions.sh
```

## Azure Naming Baseline

For Azure deployment artifacts in this repository (Bicep parameters and default
resource names), use this baseline:

- Lowercase only.
- Use letters, numbers, and hyphens.
- Start with a letter or number.
- End with a letter or number.
- Avoid spaces and underscores in resource names.

Repository checks enforce this baseline for Azure deployment parameter names and
default Bicep resource names under `blueprints/**/azure/`.

Reference: [Azure naming rules](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/resource-name-rules).

## AWS Naming Baseline

For AWS Terraform in this repository (current or future blueprints/modules), use
this baseline:

- Terraform AWS resource labels must use `snake_case`.
- User-defined AWS tag keys must not use the reserved `aws:` prefix.
- Prefer lowercase letters, numbers, and hyphens for custom resource names
  wherever the target AWS service allows it.

Reference examples:

- [AWS CloudFormation custom naming constraints](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/aws-properties-name.html)
- [AWS tagging guidance for reserved `aws:` prefix](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_tags.html)

## GCP Naming Baseline

- Use globally unique, lowercase project IDs between 6 and 30 characters.
  Start with a letter and finish with a letter or digit.
- For Compute Engine resource names, use 1 to 63 lowercase letters, digits, and
  hyphens. Start with a letter and finish with a letter or digit.
- For this repository's [Apigee proxy](../blueprints/extensions/apigee-oke-api/),
  use 3 to 40 lowercase letters, digits, or hyphens, starting with a letter and
  ending with a letter or digit. For example, use `oci-oke-hello`.
- Apply the API restrictions for each Google Cloud service when choosing names
  and labels.

See [Google Cloud project IDs](https://docs.cloud.google.com/resource-manager/docs/creating-managing-projects),
[Compute Engine names](https://docs.cloud.google.com/compute/docs/naming-resources),
and [Apigee proxy creation](https://docs.cloud.google.com/apigee/docs/reference/apis/apigee/rest/v1/organizations.apis/create).
