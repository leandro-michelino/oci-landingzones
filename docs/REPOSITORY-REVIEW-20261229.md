# Landing zone review, 2026-12-29

Reviewed 93 deployable blueprints across 14 families, including the five
standalone GCP companion Terraform roots. The source comparison starts at
upstream `3f93d14` and the [November 4 review](REPOSITORY-REVIEW-20261104.md).
The table records a finding for each of the 98 blueprint roots.

## Changes

- **Networking and governance**. Updated the AWS managed Interconnect operator
  procedure, OCI Network Firewall external policy integration, ZPR explicit deny
  guidance, CIS benchmark assessment references, IAM notification recovery, and
  Data Safe audit hand-off. [OCI release notes](https://docs.oracle.com/en-us/iaas/releasenotes/)
  · [AWS Interconnect for OCI](https://docs.oracle.com/en-us/iaas/Content/multicloud/interconnect-aws.htm)
  · [CIS Oracle Cloud Benchmark](https://www.cisecurity.org/benchmark/Oracle_Cloud).
- **Workloads**. Refreshed OKE patch selections, marked the retired OCI Service
  Mesh workflow for existing resources, and updated service-specific operating
  guidance. The AWS and GCP MySQL recovery examples now offer 8.4. Existing
  deployments should review their own engine, replication, and upgrade plans.
  [OKE Kubernetes versions](https://docs.oracle.com/en-us/iaas/Content/ContEng/Concepts/contengaboutk8sversions.htm)
  · [Amazon RDS MySQL release calendar](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/MySQL.Concepts.VersionMgmt.html)
  · [Cloud SQL MySQL versions](https://docs.cloud.google.com/sql/docs/mysql/db-versions).
- **GCP teardown**. The DR standby VM, Cloud Run adapter, GKE cluster, and Cloud
  SQL instance keep Terraform deletion protection enabled by default. Each guide
  describes the intermediate approved update that clears the protection while
  the workload remains managed, before a separate destroy review. The new
  Terraform tests cover the planned configuration for that intermediate step.
  [Google provider 7.46.2](https://registry.terraform.io/providers/hashicorp/google/7.46.2/docs).
- **Architecture diagrams**. Updated the existing Draw.io generators and paired
  exports, including resource and input details affected by the changes. Icon
  sources are recorded in the [diagram asset guide](../scripts/diagrams/assets/README.md).

## Validation

| Check | Result |
| --- | --- |
| Terraform formatting | 123 roots checked using Terraform 1.12.0. |
| Terraform initialization | 123/123 roots initialized with `-backend=false`, including 25 reusable modules. Git dependencies resolved from a local mirror of the fetched upstream history at their declared refs. Provider archives were checked against the registry SHA-256 values. |
| Terraform schema and mocked plans | Blocked in this environment. Provider processes could not create their local Unix sockets, so the mocked tests could not start. Prior successful evidence is preserved. |
| Ansible syntax | 358 playbooks passed using ansible-core 2.21.7. |
| AWS and Azure wrapper simulations | 12 cases passed with ansible-core 2.19.15 in the repository's explicit simulation mode. The AWS MySQL case was repeated against the final template. |
| CloudFormation | Four templates and their sample parameter lists parsed locally, covering 66 resource declarations. The AWS MySQL engine and upgrade controls passed static wiring checks. |
| Azure Bicep | Eight templates compiled with 0.50.24. Existing warnings remain for VPN connection reference types, conditional public IP outputs, and `listKeys` usage. Azure service-side validation was outside the scope. |
| Draw.io sources and diagrams | Nine unit tests and 93 resource inventory checks passed. An independent XML check covered 93 overviews, 735 connectors, 348 editable and PNG pairs, and 790 source digests. The stock connector checker requires private methods from a different installed diagram toolkit revision. The independent check compared connectors, styles, and endpoint geometry against the upstream baseline. Draw.io Desktop 32.6.1 exported 33 revised PNGs, including eight overviews and 25 resource pages. |
| Repository contracts, Markdown links, and Git whitespace | Passed. |

The initialized roots resolved OCI 9.11.0, 9.16.0, and 10.1.0, AWS 6.70.0,
Google 7.46.2, and Cloudflare 5.30.0 where required by existing constraints.
Initialization confirms dependency resolution. Provider schema compatibility and
mocked behavior remain unverified in this environment. No cloud account was
used and no cloud plan or workload was run.

## Blueprint results

### ai

| Root | Review result |
| --- | --- |
| [`ai/agents`](../blueprints/ai/agents/) | Reviewed RAG storage, knowledge base, ingestion, and agent setup. Model selection remains a runtime decision. |
| [`ai/ai-services`](../blueprints/ai/ai-services/) | Reviewed Document Understanding, Language, and Vision project wiring. |
| [`ai/azure-oci-ai-gateway`](../blueprints/ai/azure-oci-ai-gateway/) | Added OCI trusted-region routing and Azure disabled-model lifecycle guidance. |
| [`ai/document-intelligence`](../blueprints/ai/document-intelligence/) | Reviewed intake, Events, and Document Understanding project contracts and the external processing runtime. |
| [`ai/embedding-pipeline`](../blueprints/ai/embedding-pipeline/) | Reviewed Streams, Events, and bucket wiring and external embedding model selection. |
| [`ai/gcp-oci-ai-gateway`](../blueprints/ai/gcp-oci-ai-gateway/) | Documented OCI trusted-region model routing. |
| [`ai/gcp-oci-ai-gateway/gcp`](../blueprints/ai/gcp-oci-ai-gateway/gcp/) | Reviewed Cloud Run and Vertex AI IAM. Added a staged removal of Cloud Run deletion protection. |
| [`ai/genai-fine-tuning`](../blueprints/ai/genai-fine-tuning/) | Reviewed base model selection, private endpoint, hosted cluster, and cost controls. |
| [`ai/genai-gateway`](../blueprints/ai/genai-gateway/) | Documented managed OCI routing profiles as a runtime option. |
| [`ai/genai-guardrails`](../blueprints/ai/genai-guardrails/) | Documented topic guardrails and the model prerequisite for ApplyGuardrails. |
| [`ai/genai-private`](../blueprints/ai/genai-private/) | Clarified OCI GenAI API IPv6 support and the separate private endpoint boundary. |
| [`ai/multi-agent`](../blueprints/ai/multi-agent/) | Reviewed agent, tool, and Stream contracts, with the separate Autonomous AI workflow in view. |

### cis

| Root | Review result |
| --- | --- |
| [`cis/level1`](../blueprints/cis/level1/) | Linked the baseline preset to the CIS 3.1.2 assessment and evidence guidance. |
| [`cis/level2`](../blueprints/cis/level2/) | Linked the enhanced preset to the CIS 3.1.2 assessment and evidence guidance. |

### compliance

| Root | Review result |
| --- | --- |
| [`compliance/healthcare-pci`](../blueprints/compliance/healthcare-pci/) | Added a hand-off for Data Safe group audit collection and report attestations. |
| [`compliance/scca-cloud-native`](../blueprints/compliance/scca-cloud-native/) | Aligned the operator guide with the actual Core, firewall, and OS Management Hub module pins. |
| [`compliance/security-posture`](../blueprints/compliance/security-posture/) | Reviewed Cloud Guard targets, VSS recipes, private evidence storage, ONS, and Events scope. |
| [`compliance/zero-trust`](../blueprints/compliance/zero-trust/) | Documented explicit ZPR deny statements and corrected the listed module pins. |

### core

| Root | Review result |
| --- | --- |
| [`core`](../blueprints/core/) | Reviewed IAM, tagging, logging, Cloud Guard, Vault, Security Zones, VSS, and administrative Budget scope. |

### data-platform

| Root | Review result |
| --- | --- |
| [`data-platform/apex-adw`](../blueprints/data-platform/apex-adw/) | Added APEX 26.2 compatibility and smoke-test guidance for the existing database hand-off. |
| [`data-platform/autonomous-database`](../blueprints/data-platform/autonomous-database/) | Documented Select AI Guardrails as an opt-in database operation. |
| [`data-platform/mongodb-api`](../blueprints/data-platform/mongodb-api/) | Reviewed private Autonomous Database and MongoDB-compatible API inputs. |
| [`data-platform/mysql-heatwave`](../blueprints/data-platform/mysql-heatwave/) | Documented the November patch series and read-replica error and slow query log export. |
| [`data-platform/nosql`](../blueprints/data-platform/nosql/) | Reviewed table, index, and replica contracts. Resource Analytics reporting stays external. |
| [`data-platform/oci-aws-mysql-heatwave-dr`](../blueprints/data-platform/oci-aws-mysql-heatwave-dr/) | Updated the OCI ECPU creation example and AWS RDS 8.4 option, and clarified data-plane ingress. |
| [`data-platform/oci-gcp-mysql-heatwave-dr`](../blueprints/data-platform/oci-gcp-mysql-heatwave-dr/) | Added explicit OCI MySQL version selection with a matching 8.4 example and replication prerequisites. |
| [`data-platform/oci-gcp-mysql-heatwave-dr/gcp`](../blueprints/data-platform/oci-gcp-mysql-heatwave-dr/gcp/) | Added MySQL 8.4 with the existing Enterprise custom tier and a staged removal of SQL deletion protection. |
| [`data-platform/opensearch`](../blueprints/data-platform/opensearch/) | Documented OpenSearch 3.9 opt-in and in-place upgrade prerequisites. |
| [`data-platform/postgresql`](../blueprints/data-platform/postgresql/) | Documented the reader endpoint and autoscaling prerequisites for managed read replicas. |
| [`data-platform/private-data-platform`](../blueprints/data-platform/private-data-platform/) | Reviewed private Object Storage, Streaming, and Vault boundaries. |

### devops

| Root | Review result |
| --- | --- |
| [`devops/oci-devops-pipeline`](../blueprints/devops/oci-devops-pipeline/) | Reviewed project, repository, build pipeline, and deployment stages against OCI DevOps releases. |

### disaster-recovery

| Root | Review result |
| --- | --- |
| [`disaster-recovery/aws-oci-cross-cloud-dr`](../blueprints/disaster-recovery/aws-oci-cross-cloud-dr/) | Reviewed OCI foundation gates and the AWS CloudFormation hand-off. |
| [`disaster-recovery/azure-oci-cross-cloud-dr`](../blueprints/disaster-recovery/azure-oci-cross-cloud-dr/) | Reviewed OCI foundation gates and the Azure Bicep hand-off. |
| [`disaster-recovery/fsdr`](../blueprints/disaster-recovery/fsdr/) | Documented PostgreSQL warm standby and isolated drill VNIC mapping as service-side operations. |
| [`disaster-recovery/gcp-oci-cross-cloud-dr`](../blueprints/disaster-recovery/gcp-oci-cross-cloud-dr/) | Reviewed private OCI recovery foundation, evidence bucket, and activation boundaries. |
| [`disaster-recovery/gcp-oci-cross-cloud-dr/gcp`](../blueprints/disaster-recovery/gcp-oci-cross-cloud-dr/gcp/) | Added an explicit switch and staged procedure to remove standby VM deletion protection before teardown. |

### extensions

| Root | Review result |
| --- | --- |
| [`extensions/aks-oke-active-passive`](../blueprints/extensions/aks-oke-active-passive/) | Refreshed the 1.36 pairing example and regional validation guidance. |
| [`extensions/apigw`](../blueprints/extensions/apigw/) | Reviewed API Gateway and deployment resource contracts. |
| [`extensions/cdn-static-assets`](../blueprints/extensions/cdn-static-assets/) | Reviewed signed URL and cost controls for the separate OCI and Cloudflare stacks. |
| [`extensions/container-instances`](../blueprints/extensions/container-instances/) | Reviewed image, NSG, and container inputs. |
| [`extensions/digital-assistant`](../blueprints/extensions/digital-assistant/) | Reviewed private endpoint, assistant binding, and deployment-scope controls. |
| [`extensions/eks-oke-active-passive`](../blueprints/extensions/eks-oke-active-passive/) | Refreshed the 1.36 pairing example and support checks. |
| [`extensions/event-driven-platform`](../blueprints/extensions/event-driven-platform/) | Reviewed Streaming and Events. FIFO Queue uses a distinct service and resource contract. |
| [`extensions/exadata`](../blueprints/extensions/exadata/) | Reviewed infrastructure provisioning. Exadata Insights Impact Advisor is a separate operator workflow. |
| [`extensions/functions`](../blueprints/extensions/functions/) | Reviewed OCIR, application, function, and trigger wiring. |
| [`extensions/gke-oke-active-passive`](../blueprints/extensions/gke-oke-active-passive/) | Updated Regular channel and OKE version pairing guidance. |
| [`extensions/gke-oke-active-passive/gcp`](../blueprints/extensions/gke-oke-active-passive/gcp/) | Reviewed private Autopilot and its Regular channel. Added staged removal of cluster deletion protection. |
| [`extensions/oac`](../blueprints/extensions/oac/) | Reviewed service features against the instance and private access channel managed here. |
| [`extensions/observability`](../blueprints/extensions/observability/) | Reviewed APM, Log Analytics, and Operations Insights against recent console and collection changes. |
| [`extensions/oic`](../blueprints/extensions/oic/) | Reviewed Integration 3 provisioned infrastructure against adapter and runtime release notes. |
| [`extensions/oke`](../blueprints/extensions/oke/) | Refreshed supported patch guidance, image matching, KMS v2, and load balancer policy notes. |
| [`extensions/oke-service-mesh`](../blueprints/extensions/oke-service-mesh/) | Marked OCI Service Mesh retired for new deployments, with an externally managed Istio path and the separate APM workflow. |
| [`extensions/redis-cache`](../blueprints/extensions/redis-cache/) | Documented Valkey 9.2 selection and migration with the existing engine selection behavior. |
| [`extensions/streaming`](../blueprints/extensions/streaming/) | Reviewed native OCI Streaming against announcements for the separate managed Kafka service. |
| [`extensions/waf`](../blueprints/extensions/waf/) | Reviewed WAF policy and attachment contracts, independent of Network Firewall URL Filtering. |

### identity

| Root | Review result |
| --- | --- |
| [`identity/cis-basic`](../blueprints/identity/cis-basic/) | Documented per-phone SMS enrollment limits and corrected the listed IAM module pins. |
| [`identity/custom-identity-domain`](../blueprints/identity/custom-identity-domain/) | Added per-domain email suppression recovery guidance. |
| [`identity/new-identity-domain`](../blueprints/identity/new-identity-domain/) | Added administrator enrollment email suppression recovery guidance. |

### industry

| Root | Review result |
| --- | --- |
| [`industry/healthcare-fhir-integration`](../blueprints/industry/healthcare-fhir-integration/) | Documented FIFO Queue and new FHIR capabilities as external integration prerequisites. |
| [`industry/healthcare-platform`](../blueprints/industry/healthcare-platform/) | Reviewed private application, encrypted storage, and Autonomous Database boundaries. |
| [`industry/secure-desktops`](../blueprints/industry/secure-desktops/) | Reviewed desktop pool, IAM, and alarm contracts. |
| [`industry/telco-cloud-native`](../blueprints/industry/telco-cloud-native/) | Updated OKE patch selection and CNF and CNI qualification guidance. |

### networking

| Root | Review result |
| --- | --- |
| [`networking/aws-oci-hybrid-network-backbone`](../blueprints/networking/aws-oci-hybrid-network-backbone/) | Reviewed the separate dedicated circuit and VPN activation contracts. |
| [`networking/aws-oci-managed-interconnect`](../blueprints/networking/aws-oci-managed-interconnect/) | Updated eligibility, MACsec termination scope, and the deletion sequence. |
| [`networking/azure-oci-dual-connectivity`](../blueprints/networking/azure-oci-dual-connectivity/) | Reviewed the existing Interconnect and separately configured IPSec paths. |
| [`networking/azure-vwan-oci-drg-transit`](../blueprints/networking/azure-vwan-oci-drg-transit/) | Reviewed the exclusive direct virtual hub and classic VNet-to-VPN alternatives. |
| [`networking/externally-managed-vcns`](../blueprints/networking/externally-managed-vcns/) | Reviewed existing VCN and subnet references and the external ownership contract. |
| [`networking/gcp-oci-hybrid-network-backbone`](../blueprints/networking/gcp-oci-hybrid-network-backbone/) | Reviewed OCI-side cost gates, circuit activation, and route conditions. |
| [`networking/gcp-oci-hybrid-network-backbone/gcp`](../blueprints/networking/gcp-oci-hybrid-network-backbone/gcp/) | Reviewed BGP peer selection and the independently configured HA VPN path. |
| [`networking/gcp-oci-partner-interconnect`](../blueprints/networking/gcp-oci-partner-interconnect/) | Checked two VLAN attachments, activation controls, and the published connection locations. |
| [`networking/hub-spoke-with-azure-vwan-expressroute`](../blueprints/networking/hub-spoke-with-azure-vwan-expressroute/) | Reviewed authorization-key handling and separate FastConnect and IPSec controls. |
| [`networking/hub-spoke-with-drg-and-three-tier-vcns`](../blueprints/networking/hub-spoke-with-drg-and-three-tier-vcns/) | Reviewed immutable module pins and the DRG attachment topology. |
| [`networking/hub-spoke-with-dual-region-dr`](../blueprints/networking/hub-spoke-with-dual-region-dr/) | Verified the documented limitation for overlapping CIDRs across independent networks. |
| [`networking/hub-spoke-with-fortigate-ha`](../blueprints/networking/hub-spoke-with-fortigate-ha/) | Reviewed instance gates, floating IPs, and instance failover policy scope. |
| [`networking/hub-spoke-with-hub-vcn-bastion-jump-host`](../blueprints/networking/hub-spoke-with-hub-vcn-bastion-jump-host/) | Reviewed the hub and Bastion composition. |
| [`networking/hub-spoke-with-hub-vcn-fastconnect-vc`](../blueprints/networking/hub-spoke-with-hub-vcn-fastconnect-vc/) | Reviewed circuit enablement controls and the pinned FastConnect dependency. |
| [`networking/hub-spoke-with-hub-vcn-ipsec-vpn`](../blueprints/networking/hub-spoke-with-hub-vcn-ipsec-vpn/) | Reviewed optional IPSec creation and customer-premises equipment references. |
| [`networking/hub-spoke-with-hub-vcn-net-appliance`](../blueprints/networking/hub-spoke-with-hub-vcn-net-appliance/) | Reviewed appliance gates and reserved private IP settings. |
| [`networking/hub-spoke-with-hub-vcn-net-firewall`](../blueprints/networking/hub-spoke-with-hub-vcn-net-firewall/) | Documented Advanced URL Filtering through an approved external policy and corrected a module reference. |
| [`networking/hub-spoke-with-multicloud-interconnect`](../blueprints/networking/hub-spoke-with-multicloud-interconnect/) | Reviewed the independent FastConnect and IPSec creation switches. |
| [`networking/hub-spoke-with-private-dns-split-horizon`](../blueprints/networking/hub-spoke-with-private-dns-split-horizon/) | Reviewed zones and view attachment. The OCI provider TTL-zero record fix falls outside this root's resources. |
| [`networking/hub-spoke-with-transit-routing-nva-ha`](../blueprints/networking/hub-spoke-with-transit-routing-nva-ha/) | Reviewed optional appliance composition and the published HA operating boundary. |
| [`networking/hub-spoke-with-zpr-micro-segmentation`](../blueprints/networking/hub-spoke-with-zpr-micro-segmentation/) | Documented explicit ZPR deny and corrected the referenced module's tenancy scope. |
| [`networking/multi-tenancy-shared-services`](../blueprints/networking/multi-tenancy-shared-services/) | Reviewed the single-tenancy foundation and cross-tenancy DNS hand-off. |
| [`networking/network-load-balancer`](../blueprints/networking/network-load-balancer/) | Reviewed the guard against ambiguous backend lookup keys. |
| [`networking/regional-prod-nonprod-hubs`](../blueprints/networking/regional-prod-nonprod-hubs/) | Reviewed separate production and non-production foundations. |
| [`networking/standalone-private-endpoint-only`](../blueprints/networking/standalone-private-endpoint-only/) | Reviewed private network defaults and the optional NAT gateway. |
| [`networking/standalone-three-tier-vcn-custom`](../blueprints/networking/standalone-three-tier-vcn-custom/) | Reviewed custom subnet input and VCN composition. |
| [`networking/standalone-three-tier-vcn-defaults`](../blueprints/networking/standalone-three-tier-vcn-defaults/) | Reviewed three-tier defaults and pinned module dependencies. |
| [`networking/standalone-three-tier-vcn-zpr`](../blueprints/networking/standalone-three-tier-vcn-zpr/) | Documented explicit ZPR deny and the administrative tenancy scope. |

### operating-entity

| Root | Review result |
| --- | --- |
| [`operating-entity`](../blueprints/operating-entity/) | Reviewed parent compartment, home-region IAM, groups, and delegated policy scope for one entity. |
| [`operating-entity/multi-operating-entities`](../blueprints/operating-entity/multi-operating-entities/) | Reviewed per-entity compartment maps, home-region IAM, and delegated group and policy scope. |
| [`operating-entity/workload-vending`](../blueprints/operating-entity/workload-vending/) | Reviewed workload compartment, tenancy-level groups, and scoped policy hand-off. |

### operations

| Root | Review result |
| --- | --- |
| [`operations/cost-optimization`](../blueprints/operations/cost-optimization/) | Documented the 24-hour OCI Budget alert evaluation cycle and delivery verification. |

### vmware

| Root | Review result |
| --- | --- |
| [`vmware/azure-avs-ocvs-interconnect`](../blueprints/vmware/azure-avs-ocvs-interconnect/) | Reviewed the pinned base, separate pilot, and connectivity entitlement assumptions. |
| [`vmware/azure-avs-ocvs-onprem-triangle`](../blueprints/vmware/azure-avs-ocvs-onprem-triangle/) | Reviewed independent connectivity legs and the separate rolling upgrade workflow. |
| [`vmware/ocvs`](../blueprints/vmware/ocvs/) | Documented Oracle's November rolling upgrade procedure and prerequisites. |
| [`vmware/ocvs-onprem-hcx`](../blueprints/vmware/ocvs-onprem-hcx/) | Reviewed HCX compatibility requirements and the separation from OCI infrastructure lifecycle. |
