# Release Notes

## Unreleased

### Repository documentation and OCI/GCP integrations

- Reconciled the blueprint, architecture and reusable module inventories with
  the deployment sources. Corrected active operator guides, input and output
  references, and the guidance for preserving local deployment artifacts.
- Added an Oracle Database@Google Cloud integration for workloads on an existing
  private GKE cluster, with opt-in, per-secret access for the application's
  Kubernetes service account.
- Added Apigee X and OKE integration for an existing environment and cluster,
  including a Hello World API and a temporary OKE smoke-test runner that verifies
  namespace cleanup.
- Documented the [disposable OKE lab](docs/multicloud/OKE-HELLO-API-LAB.md),
  including OCI and GCP naming rules, a Kubernetes API TLS preflight, and the
  [live infrastructure and cleanup results](docs/OKE-HELLO-API-VALIDATION-20261229.md).
- Added a local mTLS test for the Hello World API and an Apigee proxy XML check.
  The [lab runbook](docs/multicloud/OKE-HELLO-API-LAB.md) records the zero-GCP-cost
  test scope and the OCI Cloud Shell private-network option.
- Added the optional [Apigee X Evaluation edge](blueprints/extensions/apigee-oke-api/evaluation-edge/)
  Terraform root for a dedicated VPC, a regional Private Service Connect
  endpoint group, and a global external HTTPS load balancer.
- Verified the [Apigee Evaluation to OKE path](docs/APIGEE-OKE-EVALUATION-VALIDATION-20261229.md),
  including the authorized Hello response, API key and client certificate
  rejection checks, and infrastructure teardown in both clouds.
- Updated changed-scope Terraform validation to check mocks for the providers
  declared by each root, including standalone Google Cloud roots.
- Recorded [validation scope and limits](docs/REPOSITORY-DOCUMENTATION-REVIEW-20261229.md).

### December 2026 review

- Refreshed cloud service guidance for OKE versions, OCI Service Mesh retirement,
  Generative AI, managed databases, identity domains, and ZPR. See the
  [blueprint-by-blueprint review](docs/REPOSITORY-REVIEW-20261229.md).
- Added opt-in MySQL 8.4 examples for the OCI/AWS and OCI/GCP recovery
  foundations, and explicit two-stage teardown controls for protected GCP
  companion workloads.
- Refreshed editable architecture diagrams and PNGs using the corresponding
  AWS, OCI, Azure, and Google Cloud icons.

### Added

- Eight deployable roadmap blueprints: Autonomous Database, OCI Generative AI
  private landing zone, OCI DevOps pipeline, Observability, Oracle Integration
  Cloud, Oracle Analytics Cloud, Healthcare / PCI compliance, and OKE Service
  Mesh.
- Repository-level Architecture index under `docs/architecture/`.
- Text-first delivery roadmap under `docs/ROADMAP.md`.
- Validation contract notes in `tests/README.md`.
- Fast repository contract guard for repeated documentation fragments,
  blueprint file completeness, and blueprint-local Ansible runner wiring.
- Changed-scope validation entry point for focused blueprint, architecture,
  module, and Ansible edits.
- Cost Optimization operations blueprint with cost-tracking tags, optional tag
  defaults, budgets, notifications, optional Monitoring alarms, optional
  Optimizer profiles, and FinOps IAM policy wiring.
- Oracle APEX on Autonomous Database blueprint with ADB metadata lookup,
  optional private load balancer and ORDS backend wiring, optional Vault secret
  hand-off, and APEX/ORDS outputs.
- Oracle Functions extension blueprint with optional image repository,
  Functions application, image-based functions, API Gateway routes, Events
  triggers, IAM policy statements, and a small Python FDK sample.
- AI-first blueprint wave with GenAI gateway, fine-tuning, guardrails, document
  intelligence, embedding pipeline, multi-agent orchestration, OCI AI Services,
  OpenSearch search/vector platform, and event-driven application platform.
- Roadmap service-gap blueprint wave with AI Agents RAG, MySQL HeatWave, Redis
  Cache, Security Posture Automation, Network Load Balancer, and Secure
  Desktops, including the dated Windows 10/11 BYOL guardrail for Secure Desktops.
- Search discoverability guide with recommended GitHub repository description,
  topics, and search-friendly summary text for Google, Bing, and GitHub search.
- Roadmap service-gap section for OCI service-gap candidates, including NoSQL,
  Data Safe, Secure Desktops, Data Flow, Data Integration, Certificates,
  AI Services, OCVS, Process Automation, Network Load Balancer, Email Delivery,
  Threat Intelligence, and follow-on backlog patterns.
- BYOL and license-model matrix covering database, analytics, integration,
  Windows Compute, RHEL BYOI/BYOS, Secure Desktops, Exadata follow-on database
  layers, WebLogic, GoldenGate, Content Management, and OCVS guidance.
- Blueprint generator for naming-compliant Terraform, Ansible, README,
  architecture README, and tfvars scaffolds.
- Generated `BLUEPRINTS.md` index backed by discovered deployable blueprint
  folders.
- Markdown link checker for local README, catalog, and architecture links.
- Make targets for validation, changed-scope checks, cleanup, blueprint
  scaffolding, index generation, and Markdown link checks.
- Azure/AWS cloud deployment simulation helper for provider wrapper syntax,
  template, and parameter wiring checks without cloud-side changes.
- FortiGate HA hub-spoke networking blueprint with new VCN/subnet creation,
  active-passive FortiGate nodes, secondary untrust/trust/HA VNICs, optional
  floating private IPs, and optional SDN connector IAM failover policy.

### Changed

- Performed a full repository documentation audit to ensure Markdown guides are
  current and consistently written in English, and refreshed wording where
  needed for clarity and consistency.
- Reworked the main README into a friendlier outcome-first landing page with
  quicker navigation, lighter prose, and clearer operator paths.
- Removed redundant family-level blueprint README files that duplicated the
  central deployment catalog and architecture inventory.
- Normalized blueprint `local.name_prefix` values to the standard
  `org-environment-region_key` OCI naming prefix and added an automated naming
  convention guard to the repository contract checks.
- Updated the repository documentation inventory to reflect 78 deployable
  blueprints across 13 families and linked each blueprint to its local Architecture
  architecture review file.
- Added license-model validation for Autonomous Database and Oracle Analytics
  Cloud, surfaced the Oracle Integration BYOL flag in examples, and wired OCI
  Compute `licensing_configs` through network appliance blueprints for eligible
  Windows BYOL images.
- Enhanced every deployment-local Architecture with a consistent legend,
  control lane, trust boundary, dependency flow, traffic or signal path, review
  focus, and hand-off lane.
- Cleaned stale setup-marker wording from contribution, FSDR, and ZPR
  documentation surfaces so they match the current deployable blueprint state.
- Added a whole-project review runbook flow and ignored local Ansible async
  artifacts.
- Guarded validation against self-invocation by keeping `validate.yml` out of
  the playbook syntax-check loop it executes.
- Made `scripts/validate-all.sh` shell-native by default for Terraform,
  contract checks, optional scanners, and shared/blueprint-local Ansible syntax
  checks so full validation does not depend on a long-running Ansible role
  subprocess.
- Tightened Azure/AWS runner behavior with explicit simulation mode, cloud
  artifact contract checks, and Azure template-file validation before what-if.
- Scoped generic YAML pre-commit parsing away from CloudFormation templates that
  intentionally use AWS intrinsic tags such as `!Ref` and `!GetAtt`.
- Aligned the default Terraform plan artifact with ignore and cleanup rules by
  using `tfplan.tfplan`.
- Normalized remaining composite blueprint module sources to release-pinned Git
  refs so sparse-checkout and single-folder use stay consistent.
- Added validation to block local `../` Terraform module sources in deployable
  blueprints.
- Extended validation cleanup to remove generated plan files and `.DS_Store`
  metadata in both Ansible and shell fallback paths.
- Added a repository contract check that keeps the Architecture inventory count
  aligned with discovered deployable blueprint entry points.
- Added retry handling for `terraform init` during full validation so transient
  remote module download failures do not stop otherwise healthy checks.
- Hardened AWS CloudFormation deployment templates with private subnet defaults,
  encrypted VPC Flow Logs, described security group rules, restricted egress,
  IMDSv2 and encrypted root volume for EC2, KMS-backed EKS secret encryption,
  EKS control-plane logging, and RDS standby security controls.
- Enabled object events on cross-cloud DR evidence buckets and scoped Oracle
  Digital Assistant NSG rules to stateless HTTPS ingress plus CIDR-bound HTTPS
  egress.
- Kept `terraform_tflint` out of the default pre-commit hook set so optional
  scanner availability stays consistent with the validation script.
- Wired shared Terraform environment handling into validation and destroy
  scripts so local and Ansible Terraform commands use the same automation,
  plugin-cache, and guarded TLS compatibility settings.
- Injected the repository Ansible configuration into validation syntax checks
  so blueprint-local runners resolve shared roles consistently.
- Replaced the optional `tfsec` validation path with Trivy config scanning and
  added explicit scanner configs for TFLint, Checkov, Trivy, and Ansible Lint.
- Refreshed repository documentation around the Oracle Functions blueprint,
  including variable references, security expectations, and blueprint
  delivery checklist guidance.
- Clarified customer usage paths for extension-only deployments and full
  base-plus-extension deployments across the main guide, runbook, catalog, and
  architecture index.
- Promoted the AI / GenAI roadmap entries from planned-only notes into
  deployable blueprint folders with Terraform, Ansible runners, README files,
  and detailed Architecture pages.
- Added README badges for license, Terraform version, validation, and optional
  security scanners.
- Wired the generated blueprint index and Markdown link checker into repository
  contract validation.

### Removed

- Empty test `.gitkeep` placeholders.

## v0.2.1 - 2026-05-13

### Changed

- Replaced every deployment-local `architecture/README.md` with a real
  deployment-specific Architecture that shows the OCI components,
  dependency order, traffic flow, trust boundaries, Terraform components, and
  local Terraform + Ansible workflow for that exact blueprint.
- Removed the previous generic file-contract architecture narrative from the
  architecture folders so each folder now documents what its deployment
  actually builds or references.

## v0.2.0 - 2026-05-13

### Added

- Release `v0.2.0` source references across deployable blueprints and
  release-facing documentation so single-folder and sparse-checkout users fetch
  the current repository release.
- Blueprint-local Ansible `plan.yml`, `apply.yml`, and `destroy.yml` runners
  for every deployable architecture folder.
- Full Terraform resource delivery wiring for identity, compliance,
  disaster recovery, private data platform, telco cloud-native, and remaining
  service extension blueprints that were previously lighter documentation
  shapes.
- OCI OS Management Hub module resources for managed instance groups and
  scheduled jobs.
- Detailed, deployment-specific Architecture pages for every blueprint,
  including Terraform components, request flow, architecture review notes, and
  review checklists.
- Operator-friendly deployment READMEs for all 37 blueprint folders, including
  At A Glance summaries, input decision tables, output hand-off tables,
  workflow commands, deployment order, review checks, and validation guidance.
- Main README banner and a cleaner user journey for choosing, reviewing,
  validating, and running blueprints.

### Changed

- Simplified the README layout to keep only the main README plus each
  deployment README and each deployment-local `architecture/README.md`.
- Reworked generated architecture documentation into fixed-width Architecture diagrams
  that reflect each folder's actual Terraform and Ansible file contract.
- Updated validation guardrails so every Terraform blueprint must keep its
  deployment README, architecture README, At A Glance sections, Architecture design,
  Terraform components, request flow, review checklist, and Terraform + Ansible
  workflow sections.
- Expanded the deployment pattern catalog and root README language to make the
  repository easier to scan without losing the engineering details.

### Removed

- Redundant category, module, script, Ansible, and shared architecture README
  files that duplicated the deployment-local documentation.
- Rendered architecture exports and legacy diagram source files that made the
  repository heavier without improving reviewability.

## v0.1.0 - 2026-05-12

### Added

- Initial project README.
- Base repository structure for modules, blueprints, environments, docs, tests,
  and scripts.
- Initial Terraform placeholders for planned modules and blueprints.
- Initial Ansible inventories, playbooks, roles, and local orchestration
  structure.
- Dedicated opt-in CIS Level 1 and Level 2 landing zone blueprint folders.
- CIS Level 1 and Level 2 wrappers wired to the available core/IAM
  foundation while remaining opt-in.
- Repository cleanup guidance for generated state, lock, plan, cache,
  and local test artifacts.
- Core delivery for landing zone compartments and governance
  tagging.
- Governance logging delivery for core log groups, optional service logs,
  VCN flow-log shortcuts, saved searches, and opt-in tenancy audit retention.
- Cloud Guard delivery for tenancy configuration, default landing zone
  target, optional detector/responder recipe attachments, and additional
  targets.
- Vault/KMS delivery for opt-in landing zone vaults and master encryption
  keys.
- Security Zones delivery for opt-in landing zone compartment guardrails
  using approved security recipes.
- Vulnerability Scanning Service delivery for opt-in host and container
  scan recipes and targets.
- Governance budgets delivery for opt-in landing zone budgets and budget
  alert rules.
- Governance Events delivery for ONS notification topics, subscriptions,
  default IAM change rules, and custom Events rules.
- Monitoring delivery for opt-in alarms, notification topics, and
  subscriptions.
- IAM foundation delivery for IAM groups, dynamic groups, and
  scoped policies.
- Networking foundation delivery for reusable hub VCN, spoke VCN,
  DRG, IPSec VPN, OCI Network Firewall, FastConnect, private DNS, ZPR, Bastion,
  and network virtual appliance modules.
- Operating entity delivery for single operating entity,
  multi-operating-entity, and workload vending blueprints using reusable
  compartment, group, and policy modules.
- Extension delivery for opt-in OKE, API Gateway, Streaming, WAF,
  and Exadata blueprints with resource creation disabled by default.
- Deployable networking foundations for standalone three-tier, standalone
  private-only, custom standalone, standalone ZPR, brownfield VCN references,
  DRG hub-spoke, IPSec, FastConnect, Bastion, OCI Network Firewall, NVA,
  private DNS, ZPR micro-segmentation, dual-region DR, multicloud, shared
  services, transit NVA HA, and regional prod/nonprod hub blueprints.
- Example tfvars and deployment notes for operating entity onboarding,
  multi-entity onboarding, and workload vending.
- Ansible-backed validation that discovers available Terraform blueprints,
  uses a Terraform plugin cache, bounds slow Terraform checks with timeouts, and
  cleans generated Terraform artifacts after validation.
- Standalone-consumable blueprint architecture folders that use pinned Git
  module sources instead of local relative module paths.
- Self-contained deployment README files and local architecture image locations
  across core, CIS, identity, networking, operating entity, and extension
  blueprints.
- Expanded deployment pattern catalog with new compliance, disaster recovery,
  operating entity, networking, data platform, and industry blueprint
  placeholders.
- Project guardrails for ignore rules, pre-commit checks, contribution flow, and
  security handling.
- Initial documentation for naming conventions, deployment flow, CIS mapping,
  variables, architecture diagrams, runbooks, and the core blueprint.

### Changed

- Removed unused `region_key_map` local configuration blocks from modules so
  module locals only keep values currently used by Terraform.
- Reworked the repository validation helper so `scripts/validate-all.sh`
  delegates to Ansible when available, with a shell fallback for minimal local
  environments.
- Broadened Ansible validation discovery across Terraform blueprints, made
  scaffold markers fail validation, and moved generated Terraform artifact
  cleanup into an `always` block.
- Reworked bootstrap so the shell helper delegates to Ansible and the Ansible
  role owns reusable bootstrap checks.
