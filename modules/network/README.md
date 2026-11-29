# network

Utilisé depuis environments/dev, test et prod. Voir main.tf de ces environnements pour un exemple.

Entrées : name, cidr, azs

Sorties : vpc_id, public_ids, app_ids, db_ids

## Utilisation
Depuis `environments/dev`, appeler `module "network"` avec `source = "../../modules/network"` et les entrées définies dans `variables.tf`. Exemple complet dans `environments/dev/main.tf`. Les sorties sont dans `outputs.tf`. Ne pas appliquer le module isolément.
