# Project 01: Terraform Infrastructure Automation on AWS

## Project Overview

This project demonstrates Infrastructure as Code (IaC) using Terraform to provision AWS infrastructure and automatically deploy a web server using EC2 User Data.

The infrastructure is created and managed through Terraform rather than manually configuring AWS resources.

## Architecture

The project provisions the following AWS resources:

- AWS VPC
- Public Subnet
- Internet Gateway
- Public Route Table
- Route Table Association
- Security Group
- EC2 Instance (Amazon Linux 2023)
- Nginx Web Server

## Technologies Used

- AWS
- Terraform
- Linux (Amazon Linux 2023)
- Bash Shell Scripting
- Nginx
- Git and GitHub

## Project Structure

```text
Project-01-Terraform-Infrastructure/
├── .gitignore
├── .terraform.lock.hcl
├── main.tf
├── outputs.tf
├── providers.tf
├── user_data.sh
└── variables.tf
```

## Automation Workflow

1. Configure the AWS provider.
2. Initialize Terraform.
3. Create the VPC and public networking resources.
4. Configure security group rules for HTTP and restricted SSH access.
5. Launch an EC2 instance.
6. Execute the User Data script during instance initialization.
7. Install and start Nginx automatically.
8. Deploy a custom HTML webpage.
9. Retrieve infrastructure details using Terraform outputs.

## Prerequisites

- AWS account with appropriate IAM permissions.
- AWS CLI installed and configured.
- Terraform installed.
- Existing EC2 key pair named `devops-project-key`, or update the Terraform variable to use your own key pair.
- SSH private key available locally.

## Deployment Steps

Clone the repository:

```bash
git clone https://github.com/Yogesh16091998/devops-learning-lab.git
cd devops-learning-lab/Terraform/Project-01-Terraform-Infrastructure
```

Initialize Terraform:

```bash
terraform init
```

Format the configuration:

```bash
terraform fmt
```

Validate the configuration:

```bash
terraform validate
```

Review the execution plan:

```bash
terraform plan
```

Deploy the infrastructure:

```bash
terraform apply
```

Retrieve infrastructure outputs:

```bash
terraform output
```

Access the website using the EC2 public IP:

```text
http://<EC2-PUBLIC-IP>
```

## User Data Automation

The `user_data.sh` script automatically:

- Updates installed packages.
- Installs Nginx.
- Creates a custom HTML webpage.
- Enables Nginx at system startup.
- Starts the Nginx service.

Terraform uses `user_data_replace_on_change = true` so changes to User Data trigger EC2 replacement.

## Troubleshooting and Learning

During deployment, I encountered and resolved:

- SSH connectivity issues caused by an outdated client public IP in the security group.
- Cloud-init execution failure caused by a missing shebang at the beginning of the User Data script.
- Nginx installation and service startup issues.

Verification commands:

```bash
sudo cloud-init status --long
sudo systemctl status nginx
curl -I http://localhost
```

## Security Considerations

- Restrict SSH access to your own public IP using a `/32` CIDR.
- Allow HTTP access only as required.
- Never commit AWS credentials or private SSH keys.
- Never commit Terraform state files.
- Use IAM permissions following least-privilege principles.

## Cleanup

To remove the Terraform-managed infrastructure:

```bash
terraform destroy
```

Review the destruction plan and confirm only when you intend to delete the infrastructure.

**Note:** EC2 and other AWS resources may incur charges while running.

## Learning Outcomes

- Infrastructure as Code using Terraform.
- AWS networking fundamentals.
- EC2 provisioning and configuration.
- Bash scripting and cloud-init.
- Automated Nginx deployment.
- Terraform lifecycle and resource replacement.
- Git version control and GitHub project documentation.
