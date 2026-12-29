# Full Stack Disaster Recovery

Start here for `blueprints/disaster-recovery/fsdr`: what it builds, which inputs deserve a careful look, how to run Terraform or the local Ansible wrappers, and where the detailed architecture notes live.

## At A Glance

| Item | Details |
| --- | --- |
| Folder | `blueprints/disaster-recovery/fsdr` |
| Best fit | Creates OCI Full Stack Disaster Recovery primary and standby protection groups, log buckets, and DR plan wiring. |
| Terraform shape | Optional regional log buckets, paired primary and standby DRPGs, and `oci_disaster_recovery_dr_plan.standby`. |
| Inputs to settle first | `standby_region`, `standby_region_key`, `compartment_ocid`, `primary_compartment_ocid`, `standby_compartment_ocid`, `primary_log_bucket_name`, `standby_log_bucket_name`, plus 7 more |
| Outputs to hand off | `blueprint_name`, `name_prefix`, `standby_name_prefix`, `resource_ids`, `primary_dr_protection_group_id`, `standby_dr_protection_group_id`, `primary_log_bucket_name`, plus 2 more |
| Local runner | `terraform plan` for quick iteration; `ansible/plan.yml` and guarded `ansible/apply.yml` for the repo-standard flow. |

## Deployment Purpose

Optionally creates OCI Full Stack Disaster Recovery primary and standby protection
groups, pairs them with the standby role, and creates an optional DR plan on the
standby group. Log buckets can be created here or supplied by name.

The committed `terraform.tfvars.example` explicitly disables log bucket,
protection group, and plan creation. The historical Terraform defaults for log
buckets and DRPGs remain enabled to preserve existing state behavior; always
set these flags explicitly for a new deployment. Enabling protection groups
without bucket creation requires both existing bucket names.
Enabling a plan requires protection groups. This blueprint does not create
replication, destination workload resources, or FSDR IAM policies. Review FSDR,
Object Storage, replication, and protected workload costs before deployment.
A single-region network test cannot validate a cross-region DR lifecycle or
failover.

Upgrade note: the optional plan resource moved from
`oci_disaster_recovery_dr_plan.primary` to
`oci_disaster_recovery_dr_plan.standby`, and its output key changed from
`primary_dr_plan_id` to `standby_dr_plan_id`. Existing deployments need a
reviewed state and role migration; do not apply a replacement plan blindly.

## When To Use This Deployment

- A workload needs OCI FSDR orchestration.
- Primary and standby regions are already selected.
- Protection groups and plan execution need a documented review path.
- You want a reusable control-plane baseline for repeated FSDR drills without
  recreating application resources each time.

## Use Cases

| Use Case | What This Blueprint Provides | What The Workload Must Provide |
| --- | --- | --- |
| Regional switchover drill | Primary and standby DR protection groups, log buckets, and optional plan wiring. | Replicated compute volumes, destination network mappings, and a reviewed switchover plan created from the current standby DRPG. |
| Movable compute recovery | FSDR control plane and log locations. | Compute instances whose attached boot and block volumes are in replicated volume groups, plus destination subnets and hostname/IP choices. |
| Object Storage recovery | DRPGs and log buckets. | Source and destination buckets with Object Storage replication policy configured before adding the bucket as an FSDR member. |
| Database stack orchestration | FSDR DRPGs and plan hand-off points. | Data Guard, Autonomous Database refreshable clone/cross-region design, or the database-specific DR topology required by the service. |
| Customer demo or lab | A stable DRPG baseline plus the optional lab in `examples/real-dr-lab`. | Disposable workload resources, IAM approval, and cleanup discipline after the drill. |

### PostgreSQL and Isolated Compute Drills

OCI Full Stack Disaster Recovery supports switchover and failover for an
existing PostgreSQL DB System and its cross-region warm standby. Verify
replication health first. Register each system in its regional protection
group with the other system as its peer.
[Oracle PostgreSQL member setup](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/manage-disaster-recovery-protection-groups/add-a-postgresql-db-system-to-a-disaster-recovery-protection-group.html)

For moving compute instances, OCI supports destination reserved private IPs
and drill-specific VNIC mappings. Use drill-specific mappings for an isolated
standby network. When configuring the reserved private IP, follow the
provider's mutually exclusive rules for the legacy private IP and hostname
fields and the source VNIC's reservation tag.
[Oracle moving instance setup](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/manage-disaster-recovery-protection-groups/add-a-moving-instance-to-a-disaster-recovery-protection-group.html) ·
[OCI provider DRPG schema](https://docs.oracle.com/en-us/iaas/tools/terraform-provider-oci/latest/docs/r/disaster_recovery_dr_protection_group.html)

This root's member inputs carry the member OCID, type, and movability. Use a
reviewed protection-group configuration that owns the peer-system and VNIC
settings for these workloads. Inspect Terraform plans for membership drift
when using an external configuration workflow.

## What This Deploys

Everything needed for this deployment starts in this folder: Terraform composes the OCI resource
graph, while the local Ansible files provide the same plan/apply/destroy rhythm everywhere
in the repo.

| Kind | Name | Source Or Role |
| --- | --- | --- |
| Resource | `oci_objectstorage_bucket.primary_dr_logs` | Declared directly in `main.tf` |
| Resource | `oci_objectstorage_bucket.standby_dr_logs` | Declared directly in `main.tf` |
| Resource | `oci_disaster_recovery_dr_protection_group.primary` | Declared directly in `main.tf` |
| Resource | `oci_disaster_recovery_dr_protection_group.standby` | Declared directly in `main.tf` |
| Resource | `oci_disaster_recovery_dr_plan.standby` | Optional plan on the associated standby DRPG. |
| Data source | `data.oci_objectstorage_namespace.primary` | Read during plan/apply |
| Data source | `data.oci_objectstorage_namespace.standby` | Read during plan/apply |

Use `variables.tf` as the input contract, then keep real OCIDs, CIDRs, names, and enable flags in an ignored local `terraform.tfvars`.

## Folder Contract

```text
blueprints/disaster-recovery/fsdr/
|-- README.md                  Operator guide for this deployment
|-- architecture/README.md     Detailed Architecture for this deployment
|-- main.tf                    Terraform modules, resources, and data sources
|-- variables.tf               Input contract
|-- outputs.tf                 Deployment hand-off values
|-- providers.tf               OCI provider configuration
|-- versions.tf                Terraform and provider constraints
|-- terraform.tfvars.example   Example input shape
|-- runbooks/
|   `-- windows-ad-domain-joined-compute.md
`-- ansible/
    |-- plan.yml               Local init, validate, and plan
    |-- apply.yml              Guarded init, validate, plan, and apply
    `-- destroy.yml            Guarded destroy
```

## Inputs To Decide

Start with `terraform.tfvars.example`, then create a local ignored `terraform.tfvars` with
real OCIDs, CIDRs, names, recipients, and enable flags.

### Base Tenancy And Naming

| Input | What To Decide |
| --- | --- |
| `tenancy_ocid` | OCI tenancy OCID. |
| `region` | Primary OCI region name. |
| `oci_config_profile` | Optional OCI CLI config profile for local execution. |
| `org` | Short organization prefix used in names. |
| `environment` | Deployment environment name. |
| `region_key` | Short primary OCI region key used in resource names. |
| `defined_tags` | Defined tags applied to resources. |
| `freeform_tags` | Freeform tags applied to resources. |

### Deployment-Specific Decisions

| Input | What To Decide |
| --- | --- |
| `standby_region` | Standby OCI region name. |
| `standby_region_key` | Short standby OCI region key used in resource names. |
| `compartment_ocid` | Default compartment OCID for FSDR resources. Defaults to tenancy_ocid. |
| `primary_compartment_ocid` | Primary-region compartment OCID for FSDR resources. |
| `standby_compartment_ocid` | Standby-region compartment OCID for FSDR resources. |
| `primary_log_bucket_name` | Optional primary-region DR log bucket name. |
| `standby_log_bucket_name` | Optional standby-region DR log bucket name. |
| `log_bucket_storage_tier` | Object Storage tier for DR log buckets. |
| `primary_dr_protection_group_name` | Optional display name for the primary DR protection group. |
| `standby_dr_protection_group_name` | Optional display name for the standby DR protection group. |
| `primary_members` | Primary DR protection group members. |
| `standby_members` | Standby DR protection group members. |
| `dr_plan_display_name` | Optional display name for the standby DR plan. |
| `dr_plan_type` | FSDR plan type, such as SWITCHOVER or FAILOVER. |

### Enable Flags And Switches

| Input | What To Decide |
| --- | --- |
| `enable_dr_log_buckets` | Create Object Storage buckets used by DR protection group logs. |
| `enable_object_events` | Enable Object Storage events on DR log buckets. |
| `enable_bucket_versioning` | Enable versioning on DR log buckets. |
| `enable_dr_protection_groups` | Create primary and standby FSDR protection groups. |
| `enable_dr_plan` | Create a DR plan on the associated standby protection group. |
| `disassociate_trigger` | Increment during reviewed teardown to disassociate the pair before deletion. |

## Outputs And Hand-Off

These outputs are the deployment contract for downstream blueprints, runbooks, customer
notes, or manual hand-off. If an output name changes, update dependent docs and consumers in
the same change.

| Output | Hand-Off Meaning |
| --- | --- |
| `blueprint_name` | Blueprint identifier. |
| `name_prefix` | Standard OCI naming prefix for primary-region resources. |
| `standby_name_prefix` | Standard OCI naming prefix for standby-region resources. |
| `resource_ids` | Map of resource identifiers created by this blueprint. |
| `primary_dr_protection_group_id` | Primary DR protection group OCID. |
| `standby_dr_protection_group_id` | Standby DR protection group OCID. |
| `primary_log_bucket_name` | Primary DR log bucket name. |
| `standby_log_bucket_name` | Standby DR log bucket name. |
| `standby_dr_plan_id` | Plan OCID on the configured standby DRPG. |

## Terraform And Ansible Workflow

Use direct Terraform when you are iterating locally:

```bash
cd blueprints/disaster-recovery/fsdr
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform validate
terraform plan
```

Use the local Ansible wrapper when you want the same runner shape used across the repo:

```bash
cd blueprints/disaster-recovery/fsdr
ansible-playbook -i localhost, ansible/plan.yml
CONFIRM_APPLY=true ansible-playbook -i localhost, ansible/apply.yml
CONFIRM_DESTROY=true ansible-playbook -i localhost, ansible/destroy.yml
```

`apply.yml` and `destroy.yml` are intentionally guarded. Keep that behavior for
customer or shared environments. The generic destroy wrapper does not inject
`disassociate_trigger`; for an associated pair, use the provider's documented
destroy invocation with a trigger value greater than the last applied value:

```bash
terraform plan -destroy -var "disassociate_trigger=1"
terraform destroy -var "disassociate_trigger=1"
```

Review the destroy plan and use the actual next trigger value for that state.
The OCI provider disassociates the protection groups during destroy; verify
both groups and log buckets afterward. This paired teardown has not been live
tested in this review. See the
[OCI provider DRPG resource](https://docs.oracle.com/en-us/iaas/tools/terraform-provider-oci/latest/docs/r/disaster_recovery_dr_protection_group.html).

## Optional Real DR Lab

This blueprint intentionally does not create application resources. To help customers
simulate a real drill, the folder includes an optional lab harness:

```text
examples/real-dr-lab/
```

The lab creates disposable primary/standby VCNs, subnets, Object Storage buckets, a
small primary compute instance, and a replicated boot-volume volume group. It then
outputs the resource IDs and FSDR member hints needed for compute, storage, and
volume-group registration.

Use it when you want to demonstrate a realistic primary-to-standby regional drill:
deploy the FSDR control plane first, deploy the lab workload second, add members to the
current primary DRPG, generate the switchover plan from the current standby DRPG, run
precheck, execute switchover, then switch back.

Keep the lab separate from production state:

```bash
cd blueprints/disaster-recovery/fsdr/examples/real-dr-lab
mkdir -p .work
cp *.tf.example .work/
cp terraform.tfvars.example .work/
for file in .work/*.tf.example; do mv "$file" "${file%.example}"; done
cd .work
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

The lab files are checked in with the `.tf.example` suffix so the repo validator treats
them as a customer simulation harness, not as another managed blueprint entry point.
Keep generated `.tf` files and local Terraform working data in `.work/`.

After the drill, remove FSDR members and plans first, then destroy the lab:

```bash
cd blueprints/disaster-recovery/fsdr/examples/real-dr-lab/.work
terraform destroy
```

The lab is intentionally explicit about cleanup because volume-group and boot-volume
replication can preserve resources after compute termination. If manual cleanup is
needed, disable volume or boot-volume replicas before deleting the preserved volumes.

## Windows AD Domain-Joined Compute

For Windows member servers joined to Active Directory, keep the domain-specific work
in the FSDR runbook or user-defined plan groups. This blueprint creates the FSDR
control plane; it does not configure AD DNS, domain controllers, Kerberos time sync,
SPNs, certificates, monitoring agents, backup jobs, or application bindings.

Before a drill, switchover, or failover, validate that the standby network can reach
the required domain controllers and AD DNS resolvers, that the destination hostname
label and private IP choices are available, and that all attached boot and block
volumes are included in the replicated volume group. For a real switchover or
failover of a Windows member server, do not Sysprep or routinely unjoin/rejoin the
domain; the recovered boot volume carries the same Windows computer identity.

For drills, avoid booting a duplicate domain-joined copy on the same production AD
network with the same hostname and computer account. Use an isolated drill network,
a lab AD environment, or custom FSDR steps that rename, disjoin, or otherwise isolate
the drill copy before it can contact production AD.

Detailed checks and PowerShell validation commands are in:

```text
runbooks/windows-ad-domain-joined-compute.md
```

## Deployment Order

1. Confirm primary and standby regions.
2. Review protected resource IDs and DR group membership.
3. Populate `terraform.tfvars` with region and DR inputs.
4. Run plan and review FSDR objects.
5. Apply infrastructure only; keep failover execution in the runbook flow.

## Architecture

The full detailed Architecture is local to this deployment:

```text
architecture/README.md
```

That file documents the ownership boundary, Terraform components, request flow, state and
output contract, operational boundaries, review checklist, and the expected Terraform +
Ansible output at the end of the deployment.

## Review Before Apply

- Keep drills and failover execution outside normal Terraform apply until reviewed.
- Confirm primary and standby region providers.
- Validate protected resources and IAM permissions before activation.
- Create and execute switchover or failover plans from the current standby DR protection group.
- After a role reversal, review the state file against the new roles before applying changes to the pair.
- For movable compute, confirm every attached boot and block volume is covered by a replicated volume group that is also an FSDR member.
- For Windows AD domain-joined member servers, confirm AD DNS, domain-controller reachability, time sync, hostname label availability, and secure-channel checks are part of the runbook.
- For FSDR drills, do not let a duplicate domain-joined Windows drill copy contact production AD unless that identity conflict is explicitly planned and controlled.
- Do not treat Windows domain controllers as ordinary movable compute members; use an AD-specific DR design.
- For Object Storage members, confirm bucket replication is active before plan generation.
- Confirm the local `architecture/README.md` still matches `main.tf`, `variables.tf`, and `outputs.tf`.
- Confirm no generated Terraform files, state files, plans, or local tfvars are committed.

## Validation

From the repository root:

```bash
./scripts/validate-all.sh
```

The validator checks Terraform formatting, required deployment README files, required
architecture README sections, `terraform init -backend=false`, `terraform validate`, root
Ansible syntax, blueprint-local Ansible syntax, and optional scanners when installed.
It preserves state files, saved plans, and dependency locks.

Last successful validation: 2026-10-15, oracle/oci 9.9.0, Terraform schema and
six mocked cases in `tests/standby-plan.tftest.hcl`. Association, plan creation,
role reversal, disassociation, and cleanup have not been verified against OCI.
Oracle documents that [DR plans belong to an associated standby DRPG](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/manage-dr-plans.html).
