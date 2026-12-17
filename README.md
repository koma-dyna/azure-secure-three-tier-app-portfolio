# Azure Secure Three-Tier Application

**LAB02 | Cloud & DevOps Engineering Portfolio**

A hands-on implementation of a privately connected three-tier application on Microsoft Azure, extending the enterprise landing zone from LAB01.

## Business case

AlpenTech Asset Management is a fictional internal inventory application. Authenticated users can view and register assets. The project demonstrates separation of presentation, application and data tiers, identity-based access, infrastructure as code, automated backend delivery and operational telemetry.

## Architecture

```mermaid
flowchart TD
  U[Authorized user] -->|HTTPS / Entra ID| F[Flask frontend]
  F -->|VNet integration / private HTTPS| P[Backend private endpoint]
  P --> B[FastAPI backend]
  B -->|VNet integration / TLS 1433| Q[SQL private endpoint]
  Q --> S[Azure SQL Database]
  B -.->|Managed identity / token| E[Microsoft Entra ID]
  G[GitHub-hosted CI] -->|ZIP artifact| R[Self-hosted deployment runner]
  A[Administrator] -->|Azure Bastion / SSH| R
  R -->|Outbound via NAT Gateway| H[GitHub and Azure APIs]
  R -->|Managed identity / private SCM| P
  B --> M[Application Insights]
  F --> L[Log Analytics]
  B --> L
  M --> L
  V[LAB02 VNet: Austria East] <-->|Global VNet peering| W[LAB01 hub: North Europe]
```

The frontend and backend share a Linux B1 App Service plan. They integrate with the application VNet for outbound connectivity; their compute instances are not deployed directly into its subnets. The frontend is reachable only from the configured trusted public IPv4 address and requires Entra authentication. The backend and SQL server disable public network access.

## Technology stack

| Area | Implementation |
|---|---|
| Infrastructure | Terraform, AzureRM 4.81.0, Azure Storage remote state |
| Application | Python 3.12, Flask, FastAPI, Gunicorn, Uvicorn |
| Data | Azure SQL Database Basic, mssql-python |
| Networking | VNet integration, Private Endpoints, Private DNS, global peering, NSG |
| Administration | Ubuntu 24.04 VM, Azure Bastion Basic, Standard NAT Gateway |
| Identity | Microsoft Entra ID, Easy Auth, system-assigned managed identities, Azure RBAC |
| Delivery | GitHub Actions, hosted build runner, private self-hosted deployment runner |
| Observability | Azure Monitor, Log Analytics, Application Insights, OpenTelemetry, KQL |

## Implemented outcomes

- Infrastructure defined in Terraform with a separate LAB02 remote state.
- Private backend and SQL connectivity with encrypted, passwordless database access.
- SQL object-level permissions for the backend identity.
- Browser-based administration of a VM without a public IP; explicit outbound NAT connectivity.
- Automated backend validation, ZIP packaging, private deployment and smoke checks.
- Centralized application/platform logs and backend request telemetry.

The application, deployment pipeline and telemetry were exercised during implementation. This is a learning environment, not a production availability or compliance certification.

## Repository structure

```text
backend/              FastAPI application and SQL connection layer
frontend/             Flask application and HTML template
terraform/            Infrastructure and remote state configuration
examples/workflows/    Backend CI/CD workflow
docs/                 Architecture, security, CI/CD and operating notes
```

## Documentation

- [Architecture](docs/01-architecture.md)
- [Security](docs/02-security.md)
- [CI/CD](docs/03-cicd.md)
- [Operations](docs/04-operations.md)
- [Validation](docs/05-validation.md)

## Reproduction and scope

An Azure subscription, the LAB01 hub and remote state infrastructure are prerequisites. Set environment-specific Terraform variables, establish the Entra application registration and its secret, bootstrap SQL schema/permissions, deploy the frontend and register a private runner before using the backend workflow. See the operations guide. The current repository is an operational private repository; a public portfolio export must be sanitized separately.

The design intentionally uses a single application region and a shared App Service plan. Frontend deployment, SQL schema bootstrap, runner registration and Entra registration lifecycle are not fully automated. Azure services incur costs while provisioned; review and remove temporary administration components when not required.


## Portfolio Edition

This repository is a public portfolio snapshot.

Azure deployment workflows are provided as inactive examples
under examples/workflows.

Before deploying, configure your own Azure subscription,
remote state storage, identities and environment variables.
Replace REPLACE_WITH_STORAGE_ACCOUNT in backend.tf.

