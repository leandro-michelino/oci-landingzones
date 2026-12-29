![OCI Landing Zones portfolio overview](docs/assets/oci-landing-zones-banner.png)

# OCI Landing Zones

[![License: Apache-2.0](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)
![Terraform >= 1.12.0](https://img.shields.io/badge/terraform-%3E%3D1.12.0-844FBA.svg)
![Validation: validate-all](https://img.shields.io/badge/validation-validate--all-brightgreen.svg)
![Security: TFLint Trivy Checkov](https://img.shields.io/badge/security-tflint%20%7C%20trivy%20%7C%20checkov-2f855a.svg)

Build OCI-first landing zones and multicloud patterns for Azure, AWS and GCP,
with Terraform blueprints, Ansible workflows and editable draw.io architecture diagrams.

This repo is a practical multicloud toolkit: Terraform blueprints, reusable
modules, and local Ansible wrappers for plan/apply/destroy sessions.

It is built for real platform work:
- OCI stays primary by design.
- Azure, AWS and GCP patterns document their cloud-specific prerequisites.
- VMware blueprints cover Oracle Cloud VMware Solution and hybrid connectivity.
- Every blueprint is organized to be easy to read, review, and operate.

Simple approach:
`pick the outcome -> review Architecture -> plan -> apply -> verify`

## Friendly Disclaimer

This is a personal engineering project, not an official Oracle product or
Oracle-supported package.

## Start Here (2 Minutes)

```text
pick a blueprint -> read README -> review architecture -> fill tfvars -> plan
```

```bash
git clone https://github.com/leandro-michelino/oci-landingzones.git
cd oci-landingzones/blueprints/core
cp terraform.tfvars.example terraform.tfvars
terraform init -backend=false
terraform validate
```

This checks the configuration without initializing a remote backend. Before
planning against OCI, replace the example identifiers, configure credentials,
and initialize the backend you intend to use with `terraform init`. Review the
[deployment guide](docs/DEPLOYMENT-GUIDE.md) for state and approval steps.

If you are browsing first, open the [Blueprint Index](BLUEPRINTS.md). If you are
ready to test the baseline, start with [Core Landing Zone](blueprints/core/).

## What You Can Deploy

| If you need... | Start here |
|---|---|
| A full OCI baseline | [Core Landing Zone](blueprints/core/) |
| CIS controls | [CIS Level 1](blueprints/cis/level1/) or [CIS Level 2](blueprints/cis/level2/) |
| Kubernetes platform | [OKE Extension](blueprints/extensions/oke/) |
| Network inspection with FortiGate HA | [Hub-Spoke With FortiGate HA](blueprints/networking/hub-spoke-with-fortigate-ha/) |
| DR pattern | [Full Stack DR](blueprints/disaster-recovery/fsdr/) |
| Data platform foundations | [Autonomous DB](blueprints/data-platform/autonomous-database/), [PostgreSQL](blueprints/data-platform/postgresql/), [MySQL HeatWave](blueprints/data-platform/mysql-heatwave/), [OCI NoSQL](blueprints/data-platform/nosql/), [OCI + AWS MySQL HeatWave DR](blueprints/data-platform/oci-aws-mysql-heatwave-dr/) |
| AI workloads | [GenAI Private](blueprints/ai/genai-private/), [GenAI Gateway](blueprints/ai/genai-gateway/), [AI Agents](blueprints/ai/agents/) |
| GKE applications using Oracle Database@Google Cloud | [Private access and secret handoff](blueprints/data-platform/oracle-database-gcp-gke/) |
| API management for an OKE workload | [Apigee X with an OKE Hello World API](blueprints/extensions/apigee-oke-api/) |
| Patient data project | [Healthcare Platform](blueprints/industry/healthcare-platform/) |
| Hospital/FHIR integration | [Hospital Integration and FHIR](blueprints/industry/healthcare-fhir-integration/) |
| GCP and OCI counterparts | [Hybrid networking, DR, GKE, MySQL and AI](docs/multicloud/GCP-OCI-BLUEPRINTS.md) |
| VMware SDDC | [Oracle Cloud VMware Solution](blueprints/vmware/ocvs/) |
| Industry patterns | [Secure Desktops](blueprints/industry/secure-desktops/) or [Telco Cloud Native](blueprints/industry/telco-cloud-native/) |
| Conversational AI | [Oracle Digital Assistant](blueprints/extensions/digital-assistant/) |

Full inventory:
- [Blueprint Index](BLUEPRINTS.md)
- [Deployment Pattern Catalog](docs/DEPLOYMENT-PATTERN-CATALOG.md)
- [Architecture Index](docs/architecture/README.md)
- [Terraform Module Catalog](modules/README.md)

## How The Repo Thinks

The repo is intentionally boring in the useful way:

- Blueprints are complete deployment entry points.
- Modules are reusable building blocks.
- Every deployable blueprint has a README, an Architecture file, Terraform
  files, safe example inputs, and local Ansible runners.
- Customer-specific values stay out of git. Use ignored `terraform.tfvars`,
  environment variables, or your pipeline secret store.
- Public docs stay generic, English-only, and safe to share.

The goal is not to hide complexity. The goal is to put it in predictable places.

## Multicloud (OCI Primary)

### Azure + OCI

| Pattern | Blueprint |
|---|---|
| AI gateway routing by region, cost, or residency | [Azure + OCI AI Gateway](blueprints/ai/azure-oci-ai-gateway/) |
| Active/passive Kubernetes failover (OCI-primary OKE, AKS standby) | [AKS + OKE Active Passive](blueprints/extensions/aks-oke-active-passive/) |
| Cross-cloud DR (OCI primary, Azure standby) | [Azure + OCI Cross-Cloud DR](blueprints/disaster-recovery/azure-oci-cross-cloud-dr/) |
| Dual connectivity hardening (OCI DRG primary, Interconnect default when present + IPSec/BGP backup, testable without Interconnect) | [Azure + OCI Dual Connectivity Hardening](blueprints/networking/azure-oci-dual-connectivity/) |
| vWAN transit backbone (OCI DRG primary, vWAN/vHub route domain, Interconnect default when present, IPSec-first test mode) | [Azure vWAN + OCI DRG Transit](blueprints/networking/azure-vwan-oci-drg-transit/) |
| Hub-spoke via Azure vWAN ExpressRoute (OCI hub/spokes mapped to Azure VNets) | [Hub-Spoke With Azure vWAN ExpressRoute](blueprints/networking/hub-spoke-with-azure-vwan-expressroute/) |

### AWS + OCI

| Pattern | Blueprint |
|---|---|
| Native managed Interconnect primary in Ashburn/N. Virginia; optional partner circuit or VPN | [AWS + OCI Hybrid Network Backbone](blueprints/networking/aws-oci-hybrid-network-backbone/) |
| Cross-cloud DR (OCI primary, AWS standby) | [AWS + OCI Cross-Cloud DR](blueprints/disaster-recovery/aws-oci-cross-cloud-dr/) |
| Active/passive Kubernetes failover (OCI-primary OKE, EKS standby) | [EKS + OKE Active Passive](blueprints/extensions/eks-oke-active-passive/) |
| MySQL DR over IPSec (OCI primary) | [OCI + AWS MySQL HeatWave DR](blueprints/data-platform/oci-aws-mysql-heatwave-dr/) |

### GCP + OCI

| Pattern | Blueprint |
|---|---|
| Redundant Partner Interconnect primary with optional independent HA VPN | [GCP + OCI Hybrid Network Backbone](blueprints/networking/gcp-oci-hybrid-network-backbone/) |
| Cross-cloud DR infrastructure | [GCP + OCI Cross-Cloud DR](blueprints/disaster-recovery/gcp-oci-cross-cloud-dr/) |
| Kubernetes primary/standby infrastructure | [GKE + OKE Active Passive](blueprints/extensions/gke-oke-active-passive/) |
| MySQL DR infrastructure | [OCI + GCP MySQL HeatWave DR](blueprints/data-platform/oci-gcp-mysql-heatwave-dr/) |
| AI gateway infrastructure | [GCP + OCI AI Gateway](blueprints/ai/gcp-oci-ai-gateway/) |
| GKE workload access to Oracle Database@Google Cloud | [Oracle Database@Google Cloud for GKE Applications](blueprints/data-platform/oracle-database-gcp-gke/) |
| API key enforcement and mTLS to an OKE upstream | [Apigee X with an OKE Hello World API](blueprints/extensions/apigee-oke-api/) |

See the [GCP + OCI guide](docs/multicloud/GCP-OCI-BLUEPRINTS.md) for enablement
conditions, external connectivity and workload orchestration prerequisites.

### VMware / Oracle Cloud VMware Solution

| Pattern | Blueprint |
|---|---|
| VMware SDDC in OCI | [Oracle Cloud VMware Solution](blueprints/vmware/ocvs/) |
| Hybrid HCX connectivity prerequisites | [OCVS + On-Premises HCX](blueprints/vmware/ocvs-onprem-hcx/) |
| Azure VMware and OCVS network foundations | [AVS + OCVS Interconnect](blueprints/vmware/azure-avs-ocvs-interconnect/) |
| Azure, OCI and on-premises network foundations | [AVS + OCVS + On-Premises](blueprints/vmware/azure-avs-ocvs-onprem-triangle/) |

Detailed multicloud deployment notes live in [Multicloud Notes](docs/multicloud/README.md)
and in each blueprint README.

## Blueprint Shape

```text
blueprints/<family>/<deployment>/
|-- README.md
|-- architecture/README.md
|-- main.tf
|-- variables.tf
|-- outputs.tf
|-- providers.tf
|-- versions.tf
|-- terraform.tfvars.example
`-- ansible/
    |-- plan.yml
    |-- apply.yml
    `-- destroy.yml
```

Start with the main directory for the pattern. Where the README lists a
separate Azure, AWS, or GCP companion deployment, follow that companion's guide
for its template or Terraform root, credentials, and lifecycle.

## Pick By Family

| Family | What it covers |
|---|---|
| [core](blueprints/core/) | Tenancy foundation (IAM, tagging, logging, security, budgets, monitoring). |
| [cis](blueprints/cis/) | CIS-aligned baseline profiles. |
| [networking](blueprints/networking/) | VCN, DRG, DNS, firewall, hub-spoke, and multicloud connectivity patterns. |
| [identity](blueprints/identity/) | IAM group/policy and identity domain baselines. |
| [operating-entity](blueprints/operating-entity/) | Ownership and delegated administration boundaries. |
| [operations](blueprints/operations/) | Cost controls and FinOps guardrails. |
| [extensions](blueprints/extensions/) | OKE, Functions, API Gateway, WAF, ODA, Redis, Observability, and more. |
| [ai](blueprints/ai/) | GenAI, agents, embedding pipelines, guardrails, and gateway patterns. |
| [data-platform](blueprints/data-platform/) | Database and data platform patterns. |
| [compliance](blueprints/compliance/) | SCCA, Zero Trust, Healthcare/PCI, and security posture automation. |
| [disaster-recovery](blueprints/disaster-recovery/) | OCI and multicloud DR patterns. |
| [devops](blueprints/devops/) | OCI DevOps CI/CD foundation. |
| [industry](BLUEPRINTS.md#industry) | Vertical patterns (healthcare, telco, secure desktops). |
| [vmware](BLUEPRINTS.md#vmware) | OCVS, on-premises HCX and Azure VMware connectivity foundations. |

## Quality Checks

The repo is wired to catch missing architecture files, stale blueprint indexes,
bad Markdown links, mutable module refs, Terraform format or validation errors,
scanner findings, and Ansible syntax drift.

Run the local link and anchor check for documentation edits:

```bash
make links
```

Run checks for changed work:

```bash
./scripts/validate-changed.sh
```

Run checks for the full repository:

```bash
./scripts/validate-all.sh
```

Lifecycle tests, provider-specific simulations, and maintainer-focused
validation details live in [tests/README.md](tests/README.md),
[docs/RUNBOOK.md](docs/RUNBOOK.md), and [CONTRIBUTING.md](CONTRIBUTING.md).

## Contributing

- Read [CONTRIBUTING.md](CONTRIBUTING.md)
- Keep module sources pinned
- Keep every blueprint deployable and reviewable
- Keep Architecture docs aligned with Terraform
- Keep README files friendly, useful, and public-safe

Issues and PRs work best when they describe the customer outcome, the operating
constraints, and the blueprint shape you want to land.

Current commercial connection locations and design choices: [OCI multicloud Interconnect region matrix](docs/multicloud/INTERCONNECT-REGIONS.md).

Networking source review, corrections and local validation: [2026-11-03 review](docs/NETWORKING-REVIEW-20261103.md) · [Networking index](blueprints/networking/README.md).

Repository-wide source/transport review and local evidence: [2026-11-04 review](docs/REPOSITORY-REVIEW-20261104.md).

The [blueprint-by-blueprint update](docs/REPOSITORY-REVIEW-20261229.md) and the
[repository documentation and integration review](docs/REPOSITORY-DOCUMENTATION-REVIEW-20261229.md)
record their respective validation results.
