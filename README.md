# IncidentInsight 🌸

Hi! Welcome to my Cloud for SSS project.

IncidentInsight is a place to upload and manage incident reports. You can
add a file and a description, see the reports that have been uploaded, and
download them again when you need them.

This repository contains the Azure infrastructure that keeps the project
running. The application code is linked in the `APP` folder.

## What happens to a report? 
Imagine you are handing a report to a small team:

- 🖥️ **The website** is the front desk where you upload your report.
- 🚦 **The load balancer** directs the request to an available API server.
- 🤖 **The API servers** handle the request.
- 📦 **Azure Blob Storage** is the shared filing cabinet for the reports.

```mermaid
flowchart TD
    Visitor["🌸 You"] --> Website["🖥️ Website<br/>Azure App Service"]
    Website --> Traffic["🚦 Traffic helper<br/>Load balancer"]
    Traffic --> API1["🤖 API server 1"]
    Traffic --> API2["🤖 API server 2"]
    API1 --> Storage["📦 Shared report storage"]
    API2 --> Storage
```

The website talks to the API servers through a private Azure network. Both
servers use the same storage, so they can work with the same reports.

The API subnet also uses a NAT Gateway to reach the internet when needed, for
example to install packages.

### What if an API server stops? 
I tested this by stopping the API service on the first server. The website
continued working through the second server, and I started the first service
again afterwards.

This test shows that the application can continue if one API service stops.
Other parts, such as the website, shared storage, network, or Azure region,
can still affect availability.

### My cloud tools
**Azure** - Hosts the website, servers, network, and storage 
**Terraform** - Creates and manages the Azure infrastructure 
**Ansible** - Prepares the API servers and sets up the service 
**GitHub Actions** - Runs checks and helps deploy changes 
**Trivy** - Checks the Terraform configuration for security findings 
**Git submodule** - Links this repository to a specific application version 

## What happens when I make a change?
**Infrastructure:** GitHub Actions checks the Terraform files. In my personal
infrastructure repository, it also creates and applies a plan after validation.
The workflow stops if the plan includes deleting or replacing a resource.
It checks the API VMs and runs setup when needed.

*Application:* The application pipeline runs tests, deploys the website,
and updates the API on both VMs one at a time.

*Classroom repository:* The infrastructure workflow runs validation there.
Deployment is restricted to my personal repository.

*Monitoring:* A scheduled or manually started workflow checks for
infrastructure drift and security findings. Drift means Azure has changed
compared with what Terraform expects. If a check fails, I review the workflow
logs to see what happened.

### A little about security 
- The API VMs use Azure managed identities to access report storage.
- The storage firewall limits network access to the configured API subnet.
- Terraform state is kept in a separate storage account.
- GitHub Actions uses Azure identities, repository variables, and secrets.

Terraform state and workflow logs can contain infrastructure details, so I
keep them protected and check them before sharing.


[Want to set up the project? Open this section]

### What you need
- An Azure subscription and permission to create the required resources and
  role assignments
- Azure CLI, Terraform, Ansible, and Git
- An SSH public key
- Access to the application repository
- An existing Azure Storage account and container for Terraform state
- Azure identities, permissions, variables, and secrets for GitHub Actions

Some identities and permissions were configured manually in my environment.
A complete fresh deployment in another Azure account has **not yet been
tested**.

### 1. Get the project

Clone the infrastructure repository and its linked application:

```
git clone --recurse-submodules https://github.com/snowfig/incidentinsight-infrastructure.git
cd incidentinsight-infrastructure
```

If you already cloned the repository without the application, run:

```
git submodule update --init --recursive
```

### 2. Sign in to Azure

```
az login
az account set --subscription "YOUR_SUBSCRIPTION_ID"
```

Replace `YOUR_SUBSCRIPTION_ID` with your own subscription ID.

### 3. Configure the Terraform state

Create a local file outside the repository, for example:

```text
~/IncidentInsight/backend.local.hcl
```

Add your state resource group and storage account names:

```hcl
resource_group_name  = "YOUR_STATE_RESOURCE_GROUP"
storage_account_name = "YOUR_STATE_STORAGE_ACCOUNT"
```

Check `terraform/backend.tf` for the other backend settings. The storage
account and container must already exist, and your Azure identity must have
access to them.

### 4. Set your project values
Use an ignored `terraform/terraform.tfvars` file for your environment values.
See `terraform/variables.tf` for the required names and types.

Use names and network addresses that fit your own environment. When both API
VMs are in use, the API URL should point to the internal load balancer.

Keep state files, credentials, private keys, backend settings, and real
environment values out of the repository.

### 5. Initialize and check Terraform
```
terraform -chdir=terraform init 
  -backend-config="$HOME/IncidentInsight/backend.local.hcl"
```

```
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform validate
terraform -chdir=terraform plan
```

Read the plan before applying it:
```
terraform -chdir=terraform apply
```

### GitHub Actions settings
The infrastructure workflows need repository variables and secrets for the
Azure identity, backend, and Terraform inputs. Check
`.github/workflows/infrastructure.yml` and `drift-security.yml` for their
exact names.

The application workflow needs its own Azure identity and VM settings. The
infrastructure setup step uses the application version pinned by `APP`, so
update the submodule reference when you want it to use a newer version.

</details>

<details>
<summary><strong>🔧 Something not working? Open troubleshooting</strong></summary>

- *A command is missing:* Check whether the tool is installed and available
  in your terminal.
- *Terraform cannot access its state:* Check the backend settings, Azure
  login, network access, and permissions.
- *The website cannot show reports:* Check the API URL, load balancer, API
  services, and storage permissions.
- *A pipeline fails:* Open the GitHub Actions run and check the failing
  step, repository settings, and Azure permissions.

</details>

### Project status 

The existing VMs, pipeline deployment, and an Ansible setup rerun have been
tested. Creating the whole project from scratch in a different Azure account
has not yet been tested.

Azure resources, including the VMs and NAT Gateway, can incur charges while
they exist. I will close the resources after I submit the assignment ehehhe.