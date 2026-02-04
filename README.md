# Terraform Strapi EC2 Setup

This Terraform configuration provisions a `t3.micro` EC2 instance on AWS and automatically deploys Strapi using a userdata script.

## Setup

1.  **Prerequisites**:
    - Terraform >= 1.3
    - AWS CLI configured with credentials

2.  **Initialize**:
    ```bash
    terraform init
    ```

3.  **Validate**:
    ```bash
    terraform validate
    ```

4.  **Plan**:
    ```bash
    terraform plan
    ```

5.  **Apply**:
    ```bash
    terraform apply
    ```
    Type `yes` to confirm.

## Accessing the Instance

- **SSH**: The `.pem` file (`strapi-key.pem`) will be generated in the root directory.
    ```bash
    chmod 400 strapi-key.pem
    ssh -i strapi-key.pem ec2-user@<public-ip>
    ```

- **Strapi**: Open `http://<public-ip>:1337` in your browser.
    - Note: It might take 5-10 minutes for Strapi to build and start after the instance launches.
    - Setup logs are at `/var/log/user-data.log`.

## Modules

- `modules/networking`: Security Groups.
- `modules/ec2`: EC2 Instance with User Data.
- `modules/security`: SSH Key Pair management.
