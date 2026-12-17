# 03 — CI/CD

## Purpose

The pipeline replaces manual backend packaging, uploading and verification. GitHub orchestrates the workflow; runners execute its steps. Infrastructure changes are not applied by this workflow.

```mermaid
flowchart TD
  T[Push to main / matching PR / manual dispatch] --> C[Hosted runner: Validate and Build]
  C --> K[Checkout and Python setup]
  K --> D[Install dependencies / pip check / compile]
  D --> S[FastAPI /health smoke test]
  S -->|Pass| Z[ZIP source artifact]
  S -->|Fail| X[Stop: no deployment]
  Z --> I{main and not PR?}
  I -->|Yes| R[Self-hosted runner in Azure]
  I -->|No| N[CI only]
  R --> A[Download artifact / az login --identity]
  A --> P[Private SCM ZIP deployment / Oryx build]
  P --> H[HTTP smoke tests: health / ready / assets]
```

## Actual workflow behavior

File: `.github/workflows/backend-cicd.yml`.

| Element | Implementation |
|---|---|
| Push / PR filters | main; backend/** and workflow file |
| Manual trigger | workflow_dispatch |
| Workflow token | contents: read |
| CI runner | ubuntu-latest, Python 3.12 |
| CI checks | pip install, pip check, compileall, TestClient /health |
| Artifact | backend-package, backend.zip, retention 7 days |
| CD condition | build succeeded, main, not pull_request |
| CD runner | self-hosted, linux, x64, lab02-deploy |
| Authentication | Azure CLI using VM system-assigned managed identity |
| Deployment | az webapp deploy, ZIP via private SCM, tracked status |
| Post-deployment checks | /health, /ready, /assets; retries for startup |
| Cleanup | az logout, even on failure |

The ZIP is a source deployment artifact, not an immutable runtime image. App Service performs a second dependency installation through Oryx because SCM_DO_BUILD_DURING_DEPLOYMENT is enabled. Some dependencies remain unpinned; a repeat deployment can resolve different transitive versions.

## Why manual runs exist

A commit changing only Terraform, the frontend, or documentation does not trigger this backend workflow. Manual dispatch is useful after a networking change, such as attaching NAT Gateway, to recheck runner connectivity, artifact download, authentication, deployment and application readiness. It redeploys the selected revision, potentially restarting the application even without source changes.

## Troubleshooting

| Symptom | First diagnostic |
|---|---|
| Waiting for runner | Runner service status, online state and labels |
| ImportError despite pip check | Runtime dependency compatibility; inspect CI traceback |
| SCM connection failure | Private DNS, TCP/TLS connectivity, runner VNet |
| Authorization failure | VM identity and backend-scoped RBAC |
| /health succeeds; /ready fails | SQL connectivity, runtime driver, identity and permissions |
| CI fails | CD should not run; correct code/dependencies and push again |

The project encountered an OpenTelemetry import failure caused by an incompatible resolved dependency combination. The CI smoke test prevented deployment. The explicit Azure Monitor package version and removal of the conflicting OpenTelemetry API pin resolved the issue in the lab.

## Operational boundary

The self-hosted runner is persistent and shares the management VM. Restrict repository access and workflow modifications. Pull request validation uses hosted compute under the committed workflow, but this alone is not protection against a malicious authorized workflow modification. Production improvements include dedicated ephemeral deployment runners, environment approvals, protected branches, action SHA pinning, locked dependencies and artifact integrity verification.

Frontend deployment and Terraform plan/apply remain manual in LAB02.
