# IncidentInsight Infrastructure

This repository contains the Terraform, Ansible and GitHub Actions configuration
for IncidentInsight. The application code is maintained in a separate repository
and linked through the `APP` Git submodule.

## Architecture

- The website runs on Azure App Service.
- The API runs on a Linux virtual machine in an Azure virtual network.
- The website reaches the API through the private network.
- Reports are stored in a private Azure Blob Storage container.
- A storage firewall permits report access from the API subnet.
- Terraform state is stored in a separate Azure Storage account.

## Prerequisites

Before running Terraform, you need:

- An Azure subscription and permission to create the required resources.
- Azure CLI, Terraform, Git and Ansible installed.
- An Azure Storage account and private blob container for Terraform state.
- Microsoft Entra ID access to the state container for the person or identity
  running Terraform. GitHub Actions also needs access to that container.
- An SSH public key for the API VM.
- The required Terraform variables and backend settings for your environment.

The state backend must be created before this Terraform configuration can use it.
Do not commit state files, backend configuration values, private keys or
environment-specific `.tfvars` files.

## Clone the application submodule

```bash
git submodule update --init --recursive
```

The `APP` submodule points to a specific application commit. Access to the
application repository is required when it is private.

## Configure Terraform

Sign in to Azure and select the intended subscription:

```bash
az login
az account set --subscription "YOUR_SUBSCRIPTION_ID"
```

Create a local backend configuration file **outside the repository**, for example
`~/IncidentInsight/backend.local.hcl`:

```hcl
resource_group_name  = "YOUR_STATE_RESOURCE_GROUP"
storage_account_name = "YOUR_STATE_STORAGE_ACCOUNT"
```

The container name and state key are defined in `terraform/backend.tf`.
Initialize Terraform using your local backend configuration:

```bash
terraform -chdir=terraform init \
  -backend-config="$HOME/IncidentInsight/backend.local.hcl"
```

Create an ignored `terraform/terraform.tfvars` file for your environment.
See `terraform/variables.tf` for the required variable names and types. These
include the resource group, report storage account, website name, API URL,
network configuration, resource names and administrative IP address.

The API URL and network values must match the intended deployment. The SSH
public key path must point to a key available on the machine running Terraform.

Review a plan before applying:

```bash
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform validate
terraform -chdir=terraform plan
```

Apply only after reviewing the proposed changes:

```bash
terraform -chdir=terraform apply
```

## Configure and deploy the API with Ansible

The Ansible playbooks prepare the Linux VM and deploy the API. Create a local
inventory containing the VM address, SSH user and private-key path. Keep that
inventory and the private key out of Git.

Set the report storage account name in your local shell before running the
deployment playbook:

```bash
export AZURE_STORAGE_ACCOUNT="YOUR_REPORT_STORAGE_ACCOUNT"
```

For the current local layout, the deployment playbook expects the application
repository to be a sibling of the infrastructure repository. Run:

```bash
ansible-playbook -i ansible/inventory.local.ini ansible/setup-api.yml
ansible-playbook -i ansible/inventory.local.ini ansible/deploy-api.yml
```

The VM uses its managed identity to access the reports container. The API
deployment through Ansible is currently a manual step.

## GitHub Actions

### Infrastructure pipeline

A push to `main` validates Terraform. In the configured personal repository,
the pipeline then creates and applies a plan after validation succeeds. It
stops if the plan contains resource deletion or replacement.

The classroom copy validates the configuration; its deployment job is
restricted to the personal infrastructure repository.

### Drift and security checks

The monitoring workflow can run on a schedule or be started manually. It:

- Uses a Terraform refresh-only plan to detect state drift.
- Uses Trivy to scan the Terraform configuration.
- Creates or updates a GitHub issue and sends an email when a check fails.

A failed check can mean a finding or an execution error; inspect the run logs.
The report-storage trusted-service bypass finding has a documented exception:
the bypass is intentionally disabled and the API uses the allowed subnet.

The monitoring jobs are restricted to the configured personal repository.
GitHub Actions secrets and variables must be configured there.

### Application pipeline

The separate application repository contains its own workflow. It runs tests
before deploying the website to Azure App Service. API deployment is currently
performed separately with Ansible.

## Security notes

- The API VM uses a managed identity for report-container access.
- The report storage account has a deny-by-default network rule with access
  permitted from the API subnet.
- The Terraform state account is separate from report storage. Its network
  access must still permit the configured GitHub Actions runner.
- GitHub Actions uses Azure OIDC and repository secrets/variables. Configure
  them for your own environment; do not commit their values.
- Terraform state and workflow logs can contain infrastructure details.
  Protect them and review logs before sharing the repository publicly.