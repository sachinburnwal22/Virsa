# 🧓🏼✨ Virasa – Preserving the Legacy of Our Elders

> *"Every wrinkle tells a story. Every hand, a heritage."*

**Virasa** is a digital heritage platform and artisan marketplace dedicated to **preserving the stories, lived wisdom, traditional crafts, and cultural contributions of elderly individuals and artisans across India**.

---

## 1. Existing Application Architecture

- **Framework:** Next.js `15.4.5` (App Router) with React `18.3.1` and TypeScript
- **Styling & UI:** Tailwind CSS, Framer Motion, Lucide React
- **Architecture:** Frontend / SSR Next.js application with client-side state management via React Contexts (`auth-context.tsx`, `cart-context.tsx`, `favorites-context.tsx`). There is no backend database or API server.
- **Key Features:** Story Showcase & Submission, Crafts Archive, Artisan Profiles, Image & Video Support (`/images/p.jpg`, `/video/v111.mp4`), Contact Form, Cart & Favorites.

---

## 2. AWS & DevOps Architecture

```mermaid
graph TB
    User["Public User / Browser"] -->|HTTP :80| AppSG["App Security Group (80, 443 public; 22 admin; 5666/22/ICMP from Monitoring SG)"]
    Admin["Admin / WSL Ubuntu (117.251.86.150/32)"] -->|SSH :22 / Ansible| AppSG
    Admin -->|SSH :22 & HTTP :80| MonSG["Monitoring Security Group (22, 80 admin IP only)"]

    subgraph VPC["AWS VPC (10.0.0.0/16) - ap-southeast-2"]
        subgraph PublicSubnet["Public Subnet (10.0.1.0/24)"]
            subgraph AppEC2["EC2 #1: Virasa App Server (t3.micro, Ubuntu 22.04)"]
                Nginx["Nginx Reverse Proxy (:80)"] -->|"127.0.0.1:3000"| Docker["Docker Container: virasa-web (Next.js Standalone, non-root)"]
                NRPE["Nagios NRPE Agent (:5666)"] -.->|Monitors| Docker
                NRPE -.->|Monitors| Nginx
            end

            subgraph MonEC2["EC2 #2: Nagios Monitoring Server (t3.micro, Ubuntu 22.04)"]
                Apache["Apache2 + Basic Auth (/nagios)"] --> Nagios["Nagios Core 4.5.9"]
            end

            Nagios -->|"check_nrpe (:5666), check_http (:80), check_ssh (:22), check_ping"| AppEC2
        end
    end
```

### DevOps Tools & Roles
| Tool | Role in Virasa |
| :--- | :--- |
| **Terraform (`>= 1.6`)** | Provisions VPC, public subnet, IGW, route table, least-privilege security groups, IAM role/profile, SSH key pair, and two Ubuntu 22.04 EC2 instances (`terraform/`). |
| **Docker & Compose** | Packages Virasa in a 3-stage `node:20-alpine` image (`310MB`) using Next.js `standalone` mode, non-root user `nextjs`, loopback port binding (`127.0.0.1:3000:3000`), and `HEALTHCHECK`. |
| **Ansible (WSL Ubuntu)** | Automates OS updates, Docker Engine/Compose installation, Virasa deployment, Nginx reverse proxy setup, NRPE agent configuration, and Nagios Core installation (`ansible/`). |
| **Nginx** | Reverse proxy on port `80` forwarding to `127.0.0.1:3000` with proxy headers, gzip compression, security headers, and optional Let's Encrypt Certbot HTTPS. |
| **Nagios Core + NRPE** | Out-of-band monitoring of HTTP availability, SSH, Ping RTT, CPU load, Memory, Disk, Docker daemon, `virasa-web` container health, and Nginx service. |

---

## 3. Quick Start & Deployment Guide

### Local Development
```bash
npm install
npm run dev
```

### Local Docker Testing
```bash
docker compose up -d --build
# Open http://localhost:3000
docker compose down
```

### AWS Deployment (Terraform + Ansible)
1. **Provision Infrastructure (`terraform/`):**
   ```bash
   cd terraform
   cp terraform.tfvars.example terraform.tfvars
   # Set my_ip_cidr and ssh_public_key_path in terraform.tfvars
   terraform init
   terraform plan
   terraform apply
   ```
2. **Configure & Deploy via Ansible (WSL Ubuntu):**
   ```bash
   cd ansible
   # Populate inventory/hosts.ini with IPs from `terraform output`
   export ANSIBLE_CONFIG=./ansible.cfg
   ansible all -m ping
   ansible-playbook playbooks/setup_servers.yml
   ansible-playbook playbooks/install_docker.yml
   ansible-playbook playbooks/deploy_virasa.yml
   ansible-playbook playbooks/configure_nginx.yml
   ansible-playbook playbooks/install_nagios_agent.yml
   ansible-playbook playbooks/install_nagios_server.yml
   ```

---

## 4. Environment Variables & Secrets
- Virasa has **no `.env` files or backend secrets** required at runtime (`NODE_ENV=production`, `PORT=3000`, `HOSTNAME=0.0.0.0`, `NEXT_TELEMETRY_DISABLED=1` are set in `docker-compose.yml`).
- Sensitive Ansible variables (e.g., `vault_nagios_admin_password`) should be encrypted using **Ansible Vault** (`ansible-vault encrypt inventory/group_vars/vault.yml`).
- `terraform.tfvars`, `*.tfstate*`, `*.pem`, `*.key`, and `*vault_pass*` are excluded from Git via `.gitignore`.

---

## 5. Security Considerations
- **Port `3000` is never exposed publicly:** Docker binds `127.0.0.1:3000:3000` and AWS Security Group `virasa-prod-app-sg` only opens ports `80` and `443` publicly.
- **SSH & Nagios UI IP Restriction:** SSH (`22`) and Nagios Web UI (`80`) are restricted to `my_ip_cidr` (`YOUR_PUBLIC_IP/32`).
- **NRPE Isolation:** Port `5666` is open only from `virasa-prod-monitoring-sg` (not `0.0.0.0/0`), and `nrpe.cfg` enforces `allowed_hosts`.
- **Non-Root Container & IMDSv2:** Container runs as `nextjs` (UID `1001`); EC2 instances enforce IMDSv2 (`http_tokens = "required"`) and encrypted `gp3` EBS volumes.

---

## 6. Cost Considerations & Post-Presentation Cleanup
- Running `2 × t3.micro` + two `20 GB gp3` EBS volumes in `ap-southeast-2` for a **1-week college presentation** costs roughly **\$4–\$6 USD total** (or **\$0** when covered by AWS Free Account credits).
- **Important:** Immediately after your presentation, destroy all AWS resources so no ongoing charges accrue:
  ```bash
  cd terraform
  terraform destroy
  ```

---

## 7. Presentation Demo & Troubleshooting

### Live Alert Demonstration (For Presentation)
1. Open the Nagios Dashboard (`http://<MONITORING_PUBLIC_IP>/nagios`, user: `nagiosadmin`).
2. SSH into `virasa-app` and temporarily stop Nginx or the container:
   ```bash
   sudo systemctl stop nginx
   ```
3. Force a re-check in Nagios (or wait ~1 minute) to show `Virasa HTTP Availability` and `Nginx Reverse Proxy Service` transition to **CRITICAL**.
4. Restore the service (`sudo systemctl start nginx`) to demonstrate automatic recovery to **OK**.

### Common Troubleshooting
- **Cannot reach Nagios or SSH after IP change:** Your ISP public IP changed. Update `my_ip_cidr` in `terraform/terraform.tfvars` and run `terraform apply`.
- **Docker permission error for `ubuntu` user:** Reconnect SSH after `install_docker.yml` so group membership refreshes.
- **Nagios Web UI 404:** Verify `apache2` was restarted after `make install-webconf` (`sudo systemctl restart apache2`).
