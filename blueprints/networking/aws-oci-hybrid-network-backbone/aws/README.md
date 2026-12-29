# AWS Session - Hybrid Network Backbone

This folder contains the AWS backbone deployment artifacts for the
`aws-oci-hybrid-network-backbone` blueprint.

## What It Deploys

- AWS VPC with flow logs and a backbone subnet with automatic public IP
  assignment disabled
- Route table with an IPv4 default route to the VPC internet gateway
- Security group for approved backbone traffic control
- AWS Transit Gateway and VPC attachment
- Customer-managed KMS key for encrypted VPC Flow Log delivery
- Stack outputs used by OCI DRG connectivity contracts and runbooks

## Prerequisites

- AWS CLI logged in (`aws sts get-caller-identity`)
- Correct account and region selected
- Environment variables exported for the Ansible wrappers

## Parameters

Copy `parameters.example.json` to a file outside the repository, such as
`$HOME/.config/oci-landingzones/aws-backbone-parameters.json`, and set your
approved CIDRs and ingress policy. Keep `AllowedIngressCidr` scoped to known
operations, VPN, or interconnect ranges.

## Outputs And Hand-Off

- Record `AwsTransitGatewayId` and `AwsTransitGatewayAttachmentId` for AWS
  routing, circuit attachment review, and operations runbooks.
- Record `AwsBackboneVpcId`, `AwsBackboneSubnetId`, `AwsBackboneRouteTableId`,
  and `AwsBackboneSecurityGroupId` for AWS network operations.
- When the VPN is enabled, use `AwsVpnConnectionId` to look up the AWS tunnel
  endpoint and verify tunnel state. Supply the selected AWS endpoint as
  `aws_cpe_public_ip` in the [OCI Terraform root](../README.md).
- For a dedicated circuit, use the approved circuit identifiers described in
  the [OCI deployment guide](../README.md#deployment-specific-decisions).

## Session Commands

```bash
cd blueprints/networking/aws-oci-hybrid-network-backbone

export AWS_BACKBONE_STACK_NAME=oci-aws-hybrid-backbone-dev
export AWS_BACKBONE_REGION=eu-west-1
export AWS_BACKBONE_PARAMETERS_FILE="$HOME/.config/oci-landingzones/aws-backbone-parameters.json"

ansible-playbook -i localhost, ansible/aws-plan.yml
CONFIRM_AWS_APPLY=true ansible-playbook -i localhost, ansible/aws-apply.yml
CONFIRM_AWS_DESTROY=true ansible-playbook -i localhost, ansible/aws-destroy.yml
```
