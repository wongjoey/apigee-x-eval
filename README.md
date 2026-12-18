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
- `region` (Optional): The GCP region for Apigee and network resources (default: `us-central1`).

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

### Terraform resource already exists
If terraform returns that a resource already exists, you may need to import it into its state.
```bash
terraform import -var="project_id=REPLACE_WITH_YOUR_GCP_PROJECT" \
  google_apihub_api_hub_instance.apihub_instance \
  REPLACE_WITH_YOUR_GCP_PROJECT/us-central1/eval-api-hub
```
