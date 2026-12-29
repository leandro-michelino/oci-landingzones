#!/usr/bin/env bash
set -euo pipefail

: "${OKE_CLUSTER_ID:?Set OKE_CLUSTER_ID to the approved existing OKE cluster OCID}"
: "${OKE_REGION:?Set OKE_REGION to the OCI cluster region}"

command -v oci >/dev/null
command -v kubectl >/dev/null

app_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
work_dir="$(mktemp -d "${TMPDIR:-/tmp}/oke-hello.XXXXXXXX")"
run_id="$(printf '%s' "${work_dir##*.}" | tr '[:upper:]' '[:lower:]')"
namespace="hello-api-${run_id}"
export KUBECONFIG="$work_dir/kubeconfig"
attempted_namespace=false

cleanup() {
  local status=$?
  local owner remaining
  if [[ "$attempted_namespace" == true ]]; then
    if owner="$(kubectl get namespace "$namespace" --ignore-not-found --request-timeout=20s \
      -o 'jsonpath={.metadata.name}{" "}{.metadata.labels.landingzones\.dev/smoke-run}')"; then
      if [[ "$owner" == "$namespace $namespace" ]]; then
        if kubectl delete namespace "$namespace" --ignore-not-found --wait=true --timeout=120s &&
          remaining="$(kubectl get namespace "$namespace" --ignore-not-found --request-timeout=20s -o name)" &&
          [[ -z "$remaining" ]]; then
          printf 'Verified cleanup of namespace %s.\n' "$namespace"
        else
          printf 'Could not verify deletion of namespace %s.\n' "$namespace" >&2
          status=1
        fi
      elif [[ -n "$owner" ]]; then
        printf 'Could not verify ownership of namespace %s.\n' "$namespace" >&2
        status=1
      fi
    else
      printf 'Could not verify cleanup of namespace %s.\n' "$namespace" >&2
      status=1
    fi
  fi
  rm -f -- "$KUBECONFIG"
  rmdir -- "$work_dir"
  exit "$status"
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

oci ce cluster create-kubeconfig \
  --profile "${OCI_CLI_PROFILE:-DEFAULT}" \
  --cluster-id "$OKE_CLUSTER_ID" \
  --region "$OKE_REGION" \
  --file "$KUBECONFIG" \
  --token-version 2.0.0 \
  --kube-endpoint "${OKE_KUBE_ENDPOINT:-PRIVATE_ENDPOINT}" \
  --with-auth-context

# Verify the generated endpoint, certificate and credentials before any write.
kubectl --request-timeout=15s get --raw=/version >/dev/null

attempted_namespace=true
kubectl create --request-timeout=30s -f - <<EOF
apiVersion: v1
kind: Namespace
metadata:
  name: $namespace
  labels:
    landingzones.dev/smoke-run: $namespace
EOF

kubectl -n "$namespace" apply --request-timeout=30s -k "$app_dir"
kubectl -n "$namespace" rollout status deployment/hello-api --timeout=120s
kubectl -n "$namespace" exec -i deployment/hello-api -- python - <<'PY'
import json
from urllib.request import urlopen

for endpoint, expected in {
    "healthz": {"status": "ok"},
    "hello": {"message": "Hello, world!", "platform": "OKE"},
}.items():
    with urlopen(f"http://hello-api:8080/{endpoint}", timeout=10) as response:
        actual = json.load(response)
        if response.status != 200 or actual != expected:
            raise SystemExit(f"Unexpected response from /{endpoint}: {actual!r}")
        print(f"GET /{endpoint}: {json.dumps(actual)}")
PY
