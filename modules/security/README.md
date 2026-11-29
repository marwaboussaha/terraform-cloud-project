# security

Utilisé depuis environments/dev, test et prod. Voir main.tf de ces environnements pour un exemple.

Entrées : name, vpc_id

Sorties : alb_sg, app_sg, db_sg, profile

## Utilisation
Depuis `environments/dev`, appeler `module "security"` avec `source = "../../modules/security"` et les entrées définies dans `variables.tf`. Exemple complet dans `environments/dev/main.tf`. Les sorties sont dans `outputs.tf`. Ne pas appliquer le module isolément.
