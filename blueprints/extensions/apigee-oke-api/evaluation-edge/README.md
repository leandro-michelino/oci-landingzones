# Disposable Apigee Evaluation edge

This Terraform root exposes a dedicated Apigee X Evaluation instance through a
global external Application Load Balancer. A regional Private Service Connect
(PSC) network endpoint group (NEG) connects the backend to the Evaluation
instance's service attachment. The root creates a dedicated VPC and subnet, the
NEG, a global IPv4 address, an HTTPS backend service, a URL map, a target HTTPS
proxy and its TCP/443 forwarding rule. The PSC backend uses no health check. The
design uses neither VMs nor managed instance groups.

The [Apigee proxy root](../README.md) covers deployment of the OKE API proxy.
This edge root has separate state from the proxy and consumes an independently
provisioned Evaluation organization and a global Compute Engine SSL certificate.
The load balancer, IP address, PSC and data processing can incur Google Cloud
charges. Confirm billing and approval of those network charges before applying.
See [Evaluation provisioning without VPC peering](https://docs.cloud.google.com/apigee/docs/api-platform/get-started/install-cli-non-peered-eval#external-routing-private-service-connect)
and [load balancing pricing](https://cloud.google.com/load-balancing/pricing).

## Prepare the inputs

1. Provision the disposable Evaluation organization without VPC peering using
   the Google Cloud procedure above. Read the `location` and `serviceAttachment`
   fields from the intended `ACTIVE` instance using
   [`organizations.instances.list`](https://docs.cloud.google.com/apigee/docs/reference/apis/apigee/rest/v1/organizations.instances/list).
   Use the Evaluation project as the consumer project and the instance location
   as `runtime_region`.
2. Choose a test hostname and configure it in the Evaluation environment group.
   Ensure that the Evaluation environment is attached to the group. The same
   hostname must appear in the edge certificate's subject alternative names.
3. Use an approved global Compute Engine SSL certificate in the lab project. For
   a disposable self-managed certificate, keep the PEM files in a private working
   directory. Pass only the certificate resource self-link to Terraform so its
   state never contains the private key. With `LAB_PROJECT`, `LAB_CERT_NAME`,
   `LAB_CERT` and `LAB_KEY` set to the reviewed project, resource name and paths:

   ```bash
   gcloud compute ssl-certificates create "$LAB_CERT_NAME" \
     --global --project="$LAB_PROJECT" \
     --certificate="$LAB_CERT" --private-key="$LAB_KEY"
   gcloud compute ssl-certificates describe "$LAB_CERT_NAME" \
     --global --project="$LAB_PROJECT" --format='value(selfLink)'
   ```

   A separate [Google-managed certificate](https://docs.cloud.google.com/load-balancing/docs/ssl-certificates/google-managed-certs)
   is also supported. Follow its DNS and certificate activation requirements.
4. Configure [Application Default Credentials](https://docs.cloud.google.com/docs/authentication/provide-credentials-adc)
   for the approved project. Use the project-scoped roles required to manage the
   dedicated VPC and subnet and the load balancer resources. See
   [Compute Engine roles](https://docs.cloud.google.com/compute/docs/access/iam).

## Apply and test

From this directory, initialize Terraform and validate the configuration:

```bash
terraform init
terraform validate
```

Copy [terraform.tfvars.example](terraform.tfvars.example) to `terraform.tfvars`,
replace the example values, and keep the working inputs, plan and state out of
Git. Choose a `name_prefix` unique to this test following the repository's
[GCP naming conventions](../../../../docs/NAMING-CONVENTIONS.md#gcp-naming-baseline).
Review the plan for eight new resources in the lab project before applying:

```bash
terraform plan -out=edge.tfplan
terraform apply edge.tfplan
```

The blueprint's [Ansible plan](../ansible/plan.yml) also works with this root.
Run it from the repository root after preparing the input file:

```bash
ansible-playbook blueprints/extensions/apigee-oke-api/ansible/plan.yml \
  -e "terraform_working_dir=$PWD/blueprints/extensions/apigee-oke-api/evaluation-edge"
```

Use the same working-directory argument with the blueprint's
[apply](../ansible/apply.yml) and [destroy](../ansible/destroy.yml) playbooks.

Confirm that the PSC connection status is `ACCEPTED`. Set `RUNTIME_REGION` to
the same input used in the plan:

```bash
gcloud compute network-endpoint-groups describe "$(terraform output -raw psc_neg_name)" \
  --region="$RUNTIME_REGION" --project="$LAB_PROJECT" \
  --format='value(pscData.pscConnectionStatus)'
```

For an isolated check without DNS changes, set `LAB_DOMAIN` to the lab hostname
and `LAB_CA_CERT` to the public CA certificate for the self-managed edge
certificate. `curl --resolve` preserves the hostname for routing and TLS
verification. Allow the forwarding rule and certificate to propagate before the
test:

```bash
edge_ipv4=$(terraform output -raw edge_ipv4_address)
curl --fail --silent --show-error --cacert "$LAB_CA_CERT" \
  --resolve "$LAB_DOMAIN:443:$edge_ipv4" "https://$LAB_DOMAIN/hello-world"
```

Use the client trust store for a publicly trusted certificate. This smoke test
calls the sample proxy that Google provisions with Evaluation. Test the
[OKE-backed proxy](../README.md#plan-and-deploy) separately once its ingress and
origin mTLS are ready.

## Destroy and verify

Retain the same input file and state snapshot through cleanup, including after
a partial apply. Review the destroy plan and confirm that only this edge's
resources are listed. Run:

```bash
terraform plan -destroy -out=edge-destroy.tfplan
terraform apply edge-destroy.tfplan
terraform state list
```

Use the Google Cloud inventory to confirm removal of the dedicated forwarding
rule, target proxy, URL map, backend, NEG, IPv4 address, subnet and VPC. Verify
the former addresses and routes are absent before finishing. If the certificate
was created only for this run, remove it after the target proxy is gone:

```bash
gcloud compute ssl-certificates delete "$LAB_CERT_NAME" --global --project="$LAB_PROJECT"
```

Clean up the proxy and any API product or credentials from the test, then remove
the Evaluation organization only if it was created for this run. Verify the
Apigee deletion operation completed independently. See
[Apigee organization deletion](https://docs.cloud.google.com/apigee/docs/api-platform/system-administration/delete-organization).
