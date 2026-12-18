# IncidentInsight

IncidentInsight is my Cloud for SSS project. It lets users upload incident reports, view them, and download them again.

The website runs on Azure App Service. Two API virtual machines sit behind an internal load balancer, and reports are saved in Azure Blob Storage.

![IncidentInsight website](images/website.png)


![IncidentInsight infrastructure diagram](images/architecture.png)

## HOW TO:

You need an Azure subscription, Azure CLI, Terraform, Git, Ansible, and an SSH public key. You also need an Azure Storage account and container for Terraform state, plus permission to create resources and assign roles.

Clone the project with its application code:

```
git clone --recurse-submodules https://github.com/snowfig/incidentinsight-infrastructure.git
cd incidentinsight-infrastructure
```

Sign in with `az login` and select your subscription. Create a local backend configuration file and an ignored `terraform/terraform.tfvars` file for your environment. See `terraform/backend.tf` and `terraform/variables.tf` for the required settings. Keep your values, state files, keys, and secrets out of Git.

Initialize Terraform and review the plan:

```
terraform -chdir=terraform init -backend-config="/path/to/backend.local.hcl"
terraform -chdir=terraform validate
terraform -chdir=terraform plan
```

Run `terraform -chdir=terraform apply` after reviewing the plan.

## Automation

GitHub Actions validates and deploys infrastructure, tests and deploys the application, and checks for drift and security issues. The workflows need Azure identities, permissions, repository variables, and secrets configured before they can deploy.

## Availability and limitations

Both API VMs use the same report storage. I tested failover by stopping the first API service; the website continued to work.

Some Azure identities and permissions were configured manually. A complete deployment to a fresh Azure account has not yet been tested. Azure resources can incur charges.