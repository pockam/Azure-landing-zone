# Terraform Landing Zone for Azure SQL Managed Instance Migration

Cette configuration Terraform crée une landing zone test Azure pour migrer une base SQL Server vers Azure SQL Managed Instance.

## Objectifs
- Déployer un VNet sécurisé avec sous-réseaux délégués
- Provisionner Azure SQL Managed Instance
- Provisionner Azure Database Migration Service
- Créer un compte de stockage sécurisé pour les données de migration
- Créer un espace Log Analytics pour la supervision
- Créer un Key Vault sécurisé avec purge protection activée

## Fichiers
- `main.tf` : définition des ressources Azure
- `variables.tf` : paramètres utilisés pour la landing zone
- `outputs.tf` : sorties Azure utiles après le déploiement
- `terraform.tfvars.example` : exemple de valeurs à adapter

## Utilisation
1. Installez Terraform (version 1.5+ recommandée).
2. Configurez l’authentification Azure : `az login` ou Azure CLI / Managed Identity.
3. Copiez `terraform.tfvars.example` en `terraform.tfvars` et ajoutez `sql_administrator_password` de façon sécurisée.

```bash
cd infra/terraform
terraform init
terraform plan
terraform apply
```

## Sécurité
- Ne mettez pas `sql_administrator_password` en clair dans le dépôt.
- Préférez un secret stocké dans un pipeline ou Terraform Cloud variables.
- Le `Key Vault` est configuré avec `purge_protection_enabled = true`.
- Le stockage est configuré avec `allow_blob_public_access = false` et `supports_https_traffic_only = true`.

## Notes
- Après le déploiement, configurez un projet DMS pour migrer la source SQL Server vers `azurerm_sql_managed_instance.sql_mi`.
- Vérifiez la connectivité réseau entre la source SQL Server et le VNet Azure avant de lancer la migration.
