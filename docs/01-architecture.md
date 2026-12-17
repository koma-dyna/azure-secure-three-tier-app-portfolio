# 01 — Architecture

## Design context

LAB02 extends LAB01 rather than creating a second independent landing zone. The application is deployed in Austria East; the existing hub is in North Europe. Region selection was influenced by subscription restrictions and available SKUs.

## Network topology

| Network | CIDR | Function |
|---|---|---|
| LAB01 hub | 10.80.0.0/16 | Existing central connectivity network |
| LAB02 application VNet | 10.83.0.0/16 | Application and administrative connectivity |
| snet-integration-01 | 10.83.1.0/26 | Delegated to Microsoft.Web/serverFarms; outbound App Service integration |
| snet-private-endpoints-01 | 10.83.2.0/24 | Backend and SQL private endpoints |
| snet-management-01 | 10.83.3.0/28 | Management and deployment VM |
| AzureBastionSubnet | 10.83.4.0/26 | Dedicated Bastion subnet |

Two directional peering resources connect the hub and application VNet. Gateway transit and forwarded traffic are disabled. Peering is not a VPN, firewall or transitive routing service. Both peering resources belong to LAB02 state, including the hub-side child resource. Do not manage that same peering from LAB01 state.

## Application and data flows

```mermaid
flowchart LR
  U[User] -->|HTTPS / trusted IP / Easy Auth| F[Flask frontend]
  F -->|Outbound VNet integration| P[Backend PE]
  P --> B[FastAPI backend]
  B -->|Outbound VNet integration| Q[SQL PE]
  Q -->|TLS TCP 1433| D[SQL logical server / database]
  B -.->|SQL audience token| E[Entra ID]
```

The frontend calls the backend using API_URL. The backend obtains SQL_SERVER and SQL_DATABASE from App Service settings, which reference Terraform-managed SQL resources. The backend uses its managed identity to authenticate without a database password. SQL authorization restricts its data access to the intended table.

Private Endpoint supplies private inbound access to a PaaS service; VNet Integration supplies outbound access from App Service into the VNet. They are complementary, not interchangeable.

## DNS

| Private DNS zone | VNet links | Purpose |
|---|---|---|
| privatelink.azurewebsites.net | Application and LAB01 hub | Backend application and SCM/Kudu resolution |
| privatelink.database.windows.net | Application only | Azure SQL resolution |

Private DNS zone groups on the endpoints manage the relevant records. Clients use the normal service FQDN rather than raw endpoint IPs to preserve TLS hostname verification. A hub DNS link for SQL is not configured.

## Administration and delivery

The Ubuntu VM (Standard_DS1_v2, 30 GiB Standard SSD) has no public IP. Its subnet NSG permits inbound SSH from the Bastion subnet and denies other inbound traffic. Bastion Basic has a Standard public IP. A separate Standard NAT Gateway and public IP provide explicit outbound internet connectivity for the management subnet, including runner communication and package downloads. NAT is not an inbound access mechanism or an application-layer firewall.

## Compute and storage

- Linux App Service plan B1, shared by Flask and FastAPI apps; Python 3.12, always-on and /health configured.
- Azure SQL Basic, 2 GB maximum, locally redundant backup storage, Proxy connection policy, Entra-only administrator authentication.
- Terraform state is stored in Azure Blob Storage under a LAB02-specific container/key using Entra CLI authentication.

## Terraform map

| File | Responsibility |
|---|---|
| providers.tf / backend.tf | Provider version and remote state |
| main.tf | Resource group, plan, apps, app settings, identity, Easy Auth |
| networking.tf | VNet and four subnets |
| peering.tf | LAB01 hub lookup and two directional peerings |
| dns.tf / private-endpoint.tf | Private name resolution and PaaS access |
| database.tf | SQL logical server and database |
| bastion.tf / management.tf | Administrative access, VM, NIC, NSG, deployment RBAC |
| nat.tf | NAT gateway, public IP, and associations |
| monitoring.tf | Workspace, Insights, diagnostics and alert |
| variables.tf / outputs.tf | Inputs and resource information |

The inspected configuration describes 36 managed Terraform resource instances plus two data sources. This is a Terraform count, not the number of separately billed Azure objects.
