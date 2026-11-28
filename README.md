# Azure data platform foundation with Terraform

![CI](https://github.com/HMUI-Tech/azure-data-platform-terraform/actions/workflows/ci.yml/badge.svg)

The secure base that a data team needs before the first pipeline runs: a data lake with medallion containers, a Key Vault, an identity for pipelines, **least-privilege access**, audit logging and a **cost budget**. It is defined once in Terraform and deployed to dev and prod from GitHub without stored secrets.

## What gets deployed

```mermaid
flowchart TB
    subgraph RG["rg-dataplat-{env}"]
        ST[("ADLS Gen2 data lake<br/>bronze · silver · gold<br/>no account keys · ZRS · soft delete")]
        KV[("Key Vault<br/>RBAC mode · purge protection")]
        ID["Managed identity<br/>(pipelines)"]
        LA[("Log Analytics<br/>audit logs")]
        B["Budget alert<br/>80% actual, 100% forecast"]
    end
    ID -- "Blob Data Contributor<br/>per container" --> ST
    ID -- "Secrets User (read only)" --> KV
    G["Entra group: data readers"] -- "Blob Data Reader<br/>gold only" --> ST
    ST -. read/write/delete logs .-> LA
    KV -. secret access logs .-> LA
```

| Decision | Why |
|---|---|
| **No storage account keys** (`shared_access_key_enabled = false`) | Every access is an Entra identity that can be audited and revoked. Leaked keys are a common breach path |
| **Managed identity for pipelines** | No client secret to store, rotate or leak |
| **Roles scoped to containers, not the account** | Analysts get `gold` only; raw data stays with the platform |
| **Key Vault in RBAC mode, read-only role for pipelines** | Pipelines can read secrets but not change them |
| **Network default = deny** + IP allow-list | Closed by default, without the cost and complexity of private endpoints (see design notes) |
| **Audit logs to Log Analytics** | Answers "who read this file / this secret?" |
| **Budget with actual and forecast alerts** | Cost problems are found in days, not on the invoice |
| **Germany West Central, ZRS** | Data residency in Germany; survives a zone outage |

## Quality gates (CI on every push)

| Step | Tool |
|---|---|
| Formatting | `terraform fmt -check` |
| Syntax and provider schema | `terraform validate` |
| Best-practice lint (incl. Azure rules) | `tflint` with the azurerm ruleset |
| Security policies | `checkov`: 20 checks pass; 10 are skipped **in code, each with its reason** (for example: no private endpoints, by design) |

## Deploy

`.github/workflows/deploy.yml` runs plan (and optionally apply) per environment using **OpenID Connect**: GitHub exchanges a short-lived token with Entra ID, so no Azure secret is stored in GitHub. Prod sits behind a GitHub environment with required reviewers.

Locally:

```bash
az login
terraform init -backend-config=environments/dev.backend.hcl   # copy from the .example file
terraform plan -var-file=environments/dev.tfvars
```

The values in `environments/*.tfvars` are placeholders (an all-zero group ID, the 203.0.113.0/24 documentation IP range, and example.com).

## Not included (on purpose)

Private endpoints, customer-managed keys, Fabric capacity and Databricks are not included. The trade-offs, and how to add them, are in **[docs/design.md](docs/design.md)**.
