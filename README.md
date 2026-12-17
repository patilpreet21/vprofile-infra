# AWS EKS Infrastructure Provisioning with Terraform

[![Terraform](https://img.shields.io/badge/Terraform-IaC-7B42BC?logo=terraform)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/Cloud-AWS-FF9900?logo=amazonaws)](https://aws.amazon.com/)
[![Kubernetes](https://img.shields.io/badge/Container%20Orchestration-Kubernetes-326CE5?logo=kubernetes)](https://kubernetes.io/)
[![Amazon EKS](https://img.shields.io/badge/Amazon-EKS-FF9900?logo=amazoneks)](https://aws.amazon.com/eks/)

## Overview

This project provisions the AWS infrastructure required to run containerized applications on **Amazon Elastic Kubernetes Service (EKS)** using **Terraform Infrastructure as Code (IaC)**.

The configuration automates the provisioning of the VPC networking components, IAM roles and policies, EKS control plane, managed worker nodes, OIDC identity provider, and Amazon EBS CSI Driver integration.

It also includes a Kubernetes Ingress manifest to expose the Argo CD server through an AWS Application Load Balancer using the AWS Load Balancer Controller.

The infrastructure is managed through Terraform, making resource provisioning repeatable, configurable, and easier to maintain.

## Architecture

The infrastructure consists of the following components:

1. **Amazon VPC** – Creates a dedicated VPC with DNS support and DNS hostnames enabled.
2. **Public Subnets** – Creates two public subnets across separate Availability Zones.
3. **Internet Gateway** – Provides internet connectivity to the public subnets.
4. **Route Table** – Configures the default internet route through the Internet Gateway.
5. **IAM Roles and Policies** – Configures IAM permissions for the EKS control plane, worker nodes, and EBS CSI Driver.
6. **Amazon EKS Cluster** – Provisions the managed Kubernetes control plane.
7. **Managed Node Group** – Provisions EC2 worker nodes for running Kubernetes workloads.
8. **OIDC Identity Provider** – Enables IAM Roles for Service Accounts (IRSA).
9. **Amazon EBS CSI Driver** – Configures the EKS add-on and IAM permissions for persistent storage.
10. **Amazon S3 Backend** – Stores Terraform state remotely.

### Architecture Flow

```text
                 AWS Cloud
                     |
                Amazon VPC
                     |
          -----------------------
          |                     |
     Public Subnet 1       Public Subnet 2
       us-east-1a            us-east-1b
          |                     |
          -----------+-----------
                     |
              Internet Gateway
                     |
              Route Table
                     |
              Amazon EKS
              Control Plane
                     |
             Managed Node Group
                     |
              EC2 Worker Nodes
                     |
           Kubernetes Workloads
                     |
            Argo CD / Applications

      Supporting Components:
      - IAM Roles and Policies
      - OIDC Provider / IRSA
      - Amazon EBS CSI Driver
      - S3 Terraform Remote State
```

## Technology Stack

| Technology | Purpose |
|---|---|
| AWS | Cloud infrastructure |
| Terraform | Infrastructure as Code |
| Amazon VPC | Network isolation |
| Public Subnets | Network placement for EKS resources |
| Internet Gateway | Internet connectivity |
| IAM | Identity and access management |
| Amazon EKS | Managed Kubernetes control plane |
| Amazon EC2 | Kubernetes worker nodes |
| Amazon S3 | Remote Terraform state storage |
| OIDC / IRSA | IAM authentication for Kubernetes service accounts |
| Amazon EBS CSI Driver | Persistent storage integration |
| Kubernetes Ingress | Application routing |
| AWS Application Load Balancer | External traffic routing to Argo CD |

## Repository Structure

```text
vprofile-infra/
│
├── main.tf              # AWS provider and infrastructure resources
├── variables.tf         # Configurable Terraform variables
├── outputs.tf           # EKS cluster outputs
├── backend.tf           # S3 remote state configuration
├── iam_policy.json      # IAM policy document
├── argocd-ingress.yaml  # Argo CD Kubernetes Ingress manifest
└── .gitignore           # Files excluded from version control
```

## Infrastructure Configuration

The main configuration values are defined in `variables.tf`.

| Variable | Default Value | Description |
|---|---|---|
| `region` | `us-east-1` | AWS deployment region |
| `cluster_name` | `vprofile-eks-cluster` | EKS cluster name |
| `vpc_cidr` | `10.0.0.0/16` | VPC CIDR block |
| `public_subnets` | `10.0.1.0/24`, `10.0.2.0/24` | Public subnet CIDRs |
| `availability_zones` | `us-east-1a`, `us-east-1b` | Availability Zones |
| `instance_type` | `m7i-flex.large` | Worker node instance type |
| `min_size` | `1` | Minimum worker nodes |
| `max_size` | `2` | Maximum worker nodes |
| `desired_size` | `1` | Desired worker nodes |

You can customize these values based on your infrastructure requirements.

## Terraform Remote State Management

Terraform state is configured to use an Amazon S3 backend.

Current backend configuration:

| Configuration | Value |
|---|---|
| Bucket | `project-gitops` |
| Key | `eks/terraform.tfstate` |
| Region | `us-east-1` |

**Important:** The S3 bucket must be created before running `terraform init`. The backend bucket is not provisioned by the Terraform resources in this repository.

Remote state storage provides centralized state management and allows Terraform to track the infrastructure from a remote backend.

## Prerequisites

Before provisioning the infrastructure, ensure that you have:

- An AWS account.
- AWS CLI installed.
- Terraform installed.
- kubectl installed.
- An IAM identity with permissions to provision the required AWS resources.
- An existing S3 bucket named `project-gitops` in `us-east-1`.

Configure AWS credentials:

```bash
aws configure
```

Verify your AWS identity:

```bash
aws sts get-caller-identity
```

## Deployment Steps

### 1. Clone the Repository

```bash
git clone https://github.com/patilpreet21/vprofile-infra.git

cd vprofile-infra
```

### 2. Initialize Terraform

```bash
terraform init
```

This initializes the AWS provider and configures the S3 remote backend.

### 3. Format Terraform Files

```bash
terraform fmt
```

### 4. Validate the Configuration

```bash
terraform validate
```

This checks the Terraform configuration for syntax and internal consistency.

### 5. Review the Execution Plan

```bash
terraform plan
```

Review the proposed infrastructure changes before applying them.

### 6. Provision the Infrastructure

```bash
terraform apply
```

Review the execution plan and type `yes` when prompted.

Terraform will provision the configured AWS resources.

### 7. Verify Terraform Outputs

```bash
terraform output
```

The configuration exposes:

- EKS cluster name
- EKS cluster endpoint
- EKS cluster ARN

## Connect to the EKS Cluster

After the infrastructure has been provisioned, configure kubectl to connect to the EKS cluster.

```bash
aws eks update-kubeconfig \
  --region us-east-1 \
  --name vprofile-eks-cluster
```

Verify the cluster connection:

```bash
kubectl get nodes
```

Get additional node information:

```bash
kubectl get nodes -o wide
```

## Argo CD Ingress Configuration

The repository includes `argocd-ingress.yaml`, a Kubernetes Ingress manifest for exposing the Argo CD server through an AWS Application Load Balancer.

The manifest configures:

- AWS Load Balancer Controller Ingress class.
- Internet-facing Application Load Balancer.
- IP target mode.
- HTTP listener on port 80.
- Argo CD server service as the backend.

### Apply the Ingress

Ensure that the AWS Load Balancer Controller is installed and the Argo CD server service is available in the cluster.

Apply the manifest:

```bash
kubectl apply -f argocd-ingress.yaml
```

Verify the Ingress resource:

```bash
kubectl get ingress -n argocd
```

Check the assigned load balancer address:

```bash
kubectl describe ingress argocd-ingress -n argocd
```

**Note:** The Ingress manifest is applied separately using kubectl. It is not provisioned directly by the Terraform configuration.

## Cleanup

To avoid unnecessary AWS charges, destroy the infrastructure when it is no longer required.

First, review the resources that will be destroyed:

```bash
terraform plan -destroy
```

Destroy the infrastructure:

```bash
terraform destroy
```

Confirm the operation when prompted.

**Important:**
- Review all resources before destroying them.
- Check for resources created outside Terraform, such as additional Kubernetes resources or load balancers.
- The S3 backend bucket is separate from the infrastructure managed by this configuration and should not be assumed to be deleted by `terraform destroy`.

## Related Project Repositories

This application is part of a broader AWS DevOps implementation.

| Repository | Purpose |
|---|---|
| [vprofile-app](https://github.com/patilpreet21/vprofile-app) | Application source code and CI/CD pipeline |
| [vprofile-infra](https://github.com/patilpreet21/vprofile-infra) | AWS infrastructure provisioning using Terraform |
| [vprofile-helm](https://github.com/patilpreet21/vprofile-helm)  | Helm charts and Kubernetes deployment configuration |

## Security Considerations

- Never commit AWS access keys, secret keys, or other credentials.
- Use IAM identities with only the permissions required for deployment.
- Restrict access to the Terraform state bucket.
- Review IAM policies before attaching them to AWS identities.
- Review network access and security group rules before using the infrastructure in production.
- Consider private subnets and controlled outbound connectivity for production EKS workloads.
- Review AWS resource costs before provisioning.

## Key Learnings

Through this project, I gained practical experience with:

- Provisioning AWS infrastructure using Terraform.
- Creating and configuring VPC networking components.
- Deploying an Amazon EKS cluster.
- Configuring managed Kubernetes node groups.
- Creating IAM roles and attaching AWS-managed policies.
- Integrating OIDC and IAM Roles for Service Accounts (IRSA).
- Configuring the Amazon EBS CSI Driver add-on.
- Managing Terraform remote state using Amazon S3.
- Connecting to EKS using kubectl.
- Exposing Argo CD through Kubernetes Ingress and AWS Load Balancer Controller.

## Author

**Preet Patil**

AWS DevOps Engineer | Terraform | AWS | Kubernetes | CI/CD

**GitHub:** [patilpreet21](https://github.com/patilpreet21) | **LinkedIn:** [Preet Patil](https://www.linkedin.com/in/preet-patil/)

---

If you find this project useful, feel free to explore the repository and provide feedback.
