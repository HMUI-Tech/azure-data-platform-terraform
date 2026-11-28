# Design notes

## Security model

| Principal | Lake | Key Vault |
|---|---|---|
| Pipelines (user-assigned managed identity) | Blob Data Contributor on each container | Secrets User (read) |
| Data readers (Entra group) | Blob Data Reader on `gold` | none |
| Deployer (whoever runs Terraform) | none | Secrets Officer (to seed secrets) |

Account keys are disabled, so every data access is an Entra identity and appears in the audit logs. Access is granted to **groups**, never to individual users.

## Network: IP allow-list instead of private endpoints

Both the lake and Key Vault deny all traffic except allow-listed IP ranges and trusted Azure services. Private endpoints are stronger: traffic never touches a public endpoint. But they need a VNet, private DNS zones and a connection path for every client (VPN, self-hosted runners, Fabric managed private endpoints). For a first platform that cost is often not justified; checkov flags it, and the skip is recorded in the code with this reason.

**Next step when required:** add a VNet module with `azurerm_private_endpoint` for `dfs`, `blob` and `vault`, the matching `privatelink.*` DNS zones, set `public_network_access_enabled = false`, and run deployments from a self-hosted runner inside the network.

## Encryption

Microsoft-managed keys plus infrastructure encryption (two layers). Customer-managed keys are only worth it when a regulation or contract requires holding the key yourself, because you then own key rotation and availability.

## Redundancy

ZRS keeps three copies across availability zones in one region, so data stays in Germany. Use GZRS/RA-GZRS if a regional disaster must be survived, and accept that a copy then lives in the paired region.

## Connecting Microsoft Fabric

- Create a **OneLake shortcut** to the lake's `gold` container, using a workspace identity or the pipelines identity that has the Blob Data roles.
- Store source-system credentials in this Key Vault and reference them from Fabric connections.
- Fabric reaches the lake through trusted-service access or Fabric managed private endpoints, depending on the network choice above.

## State

Remote state in an Azure storage account (`backend "azurerm"`) with Entra authentication (`use_azuread_auth = true`), one state file per environment. The state storage is created once, outside this configuration.
