# AWS Session Guide - OCI + AWS MySQL HeatWave DR

This folder contains AWS CloudFormation artifacts used by the
`blueprints/data-platform/oci-aws-mysql-heatwave-dr` deployment for standby-side
networking and database endpoint provisioning.

## What This AWS Session Deploys

| Resource Group | Purpose |
| --- | --- |
| VPC + subnets + route table | Private AWS standby network footprint with encrypted VPC Flow Logs. |
| Security group | Restricts MySQL ingress and egress to approved OCI replication CIDR. |
| DB subnet group | Places standby database in dedicated private subnets. |
| Optional MySQL-compatible RDS instance | Provides deployable standby endpoint with storage encryption, IAM database authentication, Performance Insights, and deletion protection. |

This template does not create an AWS VPN gateway, customer gateway, VPN
connection, or routes to OCI. It also does not seed the RDS database, configure
replication, or update application DNS. The VPC and private RDS endpoint alone
do not provide a functional disaster recovery path.

## CloudFormation Files

| File | Purpose |
| --- | --- |
| `main.yaml` | AWS standby stack template. |
| `parameters.example.json` | Example parameters for test and nonproduction sessions. |

## MySQL Version Selection

Use `DbEngineVersion=8.4` for a new standby after checking regional availability
and the selected DB instance class. The example uses MySQL 8.4 with
`db.t4g.micro` and leaves Performance Insights disabled because that class
does not support Database Insights for MySQL. The template keeps `8.0` as the
default for existing callers. RDS standard support for MySQL 8.0 ended on
July 31, 2026. Check the selected version and Extended Support pricing before
reusing an 8.0 deployment file.
[RDS MySQL support](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/MySQL.Concepts.VersionMgmt.html)
· [Database Insights support](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_DatabaseInsights.Engines.html)

For an in-place 8.0 to 8.4 upgrade, review a CloudFormation change set using the
existing stack's parameter file. Allow the major version change only for the
approved upgrade using `DbAllowMajorVersionUpgrade=true`. Rehearse restore and
test client authentication, TLS and the replication procedures before applying.
For MySQL 8.4, external replication uses `mysql.rds_set_external_source`.
[AWS major-upgrade guide](https://aws.amazon.com/blogs/database/upgrade-strategies-for-amazon-rds-for-mysql-8-0-to-8-4/)
· [AWS external replication](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/MySQL.Procedural.Importing.External.Repl.html)

## Run AWS Sessions

Plan:

```bash
ansible-playbook -i localhost, ../ansible/aws-plan.yml
```

Apply:

```bash
CONFIRM_AWS_APPLY=true ansible-playbook -i localhost, ../ansible/aws-apply.yml
```

Destroy:

```bash
CONFIRM_AWS_DESTROY=true ansible-playbook -i localhost, ../ansible/aws-destroy.yml
```

## Notes

- Use secure secret injection for `DbMasterUserPassword` in real environments.
- Deletion protection is enabled on the RDS standby; run a controlled stack
  update to disable it before destructive teardown of real test databases.
- For plan-only tests, the shared AWS runner automatically removes temporary
  review stacks created by no-execute changesets.
- Destroy sessions should always be executed after ephemeral tests.
- AWS network, RDS, KMS, Flow Logs, and VPN options can incur charges. Obtain
  cost approval and verify complete cleanup before any live cross-cloud test.
