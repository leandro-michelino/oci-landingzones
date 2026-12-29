# Public Operator Runbook

Use this runbook for local repository operations and common landing-zone change
flows. Pattern-specific design checks live in each blueprint's local
`architecture/README.md`.

This file is intentionally safe for the public repository. Keep it generic:
document commands, approval gates, validation flow, and cleanup behavior, but do
not commit customer names, real account/subscription/tenancy identifiers,
private endpoint URLs, support tickets, screenshots, incident timelines, or
cloud output evidence.

## Validate The Repository

1. Confirm the working tree only contains intended changes.
2. Run `./scripts/validate-changed.sh` for a focused iteration check.
3. Run `./scripts/validate-all.sh` from the repository root before broad
   refactors, release cuts, or final merge/push when shared behavior changed.
4. Fix any repository contract guard failures before investigating slower
   Terraform or Ansible failures.
5. Review Terraform fmt/init/validate output for failed blueprint directories.
6. Review Ansible syntax-check output for shared and blueprint-local playbooks.
7. Check that local Terraform work directories, locks, state, and saved plans
   are outside the commit. Retain deployment state and saved plans needed for
   follow-up operations. Use [Clean Generated Files](#clean-generated-files)
   to remove disposable work directories.
8. Re-run validation after fixing any Terraform, Ansible, README, or
   architecture contract failures.

## Validate Only Changed Work

Use this while iterating on a small architecture, blueprint, module, or local
Ansible runner:

```bash
./scripts/validate-changed.sh
```

The changed-scope validator compares committed, staged, unstaged, and untracked
files against `origin/main`, then maps changed files to the nearest deployable
Terraform root. It always runs `scripts/check-repo-contracts.sh`, but only runs
Terraform `fmt/init/validate`, blueprint-local Ansible syntax checks, and
TFLint for the touched roots.

To compare against another branch or commit:

```bash
./scripts/validate-changed.sh --base main
VALIDATE_CHANGED_BASE=origin/release ./scripts/validate-changed.sh
```

Escalate to `./scripts/validate-all.sh` when shared modules, shared Ansible
roles, validation scripts, scanner configs, or repo-wide docs changed enough
that a focused check would miss the blast radius.

## OpenSearch Lifecycle Test

Use this when the OpenSearch blueprint needs real create, OCI verification, and
cleanup coverage after static validation.

```bash
OPENSEARCH_LIFECYCLE_CONFIRM=true \
  scripts/test-opensearch-lifecycle.sh \
  --profile YOUR_OCI_PROFILE \
  --region sa-saopaulo-1
```

The runner uses an ignored local tfvars file by default and can also accept
`--var-file`. It runs Terraform fmt/init/validate, plan, apply, OCI CLI
verification, destroy, and post-destroy state checks. Pass `--keep-resources`
only when the cluster must remain available for manual endpoint or index
validation before a later cleanup run.

## NoSQL Lifecycle Test

Use this when the NoSQL blueprint needs real create, OCI table/index
verification, and cleanup coverage after static validation.

```bash
NOSQL_LIFECYCLE_CONFIRM=true \
  scripts/test-nosql-lifecycle.sh \
  --profile YOUR_OCI_PROFILE \
  --region sa-saopaulo-1
```

The runner uses an ignored local tfvars file by default and can also accept
`--var-file`. It runs Terraform fmt/init/validate, plan, apply, OCI CLI
verification, destroy, and post-destroy state checks. Pass `--keep-resources`
only when the table or secondary index must remain available for manual
validation before a later cleanup run.

## OIC Lifecycle Test

Use this when the Oracle Integration Cloud blueprint needs a real create
attempt, OCI instance verification when creation succeeds, and cleanup coverage
after static validation.

```bash
OIC_LIFECYCLE_CONFIRM=true \
  scripts/test-oic-lifecycle.sh \
  --profile YOUR_OCI_PROFILE \
  --region sa-saopaulo-1
```

The runner uses an ignored local tfvars file by default and can also accept
`--var-file`. It runs Terraform fmt/init/validate, plan, apply, OCI CLI
verification when creation succeeds, destroy, and post-destroy state checks.
Newer OIC types such as `STANDARDX` need `domain_id` or `idcs_access_token`;
legacy types need tenancy entitlement before a real create can succeed.

## Ephemeral Networking Tests (OCI, Azure, AWS)

Use this when networking components should be created for testing and released
immediately afterward.

```bash
scripts/test-networking-lifecycle.sh \
  --blueprint blueprints/networking/aws-oci-hybrid-network-backbone \
  --providers oci,aws
```

Run against all networking blueprints (careful: this can create many resources):

```bash
scripts/test-networking-lifecycle.sh --all-networking --providers oci
```

Behavior:
- Runs `plan -> apply -> destroy` per provider lifecycle playbooks.
- Always attempts provider destroy after apply attempts.
- Uses explicit confirmation env vars internally (`CONFIRM_*`).

### Azure + OCI Transit VM Packet Test

For `blueprints/networking/azure-vwan-oci-drg-transit/` in
`connectivity_mode="without-interconnect"`, enable the OCI IPSec fallback and
set Azure `deployVpnGateway=true`. This uses the classic VNet VPN topology.
The direct connection from the workload VNet to the virtual hub is omitted.

1. Apply the OCI and Azure VPN sessions in the approved lab.
2. Create one Linux VM in OCI transit subnet and one in Azure workload subnet.
3. Confirm route and security wiring before ping:
   - Azure route table: OCI CIDR via `VirtualNetworkGateway`
   - Azure NSG: allow ICMP and SSH from OCI CIDR
   - OCI route table: Azure CIDR via DRG
   - OCI security list: allow ICMP and SSH from Azure CIDR
4. Validate tunnel state:
   - `az network vpn-connection show ...` reports `Connected`
   - `oci network ip-sec-connection get-status ...` shows at least one tunnel `UP`
5. Run in-guest ping from Azure VM to OCI private IP:
   - `az vm run-command invoke ... "ping -c 4 <oci-private-ip>"`
6. Run reverse ping/TCP check from OCI VM to Azure private IP.
7. Set `OCI_CLI_REGION=sa-saopaulo-1` for `ansible/azure-ipsec-verify.yml`.
8. Destroy only after packet tests and evidence capture are complete.
9. Confirm Azure deletion is finished:
   - `az group show -n <rg> --query "properties.provisioningState" -o tsv`
   - `az group wait --name <rg> --deleted`

## Ephemeral Industry Tests

Use this when an industry blueprint needs a real OCI check without turning on
every expensive or quota-sensitive service.

Recommended low-cost paths:
- Secure Desktops: keep `create_desktop_pool = false` and validate monitoring
  alarms or IAM policy wiring before creating desktop pools.
- Telco Cloud Native: validate the hub-spoke network foundation first, then
  enable Vault, OKE, monitoring, and OS Management only after quota and owner
  review.

Checklist:
1. Create a temporary compartment or an explicitly approved test compartment.
2. Keep local `terraform.tfvars` ignored.
3. Run `terraform init`, `terraform validate`, and `terraform plan`.
4. Apply the staged path.
5. Read back the key resources with OCI CLI, such as VCNs, subnets, DRGs,
   alarms, policies, or service-specific outputs.
6. Run a second `terraform plan -detailed-exitcode` to check drift.
7. Destroy disposable resources and verify the compartment or test scope is
   clean.

## Multicloud E2E Evidence

Use this checklist for real Azure/AWS/OCI E2E runs that create disposable cloud
resources. Store the evidence in an approved private location; keep only the
generic checklist and repeatable lessons in this public repo.

Capture privately:
- Cloud account, subscription, tenancy profile, and AWS profile used.
- Regions, Kubernetes/database/model versions, and selected instance classes.
- Resource group, stack, and Terraform name prefixes.
- Public URLs, private endpoints, generated commands, and output contract IDs.
- Direct endpoint test result for each cloud side.
- DNS, Traffic Management, or GSLB FQDN results where the blueprint owns DNS.
- Failover/failback timing, RTO/RPO comparison, and known caveats.
- Explicit destroy confirmation and post-destroy validation.

Common E2E findings to remember:
- AKS + OKE active/passive and EKS + OKE active/passive were previously tested
  with temporary resources and destroyed after validation.
- Azure Container Apps can fail with regional AKS capacity errors; destroy the
  failed resource group and retry in another approved region.
- OCI API Gateway HTTP backend URLs should not include query strings. Put API
  version parameters on client/sample requests.
- AWS DR EC2 bootstrap needs outbound HTTPS and a reachable public path during
  first boot when using the included hello-world test.
- AWS RDS MySQL E2E may need `DbBackupRetentionPeriod=0` and
  `DbPerformanceInsightsEnabled=false` for small/free-tier-compatible instance
  classes. Keep `DbDeletionProtection=true` for long-lived environments and set
  it to `false` only for disposable E2E stacks.

## Simulate Azure And AWS Wrappers

Use this before real cloud-side plan sessions, or whenever shared Azure/AWS
runner behavior changes:

```bash
./scripts/simulate-cloud-deployments.sh
```

The helper discovers every `ansible/azure-plan.yml` and `ansible/aws-plan.yml`
under `blueprints/`, syntax-checks each provider-specific plan/apply/destroy
playbook, then runs the plan wrapper with simulation enabled. Simulation checks
template and parameter paths and exits before any `az` or `aws` command.

Real provider plans still use the normal wrappers:

```bash
ansible-playbook -i localhost, ansible/azure-plan.yml
ansible-playbook -i localhost, ansible/aws-plan.yml
```

## Review The Whole Project

Use this when doing a repository hygiene pass rather than a single blueprint
change.

1. Run `./scripts/check-repo-contracts.sh` to catch missing blueprint files,
   forbidden repeated documentation fragments, and local Ansible runner drift.
2. Confirm no generated artifacts are present with `git status --short` and the
   cleanup patterns in [Clean Generated Files](#clean-generated-files).
3. Search for stale markers before committing:

   ```bash
   rg -n 'T(O)DO|F(I)XME|X(X)X|scaff[o]ld|placeh[o]lder|source\s*=\s*"\.\.?' . \
     --glob "!RELEASE-NOTES.md" \
     --glob "!docs/DEPLOYMENT-GUIDE.md" \
     --glob "!ansible/roles/validation/tasks/main.yml"
   ```

4. Review any broad network defaults such as `0.0.0.0/0` against the blueprint
   purpose. Public web-tier examples may intentionally allow HTTP/HTTPS, but
   administrative access should use specific CIDRs.
5. Run `./scripts/validate-all.sh` for Terraform fmt/init/validate and Ansible
   syntax checks across the repository, including the shared validation
   playbook. The script drives Terraform and Ansible checks directly by
   default. Set `VALIDATE_ALL_ANSIBLE_ROLE=1` to run the shared validation
   role after Terraform validation as an alternative to the subsequent
   scanner, syntax, and wrapper simulation steps.

### Terraform Registry TLS Behind Corporate Proxies

Prefer installing the corporate root CA so Terraform can verify
`registry.terraform.io` normally. If a managed proxy presents a legacy
Common Name-only certificate and Terraform fails with an `x509` standards
compliance error, use the explicit compatibility switch:

```bash
TERRAFORM_ALLOW_LEGACY_X509_CN=true ./scripts/validate-all.sh
```

The same switch is honored by the Ansible Terraform runner for
plan/apply/destroy. It sets `GODEBUG=x509ignoreCN=0` only for Terraform
commands launched through the repository scripts or Ansible roles.

## Add Or Change A Blueprint

1. Create or update the deployable Terraform files in the blueprint folder.
2. Keep `terraform.tfvars.example` safe: no real OCIDs, secrets, email
   addresses, or customer-specific values.
3. Update the blueprint `README.md` with purpose, inputs, outputs, workflow,
   validation, and review notes.
4. Update `architecture/README.md` with a detailed Architecture diagram, Terraform
   components, deployment flow, architecture notes, and review checklist.
5. Add or update local `ansible/plan.yml`, `ansible/apply.yml`, and
   `ansible/destroy.yml` when the blueprint is deployable.
6. Run `./scripts/validate-changed.sh` for a focused contract, Terraform, and
   Ansible check.
7. Run `./scripts/validate-all.sh` before final release or when shared
   behavior changed.
8. Update `docs/DEPLOYMENT-PATTERN-CATALOG.md`, `docs/ROADMAP.md`,
   `docs/DEPLOYMENT-GUIDE.md`, `VARIABLES.md`, `RELEASE-NOTES.md`, and the
   root `README.md` when the blueprint should be visible in the deployment
   menu or introduces new operator-facing inputs.

## Read Terraform And Ansible Outputs Clearly

Use the following output categories consistently in blueprint operations:

1. `blueprint_name`:
Treat as the stable deployment identifier for reports and automation.
2. `name_prefix`:
Use for deterministic naming across follow-on resources and scripts.
3. `resource_ids`:
Treat as the machine-readable hand-off map for integration, import, and cleanup.
4. `*_contract` outputs:
Use these as runbook contracts (connectivity, routing, failover, traffic, or GitOps intent).
5. provider-runner summaries:
AWS and Azure runners now emit explicit plan/apply/destroy summaries and JSON outputs so operators can capture results without parsing raw CLI output.

## Plan Extension Adoption

Use this when a customer asks whether they can consume only an extension or
should deploy the full base first.

1. Choose extension-only when compartments, IAM boundaries, VCNs, subnets, NSGs,
   service dependencies, and policy ownership already exist outside this repo.
2. Choose base-plus-extension when this repo should create the shared
   governance, networking, ownership, and operations foundation before the
   add-on service.
3. For extension-only, sparse-checkout the extension folder, add
   `ansible/roles/terraform_runner` only when local Ansible runners are needed,
   and populate local tfvars with existing OCIDs and service values.
4. For base-plus-extension, deploy Core or CIS, Networking, optional Operating
   Entity or Workload Vending, optional Operations, then pass reviewed outputs
   into the extension tfvars.
5. Review the extension `architecture/README.md` before apply so trust
   boundaries, public exposure, IAM statements, DNS, certificates, image tags,
   and event triggers are intentional.
6. Keep remote state and cross-blueprint output wiring in the customer pipeline
   or environment layer, not as committed local tfvars.

## Clean Generated Files

1. Validation keeps local `.terraform/` and `.terraform.lock.hcl` by default
   for faster reruns. To remove disposable Terraform work directories after
   a check, use:

   ```bash
   VALIDATION_CLEAN_TERRAFORM_WORKDIRS=1 ./scripts/validate-all.sh
   VALIDATION_CLEAN_TERRAFORM_WORKDIRS=1 ./scripts/validate-changed.sh
   ```
2. For manual cleanup of Terraform work directories and Finder metadata under
   `blueprints/` and `modules/`, run:

   ```bash
   make clean
   ```

3. Keep deployment state, saved plans, and dependency locks in their approved
   locations. Run `git status --short` before committing.

## Add A New Operating Entity

1. Confirm the core landing zone is available.
2. Confirm the required networking blueprint is available if this entity needs a
   network attachment.
3. Create or update the local architecture notes in
   `blueprints/operating-entity/architecture/README.md`.
4. Prepare operating entity variables:
   - `entity_code`
   - `entity_name`
   - `parent_compartment_ocid`
   - `workload_compartments`
   - `admin_group_name`
   - `auditor_group_name`
   - `defined_tags`
   - `freeform_tags`
5. Run `terraform plan` from `blueprints/operating-entity/`.
6. Review compartments, delegated groups, IAM policy scope, and tag outputs.
7. Apply after approval.

## Rotate Terraform Credentials

1. Create replacement OCI API key material.
2. Update the local or approved external secret store.
3. Validate `terraform plan` on a non-production environment.
4. Remove the old API key from OCI IAM.
5. Record the rotation date in the operational log.

## Extend Budgets

1. Confirm the budget owner and cost center.
2. Update the relevant environment variable file.
3. Run `terraform plan`.
4. Confirm notification recipients.
5. Apply after finance or platform owner approval.

## Respond To Critical Cloud Guard Findings

1. Capture finding ID, target compartment, resource OCID, and detector rule.
2. Confirm whether the resource is managed by Terraform.
3. If Terraform-managed, patch the module or blueprint instead of editing OCI
   resources manually.
4. Run plan and review blast radius.
5. Apply remediation and confirm the finding is closed or suppressed with a
   documented reason.
