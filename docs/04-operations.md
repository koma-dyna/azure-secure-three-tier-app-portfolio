# 04 — Operations

## Prerequisites and inputs

Use a suitable Azure subscription, Terraform, Azure CLI, Git and GitHub CLI. LAB01 hub and remote state storage must already exist. The AzureRM provider is pinned to 4.81.0, with automatic resource provider registration disabled. Register needed Azure namespaces as appropriate: Microsoft.Network, Microsoft.Web, Microsoft.Sql, Microsoft.Compute, Microsoft.OperationalInsights and Microsoft.Insights.

The operational backend configuration points to an existing storage account, a LAB02 container and a state key. Adapt it for a new environment; do not copy existing state into a different subscription. Authenticate using authorized Entra credentials. Terraform variables:

| Variable | Value |
|---|---|
| deployment_ip | Trusted public IPv4 /32 |
| backend_api_url | HTTPS URL of the backend App Service |
| sql_admin_name | Authorized Entra SQL administrator |
| sql_admin_object_id | Entra object ID of that administrator |
| management_ssh_public_key | Public SSH key only |

The web app name suffix is derived from the subscription ID. The frontend registration client ID and workflow target names must be adapted to a new environment. The existing Easy Auth registration and app setting must be prepared before enabling that configuration; fresh provisioning may require a staged apply. Terraform does not recreate the portal-managed secret, enterprise app assignments, SQL schema, application packages or registered runner service.

## Infrastructure workflow

```powershell
az login
$env:ARM_SUBSCRIPTION_ID = (az account show --query id -o tsv)
# Set TF_VAR_* inputs for the selected environment.
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out=tfplan
# Review every change before applying.
terraform apply tfplan
terraform plan -detailed-exitcode
$LASTEXITCODE
```

Exit codes: 0 = no changes, 1 = error, 2 = proposed changes. Plans and state may include credentials and must remain private.

## Manual bootstrap

1. Configure and verify the Entra frontend registration, assignment and secret.
2. Connect through Bastion to the management VM. Install Azure CLI and the SQL client through official distribution channels.
3. Connect to SQL with an approved Entra administrative session and apply the schema/permissions in the security guide.
4. Deploy the Flask frontend with app.py, requirements.txt and templates/ preserved in the archive root.
5. Install and register the GitHub self-hosted runner on the management VM with label lab02-deploy, then configure it as a service. Ensure Azure CLI and network access work under the runner service account.
6. Run backend-cicd.yml from main and verify both jobs.

## Monitoring

The Log Analytics workspace uses PerGB2018, 30-day retention and a 0.1 GB daily quota setting. The quota is not a guaranteed spending cap. Diagnostic settings collect AppServiceHTTPLogs and AppServiceConsoleLogs from both apps. The backend uses azure-monitor-opentelemetry and the Application Insights connection string to export telemetry. SQL dependency auto-instrumentation is not assumed.

The configured metric alert uses Http5xx total greater than 5 over a five-minute window, evaluated every minute, severity 2. No action group is attached.

```kusto
AppRequests
| where TimeGenerated > ago(1h)
| summarize Requests=count(), AvgMs=avg(DurationMs), P95Ms=percentile(DurationMs,95) by Name
```

```kusto
AppServiceHTTPLogs
| where TimeGenerated > ago(1h)
| project TimeGenerated, CsUriStem, ScStatus
| order by TimeGenerated desc
```

## Cost and pause strategy

Review actual charges in Azure Cost Management. Paid Bastion, NAT Gateway, public IPs, B1 App Service plan, SQL Basic, private endpoints, VM compute and storage have different billing lifecycles. Stopping an app does not eliminate plan charges. Deallocating the VM releases compute charges but does not remove its disk or network resources.

To pause administrative infrastructure while preserving the application and VM disk, disable the backend workflow temporarily, deallocate the VM, and remove Bastion and NAT resource definitions through a reviewed temporary Terraform configuration. Keep a committed full configuration. Apply only a plan that destroys the two Bastion resources and four NAT resources/associations, with no unrelated replacements or deletes. The runner is unavailable during the pause. Restore the complete configuration and apply, start the VM, verify outbound IP and runner service, re-enable the workflow and run it manually. Restored public IPs can differ.

For permanent teardown, back up needed database data first and coordinate dependencies between LAB02 and LAB01. Never delete shared state infrastructure while managed resources remain. No automatic backup or disaster recovery validation is asserted here.
