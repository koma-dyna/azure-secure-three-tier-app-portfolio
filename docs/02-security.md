# 02 — Security

## Trust boundaries

The public frontend is restricted to a configured IPv4 /32 address and Entra sign-in. Easy Auth is enabled for the frontend only; /health is excluded from user authentication but remains subject to network access restrictions. The application uses a single-tenant registration with an explicit allowed audience/application. Enterprise application assignment was enabled and the lab user assigned during setup. The existing registration and assignment remain external to Terraform.

Backend and SQL public network access are disabled in code. Access is via private endpoints. HTTPS is required for App Service, SQL uses TLS with certificate verification, and FTP/Web Deploy basic publishing authentication is disabled. A private endpoint is a network boundary, not a substitute for application-level authorization: the backend does not currently enforce a separate service-to-service token policy.

## Identities and authorization

| Identity | Authentication | Authorization |
|---|---|---|
| User | Entra ID via Easy Auth | Assigned enterprise application; frontend IP allowlist |
| Backend app | System-assigned managed identity | SQL database user with SELECT and INSERT on dbo.assets |
| Management VM / runner | System-assigned managed identity | Website Contributor scoped to backend App Service |
| SQL administrator | Entra user | Administrative database bootstrap |
| Terraform operator | Azure CLI / Entra ID | Resource and state permissions assigned outside LAB02 |

Azure RBAC governs Azure resource management. SQL GRANT statements govern data-plane operations. Website Contributor is broader than deployment-only access; a compromised runner can alter the backend and potentially access its data indirectly. The private VM and restricted repository are part of the trust model.

## Database bootstrap

Run as the authorized Entra SQL administrator over a private connection, not as the backend runtime identity. For a fresh empty database:

```sql
CREATE TABLE dbo.assets (
    id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(255) NOT NULL,
    category NVARCHAR(100) NOT NULL,
    status NVARCHAR(50) NOT NULL
);
-- Replace placeholder with actual backend App Service identity name.
CREATE USER [BACKEND_APP_NAME] FROM EXTERNAL PROVIDER;
GRANT SELECT ON OBJECT::dbo.assets TO [BACKEND_APP_NAME];
GRANT INSERT ON OBJECT::dbo.assets TO [BACKEND_APP_NAME];
```

The backend uses parameterized SQL statements and commits inserts. Its application connection string uses ActiveDirectoryMSI, Encrypt=yes and TrustServerCertificate=no. Database schema changes are administrative operations, not performed during application startup. Recreating the backend identity requires reviewing and re-establishing the corresponding database principal.

## Credentials and state

The frontend registration secret is stored in an App Service setting created during portal setup. Terraform references its setting name and ignores changes to that one key. This does not exclude the secret from Terraform state. Do not expose state, plan files, CLI tokens, private keys or secret values. Keep Security Defaults enabled; use approved administrative sign-in methods. The runner's managed identity avoids human device-code login for deployment.

## Scope and hardening considerations

This lab is not a complete production security baseline. Secret lifecycle, application-level backend authorization, CSRF defenses, richer validation, comprehensive audit and automated permission-denial testing are outside the demonstrated baseline. Self-hosted runners should never execute untrusted code; keep the operational repository private and restrict write access. Use an isolated, reviewed pipeline for any public portfolio export.
