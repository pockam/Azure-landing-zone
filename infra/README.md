# Landing Zone IaC for Azure SQL Managed Database Migration

Cette infrastructure as code implémente une landing zone de test Azure selon le modèle CAF pour une migration SQL Server vers Azure SQL Managed Instance.

## Objectifs
- Provisionner une zone réseau sécurisée avec un VNet délégué
- Déployer Azure SQL Managed Instance en mode General Purpose
- Déployer Azure Database Migration Service (DMS) dans une sous-réseau dédié
- Créer un compte de stockage sécurisé pour les données de migration et diagnostics
- Créer un espace de travail Log Analytics pour la supervision
- Créer un Key Vault sécurisé avec purge protection activée

## Contenu
- `main.bicep`: définition de l’infrastructure
- `landing-zone.parameters.json`: paramètres d’exemple à adapter

## Stratégie CAF couverte
- Identity: utilisation d’Azure AD et de RBAC via des ressources scoped
- Security: Key Vault, TLS 1.2 obligatoire, stockage privé et réseau segmenté
- Governance: tags, conventions de nommage et monitoring
- Network: VNet, sous-réseaux délégués, zone DNS privée
- Management: Log Analytics, diagnostic, services gérés pour migration

## Déploiement
1. Créer ou choisir le groupe de ressources target.
2. Passer un mot de passe administrateur sécurisé via un paramètre sécurisé.
3. Déployer avec `az deployment group create` :

```powershell
az deployment group create \
  --resource-group <nom-du-rg> \
  --template-file infra/main.bicep \
  --parameters @infra/landing-zone.parameters.json
```

4. Vérifier les sorties et récupérer `sqlManagedInstanceResourceId` et `dmsServiceResourceId`.

## Notes de sécurité
- Ne stockez jamais `sqlAdministratorPassword` en clair dans le dépôt.
- Utilisez un pipeline ou une variable Key Vault pour le mot de passe sécurisé.
- Activez les diagnostics Azure SQL et les alertes de sécurité après déploiement.

## Suivi de migration
Après la création de la landing zone, utilisez Azure Database Migration Service pour configurer un projet de migration de SQL Server vers Managed Instance.
