# OCI + AWS MySQL HeatWave DR Foundation (OCI Primary)

Start here for `blueprints/data-platform/oci-aws-mysql-heatwave-dr`: what it builds, which inputs deserve a careful look, how to run Terraform or the local Ansible wrappers, and where the detailed architecture notes live.

## At A Glance

| Item | Details |
| --- | --- |
| Folder | `blueprints/data-platform/oci-aws-mysql-heatwave-dr` |
| Best fit | OCI primary and AWS standby foundation with dedicated Interconnect preferred and separately configured optional VPN, replication, DNS and failover. |
| Terraform shape | `oci_core_vcn.primary`, `oci_core_route_table.primary_db`, `oci_core_security_list.primary_db`, `oci_core_subnet.primary_db`, `oci_core_drg.primary`, `oci_core_cpe.aws`, `oci_core_ipsec.aws`, `oci_mysql_mysql_db_system.primary`, `oci_mysql_heat_wave_cluster.primary`, `terraform_data.*_contract` |
| Inputs to settle first | `enable_interconnect_connectivity`, `fastconnect_virtual_circuit_id`, `aws_private_connection_id`, `enable_ipsec_connectivity`, `aws_cpe_public_ip`, `aws_replication_cidr`, `create_db_system`, `create_heatwave_cluster`, `oci_primary_endpoint`, `aws_secondary_endpoint`, `target_rto_minutes`, `target_rpo_minutes` |
| Outputs to hand off | `resource_ids`, `oci_network_contract`, `connectivity_contract`, `replication_contract`, `dns_failover_contract`, `runbook_contract` |
| Local runner | `terraform plan` for iteration, `ansible/plan.yml` and guarded `ansible/apply.yml` for standard flow |

## Deployment Purpose

Define an OCI-primary MySQL HeatWave DR foundation. This blueprint can create
the OCI database, private network, dedicated-transport DRG/routes and a
separate optional static-route IPSec leg. The AWS template can create a private RDS endpoint. The repository
does not create an AWS VPN gateway or VPN connection, AWS route to OCI, MySQL
replication channel, or DNS cutover. Its replication and failover outputs are
handoff contracts, not evidence that DR is operational.

## When To Use This Deployment

- OCI must stay primary for write traffic and governance.
- AWS is required as a standby cloud target.
- Database failover and failback must be operationally documented.
- Cross-cloud data transport must be private and encrypted.

## Use Cases

| Use Case | Why This Blueprint Fits |
| --- | --- |
| OCI-primary cross-cloud DR | Keeps the production write path in OCI while preparing AWS as a standby endpoint. |
| DR tabletop and runbook validation | Produces replication, DNS, connectivity, and runbook contracts that can be used in exercises before a real incident. |
| Cross-cloud network preparation | Can create the OCI DRG, CPE, and IPSec connection; the AWS VPN edge, tunnel setup, and routes require a separate implementation and verification. |
| MySQL HeatWave resilience planning | Keeps OCI primary resources and AWS standby artifacts together for review before integration and drills. |
| Evidence and operations hand-off | Optional bucket, alert topic, endpoint contracts, and RTO/RPO values support audit and operations teams. |

## What This Deploys

| Kind | Name | Purpose |
| --- | --- | --- |
| OCI networking | `oci_core_vcn.primary`, `oci_core_subnet.primary_db`, `oci_core_route_table.primary_db`, `oci_core_security_list.primary_db` | Private database subnet with no Internet Gateway or default route. |
| OCI connectivity | `oci_core_drg.primary`, `oci_core_cpe.aws`, `oci_core_ipsec.aws`, `oci_core_drg_attachment.primary_db` | Conditional OCI DRG/routes for dedicated transport, plus an independently optional static-route IPSec leg. |
| OCI database | `oci_mysql_mysql_db_system.primary`, `oci_mysql_heat_wave_cluster.primary` | Primary MySQL HeatWave service components. |
| OCI operations | `oci_objectstorage_bucket.lakehouse`, `oci_ons_notification_topic.dr_alert` | Optional lakehouse/evidence storage and alerting surface. |
| Contracts | `terraform_data.oci_network_contract`, `terraform_data.connectivity_contract`, `terraform_data.replication_contract`, `terraform_data.dns_failover_contract`, `terraform_data.runbook_contract` | Machine-readable runbook and integration metadata. |

The primary subnet permits application MySQL ingress from
`oci_app_ingress_allowed_cidr`. It also permits MySQL ingress from the explicit
`aws_replication_cidr` when either dedicated Interconnect or IPSec is enabled.

AWS standby deployment artifacts are under `aws/` and executed through
`ansible/aws-plan.yml`, `ansible/aws-apply.yml`, and `ansible/aws-destroy.yml`.

## Folder Contract

```text
blueprints/data-platform/oci-aws-mysql-heatwave-dr/
|-- README.md
|-- architecture/README.md
|-- main.tf
|-- variables.tf
|-- outputs.tf
|-- providers.tf
|-- versions.tf
|-- terraform.tfvars.example
|-- hello-world/index.html
|-- aws/
|   |-- main.yaml
|   |-- parameters.example.json
|   `-- README.md
`-- ansible/
    |-- plan.yml
    |-- apply.yml
    |-- destroy.yml
    |-- aws-plan.yml
    |-- aws-apply.yml
    |-- aws-destroy.yml
    |-- serve-hello-world.yml
    `-- stop-hello-world.yml
```

## Inputs To Decide

Start from `terraform.tfvars.example`, then fill a local ignored
`terraform.tfvars` with real OCI, AWS, and endpoint values.

For a new OCI DB system, set `db_shape_name` to an ECPU shape such as the
example's `MySQL.2`. OCI stopped allowing new OCPU DB systems on March 13,
2026. The legacy variable default is retained for existing deployments. Review
size, availability, cost and the Terraform plan before changing an existing
instance's shape. The [Interconnect overlay](interconnect.tfvars.example)
assumes the base input file supplies the database settings.
[MySQL supported shapes](https://docs.oracle.com/en-us/iaas/mysql-database/doc/supported-shapes.html)

### Base Tenancy And Naming

| Input | What To Decide |
| --- | --- |
| `tenancy_ocid` | OCI tenancy OCID. |
| `current_user_ocid` | OCI user OCID used for local execution or bootstrap. |
| `region` | OCI region for primary resources. |
| `home_region` | OCI tenancy home region. |
| `oci_config_profile` | Optional OCI CLI profile. |
| `org` | Organization naming prefix. |
| `environment` | Environment name. |
| `region_key` | Short region key used in naming. |

### Deployment-Specific Decisions

| Input | What To Decide |
| --- | --- |
| `oci_is_primary` | Must remain `true` in this blueprint variant. |
| `enable_oci_primary_network` | Build OCI network resources in this deployment. |
| `enable_ipsec_connectivity` | Build DRG/CPE/IPSec resources in this deployment. |
| `require_complete_dr_contracts` | Keep true for operational handoff; set false only for an intentionally incomplete foundation plan. |
| `aws_cpe_public_ip` | AWS VPN endpoint public IP for OCI CPE. |
| `aws_replication_cidr` | AWS CIDR allowed for replication path. |
| `create_db_system` | Build OCI MySQL DB System now or reference an existing one. |
| `create_heatwave_cluster` | Build HeatWave cluster now or reference an existing one. |
| `oci_primary_endpoint` | Primary DB endpoint used in replication and DNS contracts. |
| `aws_secondary_endpoint` | Secondary DB endpoint used in replication and DNS contracts. |
| `replication_channel_name` | Logical replication channel identifier for runbooks. |
| `target_rto_minutes` | RTO objective for failover readiness. |
| `target_rpo_minutes` | RPO objective for replication lag tolerance. |

## Outputs And Hand-Off

| Output | Meaning |
| --- | --- |
| `resource_ids` | Complete resource/contract ID map for integration and cleanup automation. |
| `oci_network_contract` | OCI network topology hand-off metadata. |
| `connectivity_contract` | IPSec connectivity details and expected cross-cloud CIDR scope. |
| `replication_contract` | Replication expectations and a `complete` flag for nonblank endpoints; it does not create a channel. |
| `dns_failover_contract` | DNS cutover expectations and a `complete` flag for nonblank endpoints; it does not update DNS. |
| `runbook_contract` | Failover/failback sequence and objective metadata. |
| `oci_mysql_primary_endpoints` | OCI DB endpoint metadata when DB System is created here. |

## Terraform And Ansible Workflow

Terraform direct:

```bash
cd blueprints/data-platform/oci-aws-mysql-heatwave-dr
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform validate
terraform plan
```

Ansible wrappers:

```bash
cd blueprints/data-platform/oci-aws-mysql-heatwave-dr
ansible-playbook -i localhost, ansible/plan.yml
CONFIRM_APPLY=true ansible-playbook -i localhost, ansible/apply.yml
CONFIRM_DESTROY=true ansible-playbook -i localhost, ansible/destroy.yml
```

AWS standby sessions:

```bash
cd blueprints/data-platform/oci-aws-mysql-heatwave-dr
ansible-playbook -i localhost, ansible/aws-plan.yml
CONFIRM_AWS_APPLY=true ansible-playbook -i localhost, ansible/aws-apply.yml
CONFIRM_AWS_DESTROY=true ansible-playbook -i localhost, ansible/aws-destroy.yml
```

The AWS CloudFormation template exposes RDS lifecycle and cost controls:

- `DbDeletionProtection=false` for disposable test stacks that are short-lived.
- `DbBackupRetentionPeriod=0` for accounts or plans that reject seven-day
  retention during short-lived tests.
- `DbPerformanceInsightsEnabled=false` for small instance classes or regions
  that do not support Performance Insights.
- Stack-scoped names are used for VPC, subnet group, security group, and RDS
  tags so repeated disposable AWS stack runs do not collide.

Illustrative AWS RDS parameters to review against the target account and region:

```text
AWS region: eu-west-1
Engine: mysql
Instance class: db.t4g.micro
Deletion protection: false
Backup retention: 0
Performance Insights: false
Publicly accessible: false
```

After AWS apply, feed `AwsStandbyEndpoint` and `AwsStandbyPort` back into
Terraform as `aws_secondary_endpoint`. The endpoint value alone does not
configure replication. Complete AWS VPN routing, seed the replica, configure
the MySQL replication channel and TLS, validate lag, and rehearse DNS cutover
and failback before describing the architecture as DR-ready.

## Architecture

Detailed Architecture is in:

```text
architecture/README.md
```

## Hello World Page

Use the sample page to present the application path and DR intent in technical
walkthroughs:

```bash
cd blueprints/data-platform/oci-aws-mysql-heatwave-dr
ansible-playbook -i localhost, ansible/serve-hello-world.yml
# open http://127.0.0.1:18083
ansible-playbook -i localhost, ansible/stop-hello-world.yml
```

## Review Before Apply

- Confirm OCI remains primary and AWS remains standby.
- Confirm the paid OCI MySQL/HeatWave, AWS RDS/VPN, and storage costs before
  enabling those resources. No cross-cloud live lifecycle was run on 2026-10-15.
- Confirm IPSec CIDR and CPE public IP values are correct.
- Confirm MySQL credential handling is secure and not committed.
- Confirm endpoints for replication and DNS contracts are accurate.
- Confirm RDS deletion protection is disabled only for disposable AWS runs and
  enabled for long-lived environments.
- Confirm backup retention and Performance Insights settings match the AWS
  account, region, instance class, and cost model.
- Confirm architecture/README.md still matches Terraform and Ansible behavior.

## Validation

From repository root:

```bash
./scripts/validate-changed.sh
./scripts/validate-all.sh
```

## Repository-wide transport review — 2026-11-04

Prefer a supported native Interconnect or reviewed private partner circuit for private cross-cloud workload traffic. VPN is a separately configured backup or alternative when dedicated connectivity cannot be used. FastConnect/Interconnect and VPN must use separate connectors and transport segments; application replication/API arrows describe a different relationship. This design preference does not create missing gateways, circuits, VPN peers, route policy or automatic failover; prerequisites shown as external remain operator-owned.

See the [repository review](../../../docs/REPOSITORY-REVIEW-20261104.md) and [dated commercial region matrix](../../../docs/multicloud/INTERCONNECT-REGIONS.md). Availability, activation, permissions and traffic need separate acceptance.

## Dedicated transport without VPN

Set `enable_interconnect_connectivity=true` and supply `fastconnect_virtual_circuit_id` and `aws_private_connection_id`. The root creates its DRG, VCN attachment, remote-prefix route and scoped TCP 3306 ingress independently of `enable_ipsec_connectivity`. It creates or inspects neither circuit. In a staged handoff, obtain this root's DRG output and attach the activated FastConnect circuit to that exact DRG externally; configure the AWS edge and symmetric return path separately. Native AWS managed Interconnect and conventional partner Direct Connect have different activation/availability requirements; select the appropriate network foundation and ownership plan. Do not attach circuits to an unrelated DRG merely because an ID is populated.

`enable_ipsec_connectivity` remains independently optional and disabled by default. If both transport flags are set, `preferred_path` records Interconnect intent; it does not program BGP preference or automatic failover. Both flags remain false in existing defaults. See `interconnect.tfvars.example` for an overlay, not a complete deployable input file. No data channel, seeding, DNS switch or application recovery is added by this transport correction.
