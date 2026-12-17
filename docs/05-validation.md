# 05 — Validation and engineering decisions

## Demonstrated outcomes

The implementation session included successful deployment of infrastructure, administrator connection through Bastion, Entra-authenticated SQL bootstrap, backend integration and CI/CD. The operator reported successful backend health/readiness/read/write checks, frontend authentication, telemetry ingestion, NAT deployment and final regression checks. These are laboratory observations rather than an independently audited test suite.

| Evidence | Outcome |
|---|---|
| Backend CI/CD run 50121484325 | Successful run reported in CLI output after dependency correction |
| Final NAT and monitoring changes | Present in the inspected repository; operator confirmed successful deployment/checks |
| Backend deployment smoke checks | /health, /ready and /assets configured in the actual workflow |
| SQL application access | Operator confirmed backend read/write functionality |
| Frontend Easy Auth | Operator confirmed successful login and continued functionality |
| Monitoring | Operator confirmed log queries and Application Insights telemetry |
| Terraform | Final networking and drift checks reported successful by operator |

## Engineering decisions

| Problem | Resolution |
|---|---|
| Regional and subscription restrictions | Application in Austria East, existing hub in North Europe |
| Free SQL provisioning restriction | Paid SQL Basic using AzureRM instead of the AzAPI free-tier workaround |
| Private PaaS connectivity | VNet integration plus private endpoints and private DNS |
| ZIP layout issue on Windows | Correct archive structure; later use Linux CI packaging |
| SQL authentication | Backend managed identity and table-level permissions |
| Human device-code authentication restriction | Separate administrative bootstrap from passwordless workload deployment |
| Private SCM access | Deployment runner in the application VNet |
| Runner job remained queued | Restore runner availability / label matching |
| OpenTelemetry import incompatibility | Correct dependency constraints; CI prevents bad deployment |
| Diagnostic settings repeated diff | Remove unsupported/ineffective destination-type override |
| Explicit outbound networking | Standard NAT Gateway on management subnet |

## Interpretation

A successful Terraform plan/apply verifies resource configuration, not every data-plane behavior. A successful CI/CD run verifies the implemented checks, not all security controls, failure recovery paths or production readiness. Architecture and operational guides distinguish implemented configuration from separately maintained prerequisites.
