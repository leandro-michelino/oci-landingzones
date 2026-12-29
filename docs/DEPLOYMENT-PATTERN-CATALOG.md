# Deployment Pattern Catalog

This catalog keeps the deployment menu broader than a single reference
delivery. It borrows from OCI landing zone repositories, OCI reference
architectures, and patterns that show up in real customer conversations.

Use this as a menu: pick the pattern that matches your outcome, then move to
the linked blueprint folder for deployable artifacts.

Available patterns should have a self-contained blueprint folder with its own
`README.md`, `architecture/README.md`, Terraform files, variables example, and
validation notes. The architecture README is the canonical text artifact for the
pattern and must include an Architecture diagram before the pattern is used in a
customer review.
Status `Available` means the folder has deployable foundation wiring, even
when some expensive or external resources are disabled by default. Status
`Planned` is reserved for future patterns that do not yet have a blueprint
folder. `Legacy` identifies a retained workflow for existing deployments.

## Pattern Families

| Family | Pattern | Blueprint | Status |
| --- | --- | --- | --- |
| Core | Core landing zone with no application networking | `blueprints/core/` | Available |
| CIS | CIS Level 1 landing zone | `blueprints/cis/level1/` | Available |
| CIS | CIS Level 2 landing zone | `blueprints/cis/level2/` | Available |
| Identity | CIS basic identity baseline | `blueprints/identity/cis-basic/` | Available |
| Identity | New identity domain | `blueprints/identity/new-identity-domain/` | Available |
| Identity | Custom identity domain | `blueprints/identity/custom-identity-domain/` | Available |
| Identity | Azure Entra to OCI IAM federation baseline | `blueprints/identity/azure-entra-federation/` | Planned |
| Operating entity | Single operating entity onboarding | `blueprints/operating-entity/` | Available |
| Operating entity | Multi-operating-entity landing zone | `blueprints/operating-entity/multi-operating-entities/` | Available |
| Operating entity | Workload vending / application team onboarding | `blueprints/operating-entity/workload-vending/` | Available |
| Networking | Standalone three-tier VCN defaults | `blueprints/networking/standalone-three-tier-vcn-defaults/` | Available |
| Networking | Standalone three-tier VCN custom | `blueprints/networking/standalone-three-tier-vcn-custom/` | Available |
| Networking | Standalone three-tier VCN with ZPR | `blueprints/networking/standalone-three-tier-vcn-zpr/` | Available |
| Networking | Standalone private endpoint only | `blueprints/networking/standalone-private-endpoint-only/` | Available |
| Networking | Externally managed VCNs | `blueprints/networking/externally-managed-vcns/` | Available |
| Networking | Hub-spoke with DRG and three-tier VCNs | `blueprints/networking/hub-spoke-with-drg-and-three-tier-vcns/` | Available |
| Networking | Hub-spoke with IPSec VPN | `blueprints/networking/hub-spoke-with-hub-vcn-ipsec-vpn/` | Available |
| Networking | Hub-spoke with FastConnect virtual circuit | `blueprints/networking/hub-spoke-with-hub-vcn-fastconnect-vc/` | Available |
| Networking | Hub-spoke with network firewall | `blueprints/networking/hub-spoke-with-hub-vcn-net-firewall/` | Available |
| Networking | Hub-spoke with network appliance | `blueprints/networking/hub-spoke-with-hub-vcn-net-appliance/` | Available |
| Networking | Hub-spoke with FortiGate HA | `blueprints/networking/hub-spoke-with-fortigate-ha/` | Available |
| Networking | Hub-spoke with bastion jump host | `blueprints/networking/hub-spoke-with-hub-vcn-bastion-jump-host/` | Available |
| Networking | Hub-spoke with transit routing NVA HA | `blueprints/networking/hub-spoke-with-transit-routing-nva-ha/` | Available |
| Networking | Hub-spoke with private DNS split horizon | `blueprints/networking/hub-spoke-with-private-dns-split-horizon/` | Available |
| Networking | Hub-spoke with ZPR micro-segmentation | `blueprints/networking/hub-spoke-with-zpr-micro-segmentation/` | Available |
| Networking | Hub-spoke with dual-region DR | `blueprints/networking/hub-spoke-with-dual-region-dr/` | Available |
| Networking | Multi-tenancy shared services | `blueprints/networking/multi-tenancy-shared-services/` | Available |
| Networking | Hub-spoke with multicloud interconnect | `blueprints/networking/hub-spoke-with-multicloud-interconnect/` | Available |
| Networking | OCI + AWS managed Interconnect (both cloud foundations; operator create/accept activation) | `blueprints/networking/aws-oci-managed-interconnect/` | Available, schema/mock validation only |
| Networking | OCI + GCP Partner Interconnect (both cloud foundations; two VLAN attachments and optional BGP) | `blueprints/networking/gcp-oci-partner-interconnect/` | Available, schema/mock validation only |
| Networking | GCP + OCI hybrid network backbone (private Interconnect with separately configured HA VPN) | `blueprints/networking/gcp-oci-hybrid-network-backbone/` | Available foundation |
| Networking | AWS + OCI hybrid network backbone (OCI DRG primary, VPN and Direct Connect/FastConnect contracts) | `blueprints/networking/aws-oci-hybrid-network-backbone/` | Available |
| Networking | Azure + OCI dual connectivity hardening (OCI DRG primary, Interconnect default when present, IPSec/BGP backup contract, `without-interconnect` test mode) | `blueprints/networking/azure-oci-dual-connectivity/` | Available |
| Networking | Azure vWAN + OCI DRG transit backbone (OCI DRG primary, vWAN/vHub route domain, Interconnect default when present, IPSec/BGP backup and test mode) | `blueprints/networking/azure-vwan-oci-drg-transit/` | Available |
| Networking | Regional prod/nonprod hub separation | `blueprints/networking/regional-prod-nonprod-hubs/` | Available |
| Networking | OCI Network Load Balancer (Layer 4 TCP/UDP, private backend, health checks) | `blueprints/networking/network-load-balancer/` | Available |
| Networking | OCI hub-spoke with Azure vWAN ExpressRoute Gateway and VNet mapping | `blueprints/networking/hub-spoke-with-azure-vwan-expressroute/` | Available |
| Compliance | SCCA-style cloud-native landing zone | `blueprints/compliance/scca-cloud-native/` | Available |
| Compliance | Zero Trust landing zone | `blueprints/compliance/zero-trust/` | Available |
| Compliance | Healthcare / PCI compliance landing zone | `blueprints/compliance/healthcare-pci/` | Available |
| Compliance | Security posture automation (Cloud Guard + Vuln Scan + auto-remediation) | `blueprints/compliance/security-posture/` | Available |
| Disaster recovery | Full Stack Disaster Recovery | `blueprints/disaster-recovery/fsdr/` | Available |
| Disaster recovery | Azure + OCI cross-cloud DR | `blueprints/disaster-recovery/azure-oci-cross-cloud-dr/` | Available |
| Disaster recovery | AWS + OCI cross-cloud DR | `blueprints/disaster-recovery/aws-oci-cross-cloud-dr/` | Available |
| Disaster recovery | GCP + OCI cross-cloud DR | `blueprints/disaster-recovery/gcp-oci-cross-cloud-dr/` | Available foundation |
| Data platform | Autonomous Database ATP / ADW | `blueprints/data-platform/autonomous-database/` | Available |
| Data platform | Private data platform landing zone | `blueprints/data-platform/private-data-platform/` | Available |
| Data platform | PostgreSQL landing zone | `blueprints/data-platform/postgresql/` | Available |
| Data platform | Oracle APEX on Autonomous Database | `blueprints/data-platform/apex-adw/` | Available |
| Data platform | OpenSearch search and vector platform | `blueprints/data-platform/opensearch/` | Available; includes sample tfvars and a real lifecycle test runner |
| Data platform | MySQL HeatWave | `blueprints/data-platform/mysql-heatwave/` | Available |
| Data platform | OCI + AWS MySQL HeatWave DR (OCI primary, IPSec connectivity, standby endpoint contracts) | `blueprints/data-platform/oci-aws-mysql-heatwave-dr/` | Available |
| Data platform | OCI + GCP MySQL DR (MySQL HeatWave and Cloud SQL foundations) | `blueprints/data-platform/oci-gcp-mysql-heatwave-dr/` | Available foundation |
| Data platform | Oracle Database@Google Cloud for private GKE workloads | `blueprints/data-platform/oracle-database-gcp-gke/` | Available integration for existing services |
| Data platform | Autonomous Database with MongoDB-compatible API | `blueprints/data-platform/mongodb-api/` | Available |
| AI | OCI Generative AI private landing zone | `blueprints/ai/genai-private/` | Available |
| AI | OCI AI Services (Vision, Language, Speech, Document Understanding, Anomaly Detection) | `blueprints/ai/ai-services/` | Available |
| AI | GenAI multi-model gateway (API Gateway routing, per-team quotas, cost tagging, audit log) | `blueprints/ai/genai-gateway/` | Available |
| AI | Azure + OCI AI gateway (Azure OpenAI + OCI Generative AI routing by region, cost, and data residency) | `blueprints/ai/azure-oci-ai-gateway/` | Available |
| AI | GCP + OCI AI gateway (OCI Generative AI and Vertex AI adapter foundations) | `blueprints/ai/gcp-oci-ai-gateway/` | Available foundation |
| AI | GenAI fine-tuning and dedicated AI cluster (training data bucket, custom model endpoint) | `blueprints/ai/genai-fine-tuning/` | Available |
| AI | GenAI guardrails and observability (PII redaction, token alarms, audit trail, Cloud Guard) | `blueprints/ai/genai-guardrails/` | Available |
| AI | Document intelligence pipeline (Document Understanding + GenAI, intake/output buckets) | `blueprints/ai/document-intelligence/` | Available |
| AI | Embedding and vector ingestion pipeline (chunking, GenAI embedding, OpenSearch index) | `blueprints/ai/embedding-pipeline/` | Available |
| AI | Multi-agent orchestration (orchestrator + specialist agents, Streaming, tool registry, audit) | `blueprints/ai/multi-agent/` | Available |
| AI | AI Agents - RAG landing zone (agents, knowledge base, OpenSearch) | `blueprints/ai/agents/` | Available |
| DevOps | OCI DevOps pipeline | `blueprints/devops/oci-devops-pipeline/` | Available |
| Industry | Telco cloud-native landing zone | `blueprints/industry/telco-cloud-native/` | Available |
| Industry | OCI Secure Desktops (VDI, private network, IAM, session policies) | `blueprints/industry/secure-desktops/` | Available |
| Industry | Healthcare platform foundation | `blueprints/industry/healthcare-platform/` | Available foundation |
| Industry | Healthcare FHIR integration foundation | `blueprints/industry/healthcare-fhir-integration/` | Available foundation |
| Extensions | OKE extension | `blueprints/extensions/oke/` | Available |
| Extensions | Apigee X with an OKE Hello World API | `blueprints/extensions/apigee-oke-api/` | Available integration for existing services |
| Extensions | AKS + OKE active/passive (OCI primary, interconnect-only, no IPSec backup) | `blueprints/extensions/aks-oke-active-passive/` | Available |
| Extensions | EKS + OKE active/passive (OCI primary, interconnect-only, no IPSec backup) | `blueprints/extensions/eks-oke-active-passive/` | Available |
| Extensions | GKE + OKE active/passive | `blueprints/extensions/gke-oke-active-passive/` | Available foundation |
| Extensions | OKE service mesh | `blueprints/extensions/oke-service-mesh/` | Legacy, for existing OCI Service Mesh deployments only |
| Extensions | Exadata extension | `blueprints/extensions/exadata/` | Available |
| Extensions | API Gateway extension | `blueprints/extensions/apigw/` | Available |
| Extensions | Oracle Analytics Cloud | `blueprints/extensions/oac/` | Available |
| Extensions | Oracle Integration Cloud | `blueprints/extensions/oic/` | Available; includes sample tfvars and a real lifecycle test runner with identity-domain and entitlement prerequisites |
| Extensions | Observability platform | `blueprints/extensions/observability/` | Available |
| Extensions | Streaming extension | `blueprints/extensions/streaming/` | Available |
| Extensions | WAF extension | `blueprints/extensions/waf/` | Available |
| Extensions | Container Instances | `blueprints/extensions/container-instances/` | Available |
| Extensions | Oracle Functions | `blueprints/extensions/functions/` | Available |
| Extensions | Event-driven application platform (Events, Service Connector Hub, Streaming, Functions, Notifications) | `blueprints/extensions/event-driven-platform/` | Available |
| Extensions | CDN static asset distribution (private Object Storage origin, PAR broker, Cloudflare at OCI hand-off) | `blueprints/extensions/cdn-static-assets/` | Available; includes samples and a real lifecycle test runner |
| Extensions | Redis Cache landing zone | `blueprints/extensions/redis-cache/` | Available |
| Operations | Cost optimization | `blueprints/operations/cost-optimization/` | Available |
| AI | OCI Data Science (notebooks, model catalog, deployment) | `blueprints/ai/data-science/` | Planned |
| Data platform | GoldenGate replication hub | `blueprints/data-platform/goldengate/` | Planned |
| Extensions | Oracle Digital Assistant | `blueprints/extensions/digital-assistant/` | Available |
| Data platform | Data Catalog and lineage | `blueprints/data-platform/data-catalog/` | Planned |
| Extensions | Vault Advanced / BYOK (HSM, key rotation, break-glass) | `blueprints/extensions/vault-advanced/` | Planned |
| Industry | Financial services landing zone (PCI DSS + SOC 2 + Data Safe) | `blueprints/industry/financial-services/` | Planned |
| Industry | HPC / GPU cluster (RDMA, cluster network, NFS) | `blueprints/industry/hpc-gpu/` | Planned |
| Compliance | Public sector / FedRAMP alignment | `blueprints/compliance/public-sector/` | Planned |
| Networking | Public edge and ingress zone (DNS, WAF, public LB, cert, route-to-app) | `blueprints/networking/public-edge-ingress/` | Planned |
| Extensions | Batch and queue workers (instance pool or container instances, queue, retry) | `blueprints/extensions/batch-workers/` | Planned |
| Data platform | Object Storage data lakehouse (bronze/silver/gold zones, KMS, lifecycle, private endpoint) | `blueprints/data-platform/object-storage-lakehouse/` | Planned |
| Operations | Ransomware-resilient backup (backup policies, immutable archive, restore evidence) | `blueprints/operations/backup-resilience/` | Planned |
| Industry | WebLogic / Java app platform (LB, app tier, database, logs, bastion) | `blueprints/industry/weblogic-platform/` | Planned |
| Industry | VMware / hybrid migration zone (FastConnect or VPN, DNS, migration segments) | `blueprints/industry/vmware-hybrid-migration/` | Planned |
| Data platform | OCI NoSQL Database (key-value / document store, optional app network, IAM, replica) | `blueprints/data-platform/nosql/` | Available; includes sample tfvars and a real lifecycle test runner |
| Data platform | OCI Data Flow (managed Spark, private subnet, Object Storage lake, IAM) | `blueprints/data-platform/data-flow/` | Planned |
| Data platform | OCI Data Integration (ETL/ELT pipelines, workspace, private endpoint) | `blueprints/data-platform/data-integration/` | Planned |
| Compliance | OCI Data Safe (database activity monitoring, auditing, data masking, assessment) | `blueprints/compliance/data-safe/` | Planned |
| Extensions | OCI Certificates Service (managed PKI / CA, TLS lifecycle, Vault integration) | `blueprints/extensions/certificates/` | Planned |
| VMware | Oracle Cloud VMware Solution (dense/vSAN SDDC on prepared private networking; external transport/DNS) | `blueprints/vmware/ocvs/` | Available, schema/mock validation only |
| VMware | OCVS and onprem HCX migration | `blueprints/vmware/ocvs-onprem-hcx/` | Available foundation, schema/mock only; external dependencies pending |
| VMware | AVS and OCVS interconnect; AVS transit eligibility pending | `blueprints/vmware/azure-avs-ocvs-interconnect/` | Available foundation, schema/mock only; external dependencies pending |
| VMware | AVS, OCVS and onprem triangle; independent private legs | `blueprints/vmware/azure-avs-ocvs-onprem-triangle/` | Available foundation, schema/mock only; external dependencies pending |
| Extensions | OCI Process Automation (low-code workflow, Oracle SaaS integration, IAM) | `blueprints/extensions/process-automation/` | Planned |
| Extensions | OCI Email Delivery (SMTP relay, approved sender, IAM, NSG) | `blueprints/extensions/email-delivery/` | Planned |
| Compliance | OCI Threat Intelligence (IoC feeds, Cloud Guard integration, event rules) | `blueprints/compliance/threat-intelligence/` | Planned |

## Selection Notes

- Use `core` first for the shared compartment, tagging, and IAM foundation.
- Use operating entity patterns when the main question is ownership and
  delegated administration.
- Use networking patterns when the main question is traffic path, inspection,
  connectivity, or DNS.
- Use compliance patterns when control enforcement, auditability, or regulator
  mapping drives the design.
- Use data platform and industry patterns when the workload shape needs its own
  landing zone conventions.
- For industry blueprints, prefer the staged path first: validate the network,
  IAM, alarm, and output contracts before enabling desktop capacity, OKE worker
  pools, or other quota-heavy services.
- Use extension-only mode when the customer already has the base OCI estate and
  only needs one add-on service. Supply existing compartment, network, service,
  and IAM identifiers through local tfvars.
- Use base-plus-extension mode when this repo should create the foundation
  first. Deploy Core or CIS, Networking, optional ownership and operations
  blueprints, then pass their outputs into the selected extension.
- Use a single `blueprints/...` folder when consuming one architecture. The
  blueprint's pinned Git module sources fetch shared modules during
  `terraform init`.
- Treat the deployable blueprint as a customer outcome. Create a full folder
  only when the pattern has its own lifecycle, owner, approval path, state
  boundary, or architecture review.
- Keep narrow subtopics inside the owning blueprint. A single topic, event rule,
  alarm set, NSG choice, private endpoint, API route group, or optional IAM
  policy should not become its own deployment unless it represents an
  independently operated customer outcome.
- Promote repeated Terraform delivery into `modules/` when several
  blueprints need the same behavior, then keep each blueprint as a thin
  operator-facing wrapper with its own README, architecture, inputs, and
  outputs.
- Add curated full landing-zone bundles only for common real journeys, such as
  industry, compliance, or workload platform patterns, and compose existing
  base, networking, operations, and extension decisions instead of duplicating
  every subtopic.
- Review the blueprint-local Architecture diagram before plan/apply so
  ownership boundaries, traffic paths, DNS, IAM, logging, and monitoring are
  aligned with the target environment.

## Research Inputs

The catalog should continue to evolve from:

- OCI core landing zone reference implementations.
- OCI operating entity landing zone implementations.
- OCI reference architectures for hub-spoke, DRG, network firewall, FastConnect,
  VPN, private DNS, OKE, Exadata, Zero Trust, and SCCA.
- Customer-specific requirements seen during real OCI landing zone work.
- Azure + OCI architecture notes and backlog under `docs/multicloud/`.

## GCP Counterparts - 2026-10-28

All five planned infrastructure counterparts are available with separate OCI/GCP execution roots, safe disabled examples, local checks and editable diagrams. Application-level workflows remain explicitly scoped.

- [gcp-oci-hybrid-network-backbone](../blueprints/networking/gcp-oci-hybrid-network-backbone/README.md)
- [gcp-oci-cross-cloud-dr](../blueprints/disaster-recovery/gcp-oci-cross-cloud-dr/README.md)
- [gke-oke-active-passive](../blueprints/extensions/gke-oke-active-passive/README.md)
- [oci-gcp-mysql-heatwave-dr](../blueprints/data-platform/oci-gcp-mysql-heatwave-dr/README.md)
- [gcp-oci-ai-gateway](../blueprints/ai/gcp-oci-ai-gateway/README.md)
