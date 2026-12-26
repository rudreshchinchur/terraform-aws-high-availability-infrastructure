# AWS High Availability Infrastructure using Terraform

## Overview
Designed and provisioned a highly available AWS infrastructure
using Terraform (Infrastructure as Code).

## Architecture Components

- Custom VPC
- Public and Private Subnets across two Availability Zones
- Internet Gateway
- NAT Gateways
- Route Tables and Associations
- Application Load Balancer
- Target Group and Health Checks
- EC2 Launch Template
- EC2 Auto Scaling Group
- Amazon RDS MySQL
- Security Groups

## Architecture Flow

Internet
   |
Application Load Balancer
   |
Target Group
   |
Auto Scaling Group
   |
EC2 Instances in Private Subnets
   |
Amazon RDS MySQL

## Technologies Used

- AWS
- Terraform
- Linux
- Git and GitHub

## Key Concepts Demonstrated

- Infrastructure as Code
- Multi-AZ architecture
- Network segmentation
- Public and private routing
- High availability
- Load balancing
- Auto scaling
- Database isolation
- Security group-based access control

## Deployment

1. Configure AWS credentials.
2. Initialise Terraform using terraform init.
3. Validate configuration using terraform validate.
4. Review infrastructure using terraform plan.
5. Deploy using terraform apply.

## Cleanup

Run terraform destroy to remove the
resources managed by this configuration.
