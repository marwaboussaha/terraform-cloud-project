# compute

Utilisé depuis environments/dev, test et prod. Voir main.tf de ces environnements pour un exemple.

Entrées : name, subnets, sg, profile, target_arn, instance_type, min_size, max_size, image, region, db_host, db_secret, app_secret, bucket, alb_dns

Sorties : asg_name

## Utilisation
Depuis `environments/dev`, appeler `module "compute"` avec `source = "../../modules/compute"` et les entrées définies dans `variables.tf`. Exemple complet dans `environments/dev/main.tf`. Les sorties sont dans `outputs.tf`. Ne pas appliquer le module isolément.
