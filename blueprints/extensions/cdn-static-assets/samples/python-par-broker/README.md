# Python PAR Broker Sample

This sample shows the backend logic for creating a short-lived ObjectRead PAR at
request time. Use it from an app server, OCI Function, or API route that already
authenticated and authorized the end user.

## Environment

| Variable | Meaning |
| --- | --- |
| `OCI_ASSET_BUCKET` | Object Storage bucket that contains the requested object. |
| `OCI_OBJECT_STORAGE_NAMESPACE` | Object Storage namespace from the Terraform output. |
| `OCI_CONFIG_PROFILE` | Optional OCI CLI profile for local tests. |
| `PAR_TTL_MINUTES` | PAR TTL. Defaults to 15 minutes. |
| `PAR_NAME_PREFIX` | Optional PAR display-name prefix. |

## Local Test

From the repository root, enter the sample directory. The commands read the
bucket and namespace from the deployed parent Terraform configuration.

```bash
cd blueprints/extensions/cdn-static-assets/samples/python-par-broker
python3 -m venv .venv
. .venv/bin/activate
pip install -r requirements.txt

export OCI_CONFIG_PROFILE=DEFAULT
export OCI_ASSET_BUCKET="$(terraform -chdir=../.. output -raw asset_bucket_name)"
export OCI_OBJECT_STORAGE_NAMESPACE="$(terraform -chdir=../.. output -raw namespace)"
export PAR_TTL_MINUTES=15

python app.py private/demo-statement.txt
```

The command prints a JSON object with the URL and expiration timestamp. Treat
the URL as a bearer credential.
