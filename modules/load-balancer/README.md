# load-balancer

Utilisé depuis environments/dev, test et prod. Voir main.tf de ces environnements pour un exemple.

Entrées : name, subnets, sg, vpc_id

Sorties : dns, target_arn

## Utilisation
Depuis `environments/dev`, appeler `module "load_balancer"` avec `source = "../../modules/load-balancer"` et les entrées définies dans `variables.tf`. Exemple complet dans `environments/dev/main.tf`. Les sorties sont dans `outputs.tf`. Ne pas appliquer le module isolément.
