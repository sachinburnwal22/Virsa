# Virasa Terraform Infrastructure

Provisions the AWS infrastructure for **Virasa** using a two-instance architecture:
- **Application Server (`virasa-prod-app-server`)**: Ubuntu 22.04 LTS (`t3.micro`), public HTTP/HTTPS via Nginx, SSH restricted to `my_ip_cidr`, NRPE (`5666`) restricted to the Monitoring Security Group. Internal Next.js port `3000` is never exposed publicly.
- **Monitoring Server (`virasa-prod-monitoring-server`)**: Ubuntu 22.04 LTS (`t3.micro`), Nagios Core Web UI (`80`) and SSH (`22`) restricted to `my_ip_cidr` only.

## Usage

1. Copy the example variables file:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Update `my_ip_cidr` and `ssh_public_key_path` in `terraform.tfvars`.
3. Initialize, validate, and plan:
   ```bash
   terraform init
   terraform validate
   terraform plan
   ```
4. Apply (only after reviewing the plan):
   ```bash
   terraform apply
   ```
5. Tear down after your demo/presentation to avoid any ongoing charges:
   ```bash
   terraform destroy
   ```
