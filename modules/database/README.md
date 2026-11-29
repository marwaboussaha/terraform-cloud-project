# database

Utilisé depuis environments/dev, test et prod. Voir main.tf de ces environnements pour un exemple.

Entrées : name, subnets, sg, db_instance_class

Sorties : host, secret_arn

## Utilisation
Depuis `environments/dev`, appeler `module "database"` avec `source = "../../modules/database"` et les entrées définies dans `variables.tf`. Exemple complet dans `environments/dev/main.tf`. Les sorties sont dans `outputs.tf`. Ne pas appliquer le module isolément.
