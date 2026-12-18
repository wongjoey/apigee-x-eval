# Apigee X Eval - Quick Provisioning via Terraform

## Getting Started

The easiest way to run this provisioning is by using Google Cloud Shell, which comes with Terraform and the `gcloud` CLI pre-installed.

1. Open the [Google Cloud Console](https://console.cloud.google.com/).
2. Activate Cloud Shell by clicking the `>_` (Activate Cloud Shell) icon in the top right corner.
3. Clone this repository and navigate into the directory:

```bash
git clone https://github.com/wongjoey/apigee-x-eval.git
cd apigee-x-eval
```

### Running Locally (Outside Cloud Shell)

If you prefer to run Terraform from your local workstation instead of Cloud Shell:

1. **Prerequisites:** Install the [Terraform CLI](https://developer.hashicorp.com/terraform/install) and the [Google Cloud CLI (`gcloud`)](https://cloud.google.com/sdk/docs/install).
2. **Clone and authenticate:**
```bash
git clone https://github.com/wongjoey/apigee-x-eval.git
cd apigee-x-eval

gcloud auth login
gcloud auth application-default login
```
3. **Scope the ADC quota project (if targeting a different project):** If your local Application Default Credentials (`~/.config/gcloud/application_default_credentials.json`) already have `quota_project_id` set to a different GCP project, Terraform API calls can hit unexpected API enablement or quota errors against that other project. Export `GOOGLE_CLOUD_QUOTA_PROJECT` to scope quota billing to your target project for the current shell session without modifying your global ADC file:
```bash
export GOOGLE_CLOUD_QUOTA_PROJECT="REPLACE_WITH_YOUR_GCP_PROJECT"
```

## Enable Google APIs
```bash
gcloud services enable \
  --project="REPLACE_WITH_YOUR_GCP_PROJECT" \
  compute.googleapis.com \
  apigee.googleapis.com \
  apihub.googleapis.com \
  cloudkms.googleapis.com \
  servicenetworking.googleapis.com \
  certificatemanager.googleapis.com \
  cloudresourcemanager.googleapis.com
```

## Configuration

Variables are defined in `variables.tf`. 

- `project_id` (Required): Your GCP Project ID.
- `region` (Optional): The GCP region for Apigee, Subnets, and API Hub (default: `us-central1`).
- `api_hub_instance_id` (Optional): The identifier for the API Hub instance (default: `eval-api-hub`).

You can override the defaults using a `terraform.tfvars` file or inline `-var` flags.

## Terraform Init
```bash
terraform init
```

## Terraform Plan
```bash
terraform plan -var="project_id=REPLACE_WITH_YOUR_GCP_PROJECT"
```
*(Optional: add `-var="region=YOUR_REGION"` to override the default).*

## Terraform Apply
```bash
terraform apply -var="project_id=REPLACE_WITH_YOUR_GCP_PROJECT"
```

This will take approx 45 minutes to complete.

## Troubleshooting

### Checking API Hub provisioning operations (LROs)
If Terraform times out while creating the API Hub instance, the Google Cloud Long Running Operation (LRO) under `/locations/<REGION>/operations` may still be running or may have finished in the background. Check its status with:
```bash
gcloud apihub operations list \
  --project="REPLACE_WITH_YOUR_GCP_PROJECT" \
  --location="YOUR_REGION"
```

### Terraform resource already exists
If Terraform reports that the API Hub instance already exists (for example, after an LRO finished following a timeout, or if API Hub was previously provisioned via the Cloud Console), look up the active instance and import it into Terraform state.

1. Look up the existing API Hub instance to verify its `ACTIVE` state and retrieve its full resource name and instance ID (or auto-generated UUID):
```bash
# View full instance details (state, name, config)
gcloud apihub api-hub-instances lookup \
  --project="REPLACE_WITH_YOUR_GCP_PROJECT" \
  --location="YOUR_REGION"

# Print only the full resource name (for terraform import)
gcloud apihub api-hub-instances lookup \
  --project="REPLACE_WITH_YOUR_GCP_PROJECT" \
  --location="YOUR_REGION" \
  --format="value(apiHubInstance.name)"

# Print only the trailing instance ID / UUID (for -var="api_hub_instance_id=...")
gcloud apihub api-hub-instances lookup \
  --project="REPLACE_WITH_YOUR_GCP_PROJECT" \
  --location="YOUR_REGION" \
  --format="value(apiHubInstance.name.basename())"
```

2. Import the instance into Terraform state (make sure to pass `-var="region=YOUR_REGION"` if using a non-default region):
```bash
terraform import \
  -var="project_id=REPLACE_WITH_YOUR_GCP_PROJECT" \
  -var="region=YOUR_REGION" \
  google_apihub_api_hub_instance.apihub_instance \
  projects/REPLACE_WITH_YOUR_GCP_PROJECT/locations/YOUR_REGION/apiHubInstances/eval-api-hub
```

> **Note:** If `gcloud apihub api-hub-instances lookup` returned an instance ID other than `eval-api-hub` (such as a GCP auto-generated UUID), replace `eval-api-hub` in the import command above with that UUID and pass `-var="api_hub_instance_id=<EXISTING_UUID>"` on `import`, `plan`, and `apply` (or set `api_hub_instance_id` in `terraform.tfvars`) so Terraform does not attempt to replace the instance.
