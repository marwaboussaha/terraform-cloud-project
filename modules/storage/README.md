# storage

Utilisé depuis environments/dev, test et prod. Voir main.tf de ces environnements pour un exemple.

Entrées : name

Sorties : bucket

## Utilisation
Depuis `environments/dev`, appeler `module "storage"` avec `source = "../../modules/storage"` et les entrées définies dans `variables.tf`. Exemple complet dans `environments/dev/main.tf`. Les sorties sont dans `outputs.tf`. Ne pas appliquer le module isolément.
