# OCI Private DNS Module

Creates optional private views and zones, manages selected VCN resolver
settings, and optionally creates listening and forwarding endpoints. Networks,
subnets, IAM, remote DNS services, and cross-cloud transport are caller
prerequisites.

- Set `enable_private_dns=true` for the view and zones. Set
  `attach_private_view_to_vcn_resolvers=true` and supply `vcn_ids` to discover
  resolvers and attach the view.
- Set `enable_resolver_endpoints=true` and supply a resolver ID or a
  discovered `vcn_key` for each endpoint. A forwarding rule references the
  source endpoint by its string name. The resolver configuration depends on
  module-managed endpoints so Terraform creates them before configuring rules.
- Review state and resolver ownership before enabling the attachment.
  Terraform manages the resolver's `attached_views` and `rules` as configured
  here, which can replace settings managed elsewhere.

See [module inputs](variables.tf) and [outputs](outputs.tf). Check the caller's
pinned module revision and exposed inputs before adopting endpoint creation.
The [mocked plan cases](tests/forwarding-order.tftest.hcl) cover disabled DNS and
an endpoint and rule planned together. The [networking review](../../../docs/NETWORKING-REVIEW-20261103.md)
records the validation and its limits.
