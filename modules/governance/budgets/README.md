# Budget Ownership And Targets

Budget resources belong to the tenancy root (`tenancy_ocid`). Configure the
caller provider for the tenancy home region. Budget creation requires
tenancy-level authorization. Budgets and alerts provide spend tracking and
notifications. Spend enforcement requires separate controls.

- Set `enable_budgets=true` to enable budget resources. The default budget
  also needs `enable_default_budget=true` and `default_budget_amount`.
- The default budget uses `default_budget_target_ocids` when supplied, then
  `default_budget_target_ocid`, then the module's `compartment_ocid`.
  Additional `COMPARTMENT` budgets use explicit `targets`, a per-budget
  `compartment_ocid`, or the module's `compartment_ocid`, in that order.
- Supply `default_budget_alert_recipients` to create the default alert.
  Additional budgets define their own `alert_rules`. Recipients are forwarded
  to the Budget Alert Rule resource.
- Use the `budget_ids` and `budget_alert_rule_ids` outputs to identify the
  created budgets and alerts.

See [module inputs](variables.tf), [module outputs](outputs.tf),
[Oracle budget creation](https://docs.oracle.com/en-us/iaas/Content/Billing/Tasks/create-budget.htm),
and [Oracle home-region service guidance](https://www.ateam-oracle.com/oci-home-region-explained-its-role-in-identity-domains-and-service-access).
The October 14, 2026 review used mocked providers to check ownership and
spending targets. Live budget creation was outside that review's scope.
