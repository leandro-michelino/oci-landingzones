# Contributing

This project keeps Terraform, Ansible, and architecture documentation moving
together. A blueprint is considered ready only when its Terraform resources,
local runners, README, and Architecture describe the same deployable OCI
pattern.

## Workflow

1. Add or update Terraform and local Ansible runner files.
2. Create or update the relevant `architecture/README.md` with the intended
   control flow, trust boundary, traffic or signal path, and review assumptions.
3. Update the blueprint or module README.
4. Keep Terraform changes in the smallest useful scope.
5. Run local validation.

## Local Validation

For normal blueprint, architecture, module, or local runner edits, start with
the changed-scope validator:

```bash
./scripts/validate-changed.sh
```

It compares the branch and working tree to `origin/main`, runs the repository
contract guard, then validates only the touched Terraform roots and Ansible
playbooks. Use the full validator before broad refactors, release work, or
changes to shared validation behavior:

```bash
./scripts/validate-all.sh
```

The full validation helper runs Terraform formatting, discovers available
blueprint and module roots, initializes and validates them without a backend,
runs optional local scanners when installed, and checks Ansible playbook
syntax. It preserves existing deployment state, saved plans, and lock files.
Set `VALIDATION_CLEAN_TERRAFORM_WORKDIRS=1` to remove disposable `.terraform`
directories after validation.

For a documentation-only check, run `make links`. If a blueprint title or
catalog summary changes, run `make blueprints` to regenerate the index.

When Azure or AWS wrapper behavior changes, run the cloud simulation helper:

```bash
./scripts/simulate-cloud-deployments.sh
```

It syntax-checks cloud-specific plan/apply/destroy playbooks and runs each plan
wrapper in simulation mode. Simulation verifies the template and parameter file
wiring, then stops before calling `az` or `aws`.

For a focused local check from a single blueprint directory:

```bash
terraform init -backend=false
terraform validate
```

Keep generated Terraform folders, lock files, plans, state files, local tfvars,
and `.leo-local/` or `.claude/` workspace data out of commits. Keep any local
state and saved plans needed to operate the deployment.

## Architecture Gate

Do not add real OCI resources or apply Terraform for a blueprint until its local
architecture notes describe the intended design, scope, and review assumptions.
For extension blueprints, document both usage modes when they apply:
extension-only with existing customer OCIDs and base-plus-extension with outputs
from core, networking, ownership, or operations blueprints.

## Blueprint Boundary Gate

Before adding a new `blueprints/<family>/<deployment>/` folder, confirm that the
folder represents a customer outcome with its own lifecycle, owner, approval
path, state boundary, or architecture review. Do not split every topic or
subtopic into a full deployment. Supporting pieces such as one notification
topic, event rule, alarm set, NSG choice, private endpoint, API route group, or
optional IAM policy should stay inside the owning blueprint.

If the same Terraform behavior is needed by multiple blueprints, promote that
behavior into `modules/` and keep the blueprint as the thin deployable wrapper.
Curated full landing-zone bundles are appropriate only when they map to common
real customer journeys, such as industry, compliance, or workload platform
patterns.

## Pull Request Checklist

- The scope of the change and the checks run are recorded for reviewers.
- Architecture notes are updated when relevant.
- Naming follows `docs/NAMING-CONVENTIONS.md`.
- New variables are documented in `VARIABLES.md` or the blueprint README.
- Security-sensitive defaults are conservative.
- Azure/AWS wrapper changes pass `./scripts/simulate-cloud-deployments.sh`.
- No secrets, OCIDs from private tenancies, or local `terraform.tfvars` files are
  committed.
