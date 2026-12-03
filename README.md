# 🚀 Microsoft Azure AZ-104 Hands-On Project | Terraform | Infrastructure as Code

<p align="center">
  <img src="https://img.shields.io/badge/Microsoft%20Azure-0078D4?logo=microsoftazure&logoColor=white" />
  <img src="https://img.shields.io/badge/Terraform-7B42BC?logo=terraform&logoColor=white" />
  <img src="https://img.shields.io/badge/AZ--104-Azure%20Administrator-blue" />
  <img src="https://img.shields.io/badge/Infrastructure-as%20Code-success" />
  <img src="https://img.shields.io/badge/Provider-AzureRM%205.9.0-0078D4" />
</p>

<p align="center">
  <b>Learn Microsoft Azure Administration through practical Infrastructure as Code implementations.</b>
</p>

---

## 📌 About This Project

Welcome to the **Azure AZ-104 Terraform Hands-On Project**!

This repository demonstrates practical Microsoft Azure infrastructure deployment and administration using **Terraform (Infrastructure as Code)**.

The project is designed for:

- Students preparing for the Microsoft AZ-104 certification.
- Beginners learning Azure and Terraform.
- Azure Administrators looking to improve their automation skills.
- Cloud Engineers building practical Infrastructure as Code experience.
- Technical professionals looking for hands-on Azure portfolio projects.

Instead of manually provisioning every resource through the Azure Portal, this project uses Terraform to automate Azure infrastructure deployment and management.

The project covers Azure networking, compute, storage, identity, governance, monitoring, backup, disaster recovery, containers, application hosting, and cost management.

## 🎯 Project Objectives

The main objectives are:

- Understand Infrastructure as Code (IaC).
- Automate Azure resource provisioning using Terraform.
- Develop practical Azure administration skills.
- Understand Azure networking and infrastructure architecture.
- Implement Azure identity and access management.
- Configure monitoring, backup, and disaster recovery.
- Apply Azure governance and security best practices.
- Manage cloud infrastructure using Git and GitHub.
- Gain practical experience relevant to the AZ-104 certification.

## 🏗️ Azure Services Implemented

### 1. Networking

- Azure Virtual Network (VNet)
- Multiple Subnets
- Network Security Groups (NSGs)
- NSG Security Rules
- Virtual Network Peering
- Private Endpoints
- Private DNS Zones
- Route Tables and User Defined Routes
- Public IP Addresses
- Azure Load Balancer
- Azure Application Gateway

### 2. Compute

- Azure Linux Virtual Machines
- Linux Virtual Machine Scale Sets
- VMSS Autoscaling
- Azure Container Instances (ACI)
- Azure App Service Plan
- Azure Linux Web App
- Web App Deployment Slots

### 3. Storage

- Azure Storage Account
- Azure Blob Containers
- Azure File Share
- Blob Versioning
- Blob Soft Delete
- Storage Lifecycle Management
- Storage Account Network Rules
- Private Blob Storage Access

### 4. Identity and Access Management

- System Assigned Managed Identity
- User Assigned Managed Identity
- Azure RBAC Role Assignments
- Custom RBAC Roles
- Storage Blob Data Reader
- Custom Blob Reader Role

### 5. Governance

- Azure Policy
- Allowed Locations Policy
- Azure Resource Locks
- Resource Management

### 6. Monitoring

- Azure Log Analytics Workspace
- Azure Monitor Agent
- Data Collection Rules (DCR)
- Diagnostic Settings
- Azure Monitor Metric Alerts
- Virtual Machine CPU Monitoring
- VMSS Autoscaling

### 7. Backup and Disaster Recovery

- Recovery Services Vault
- Azure VM Backup Policy
- VM Backup Protection
- Disaster Recovery Resource Group
- Disaster Recovery Recovery Services Vault

### 8. Containers

- Azure Container Registry (ACR)
- Private Container Registry Images
- Azure Container Instances
- Private ACR Image Deployment

### 9. Cost Management

- Azure Resource Group Budget
- Monthly Budget Configuration
- Budget Notifications at 50%, 80%, and 100%

---

## 🗺️ Azure Infrastructure Architecture

The following diagram represents the major Azure infrastructure areas covered in this project.

```mermaid
flowchart TD
    A["Terraform Configuration"] --> B["AzureRM Provider"]
    B --> C["Azure Resource Group"]

    C --> D["Networking"]
    C --> E["Compute"]
    C --> F["Storage"]
    C --> G["Identity & Governance"]
    C --> H["Monitoring"]
    C --> I["Backup & DR"]
    C --> J["Containers"]
    C --> K["Cost Management"]

    D --> D1["VNet & Subnets"]
    D --> D2["NSGs & Peering"]
    D --> D3["Private Endpoints & DNS"]
    D --> D4["Load Balancer & App Gateway"]

    E --> E1["Linux VM"]
    E --> E2["VM Scale Sets"]
    E --> E3["Azure App Service"]

    F --> F1["Blob Storage"]
    F --> F2["Azure Files"]
    F --> F3["Lifecycle Management"]

    G --> G1["Managed Identities"]
    G --> G2["Azure RBAC"]
    G --> G3["Azure Policy & Locks"]

    H --> H1["Log Analytics"]
    H --> H2["Azure Monitor"]
    H --> H3["Alerts & DCR"]

    I --> I1["Recovery Services Vault"]
    I --> I2["VM Backup"]

    J --> J1["Azure Container Registry"]
    J --> J2["Azure Container Instances"]
```

*Conceptual overview of the infrastructure services implemented in this repository.*

---

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Microsoft Azure | Cloud infrastructure |
| Terraform | Infrastructure as Code |
| AzureRM Provider | Azure resource provisioning |
| Azure CLI | Azure authentication and management |
| HCL | Terraform configuration language |
| Git | Version control |
| GitHub | Source code management |

## 📂 Repository Structure

The current repository contains the following Terraform configuration files:

```text
azure-az104-terraform-lab/
│
├── .gitignore
├── .terraform.lock.hcl
├── README.md
├── blob-storage-demo.txt
│
├── main.tf
├── providers.tf
├── variables.tf
├── outputs.tf
│
└── container-app/
    ├── Dockerfile
    └── index.html
```

### Terraform Configuration Files

| File | Description |
|---|---|
| `main.tf` | Defines Azure infrastructure resources |
| `providers.tf` | Configures Terraform and AzureRM provider |
| `variables.tf` | Defines reusable Terraform variables |
| `outputs.tf` | Displays deployment information |
| `.terraform.lock.hcl` | Locks provider dependency versions |
| `.gitignore` | Excludes unnecessary and sensitive files |
| `README.md` | Project documentation |

## 📋 Prerequisites

Before starting this project, you should have:

1. An active Microsoft Azure subscription.
2. An Azure account with the required resource permissions.
3. Terraform installed.
4. Azure CLI installed.
5. Git installed.
6. A GitHub account.
7. SSH key pair for Linux VM authentication.
8. Appropriate Azure permissions for the resources being deployed.

### Verify Installed Tools

```bash
terraform version
az version
git --version
```

---

## 🚀 Getting Started

Follow these steps to clone the project and deploy the infrastructure.

### Step 1: Clone the Repository

```bash
git clone <YOUR-GITHUB-REPOSITORY-URL>
```

Navigate to the project directory:

```bash
cd azure-az104-terraform-lab
```

### Step 2: Authenticate with Azure

```bash
az login
```

Check your active subscription:

```bash
az account show
```

Select the required subscription:

```bash
az account set --subscription "<YOUR-SUBSCRIPTION-ID>"
```

### Step 3: Configure Terraform Variables

Create a `terraform.tfvars` file using your own Azure environment values.

Configure the required variables, including:

- Azure region
- Resource Group name
- Storage Account name
- VM administrator username
- SSH public key
- Administrator public IP
- Budget notification email
- VMSS subnet ID
- Web App name
- Container Registry name
- Container DNS label
- Required container registry authentication variables

**Important:** Resource names such as Storage Accounts, Web Apps, ACRs, and container DNS labels must satisfy Azure naming requirements and uniqueness constraints.

Never upload actual secrets or private configuration files to GitHub.

### Step 4: Initialize Terraform

```bash
terraform init
```

This initializes the working directory and downloads the required providers.

### Step 5: Format Terraform Files

```bash
terraform fmt
```

### Step 6: Validate Terraform Configuration

```bash
terraform validate
```

### Step 7: Review the Deployment Plan

```bash
terraform plan
```

Review the proposed infrastructure changes before deploying.

### Step 8: Deploy Azure Infrastructure

```bash
terraform apply
```

Review the proposed changes and confirm when prompted.

### Step 9: View Terraform Outputs

```bash
terraform output
```

To view a specific output:

```bash
terraform output resource_group_name
```

### Step 10: Clean Up Azure Resources

When you have completed your exercises and no longer require the infrastructure:

```bash
terraform destroy
```

Review the deletion plan carefully before confirming.

---

## 🔐 Security Best Practices

Security is an important part of Azure administration.

This project provides practical exposure to:

- Azure RBAC and least-privilege access.
- Managed Identities.
- Network Security Groups.
- Private Endpoints.
- Private DNS.
- Storage network restrictions.
- SSH key-based authentication.
- Azure Resource Locks.
- Azure Policy.

Security recommendations:

- Never commit passwords or client secrets to GitHub.
- Do not upload private SSH keys.
- Avoid hardcoding credentials in Terraform files.
- Use Managed Identities wherever appropriate.
- Restrict SSH access to trusted IP addresses.
- Review public IP exposure.
- Review Terraform plans before applying changes.

## 💰 Azure Cost Management

Azure resources may generate charges depending on their configuration and usage.

This project also demonstrates Azure budget configuration and notifications.

Cost management recommendations:

- Monitor Azure spending through Cost Management.
- Configure budget notifications.
- Deallocate VMs when they are not needed.
- Delete unused resources.
- Review costs for Application Gateway, Load Balancer, Private Endpoints, Storage and Log Analytics.
- Remember that deallocating a VM does not eliminate all associated resource costs.

**Important:** Azure budget notifications do not automatically stop resources or prevent additional spending.

---

## 🎓 AZ-104 Certification Alignment

This project supports practical learning across the major AZ-104 skill areas.

| AZ-104 Skill Area | Related Practical Topics |
|---|---|
| Manage Azure identities and governance | Managed Identities, RBAC, Azure Policy, Resource Locks |
| Implement and manage storage | Storage Accounts, Blob Storage, Azure Files, Lifecycle Management |
| Deploy and manage Azure compute resources | Linux VMs, VMSS, ACI, App Service |
| Implement and manage virtual networking | VNets, Subnets, NSGs, Peering, Private Endpoints, Load Balancer, Application Gateway |
| Monitor and maintain Azure resources | Azure Monitor, Log Analytics, DCR, Alerts, Backup |

This repository is intended as a practical companion to the AZ-104 certification learning path. It does not replace the official Microsoft Learn material.

## 📸 Project Screenshots

Screenshots will be added to demonstrate successful Azure deployments.

Suggested evidence to include:

- Azure Resource Group
- Virtual Network and Subnets
- Network Security Groups
- Linux Virtual Machine
- Storage Account and Blob Container
- Managed Identity and RBAC
- Log Analytics Workspace
- Recovery Services Vault
- Load Balancer and Application Gateway
- Azure App Service
- Azure Container Registry and Container Instances
- Azure Budget Configuration

## 📚 Learning Resources

- [Microsoft Learn – AZ-104](https://learn.microsoft.com/en-us/credentials/certifications/azure-administrator/)
- [Terraform Documentation](https://developer.hashicorp.com/terraform/docs)
- [AzureRM Provider Documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Azure CLI Documentation](https://learn.microsoft.com/en-us/cli/azure/)

## 👨‍💻 About the Author

**TechwithAnkush**

Microsoft Azure | Microsoft Entra ID | Cloud Security | Terraform | Infrastructure as Code

This project is part of my practical Azure training and cloud engineering learning initiatives.

My objective is to help students understand Microsoft Azure through real-world implementation, practical labs, and automation.

---

## ⭐ Support This Project

If you find this repository useful:

- Give this repository a ⭐ Star.
- Fork the repository.
- Try the practical exercises.
- Share your feedback.
- Contribute improvements.

**Happy Learning! Happy Automating! 🚀**

