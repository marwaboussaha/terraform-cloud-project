
# CV Builder — Infrastructure Cloud AWS avec Terraform et CI/CD

## 1. Présentation du projet

Ce projet consiste à concevoir, automatiser, sécuriser et déployer une infrastructure Cloud sur Amazon Web Services (AWS) à l'aide de Terraform et GitHub Actions.

L'infrastructure héberge CV Builder, une application Web de création et de gestion de CV développée avec Django, HTML et CSS.

### Objectifs

- Automatiser le provisionnement des ressources Cloud.
- Garantir la disponibilité de la couche applicative.
- Sécuriser les accès réseau et les données.
- Centraliser les données avec PostgreSQL.
- Automatiser les validations et les déploiements avec CI/CD.
- Séparer les environnements DEV, TEST et PROD.
- Optimiser les coûts des ressources AWS.

Le code de l'application Django est maintenu séparément du code de l'infrastructure.

## 2. Architecture Cloud

L'infrastructure repose sur les services AWS suivants :

| Service | Utilisation |
|---|---|
| Amazon VPC | Isolation du réseau |
| Public Subnets | Hébergement du Load Balancer et du NAT Gateway |
| Private Subnets | Hébergement des EC2 et de RDS |
| Internet Gateway | Connectivité Internet du VPC |
| NAT Gateway | Accès Internet sortant des EC2 privées |
| Application Load Balancer | Distribution du trafic |
| Amazon EC2 | Hébergement de Django dans Docker |
| Launch Template | Configuration des instances EC2 |
| Auto Scaling Group | Adaptation de la capacité applicative |
| Amazon RDS | Hébergement de PostgreSQL |
| Amazon S3 | Stockage des fichiers et des états Terraform |
| Amazon ECR | Stockage des images Docker |
| AWS IAM | Gestion des identités et permissions |
| AWS Secrets Manager | Gestion des secrets |
| AWS Certificate Manager | Certificat HTTPS |
| Amazon CloudWatch | Métriques et Auto Scaling |
| GitHub Actions | Pipeline CI/CD |

### Architecture logique

```mermaid
flowchart TD
    U[Utilisateurs Internet] --> ALB[Application Load Balancer]
    ALB --> EC1[EC2 Django - AZ A]
    ALB --> EC2[EC2 Django - AZ B]

    EC1 --> RDS[(RDS PostgreSQL)]
    EC2 --> RDS

    EC1 --> S3[(S3 Application)]
    EC2 --> S3

    ECR[Amazon ECR] --> EC1
    ECR --> EC2

    SM[Secrets Manager] --> EC1
    SM --> EC2

    GIT[GitHub Repository] --> CI[GitHub Actions]
    CI --> TF[Terraform]
    TF --> STATE[(S3 Terraform State)]
    TF --> AWS[Infrastructure AWS]
```

### Plan d'adressage réseau DEV

| Ressource | CIDR | Zone |
|---|---|---|
| VPC | 10.20.0.0/16 | us-east-1 |
| Public A | 10.20.1.0/24 | us-east-1a |
| Public B | 10.20.2.0/24 | us-east-1b |
| Private APP A | 10.20.11.0/24 | us-east-1a |
| Private APP B | 10.20.12.0/24 | us-east-1b |
| Private DB A | 10.20.21.0/24 | us-east-1a |
| Private DB B | 10.20.22.0/24 | us-east-1b |

Les sous-réseaux publics utilisent une Internet Gateway.

Les sous-réseaux applicatifs utilisent un NAT Gateway pour les communications sortantes.

Les sous-réseaux de la base de données ne disposent pas de route Internet par défaut.

## 3. Structure du dépôt

```text
terraform-cloud-project/
├── .github/
│   └── workflows/
│       └── terraform.yml
├── bootstrap/
├── modules/
│   ├── network/
│   ├── security/
│   ├── load-balancer/
│   ├── compute/
│   ├── database/
│   └── storage/
├── environments/
│   ├── dev/
│   ├── test/
│   └── prod/
├── scripts/
│   └── terraform-plan.sh
├── docs/
│   ├── architecture.md
│   ├── security.md
│   ├── costs.md
│   └── iam-policy-example.json
├── .gitignore
├── README.md
└── LICENSE
```

Chaque module Terraform possède les fichiers suivants :

```text
module/
├── main.tf
├── variables.tf
├── outputs.tf
├── versions.tf
└── README.md
```

## 4. Prérequis

### Prérequis logiciels

- Terraform >= 1.10.0
- AWS Provider ~> 5.0
- AWS CLI v2
- Git
- Docker
- GitHub
- Python 3
- PowerShell ou Bash
- Un éditeur de code, par exemple Visual Studio Code

### Prérequis Cloud

- Compte AWS Academy Learner Lab actif.
- Région AWS us-east-1.
- Identifiants AWS temporaires valides.
- Profil IAM LabInstanceProfile associé à LabRole.
- Permissions nécessaires pour créer les ressources AWS.
- Certificat ACM valide et domaine contrôlé pour HTTPS.
- Budget AWS Academy suffisant.

### Vérification des installations

```powershell
terraform --version
aws --version
git --version
docker --version
python --version
```

## 5. Authentification AWS sécurisée

Le projet utilise les identifiants temporaires fournis par AWS Academy Learner Lab.

### Configuration locale

1. Démarrer AWS Academy Learner Lab.
2. Ouvrir AWS Details.
3. Afficher les identifiants AWS CLI.
4. Copier les identifiants dans le fichier local :

```text
%USERPROFILE%\.aws\credentials
```

Le fichier doit contenir les trois paramètres suivants, avec les valeurs fournies par Academy :

```ini
[default]
aws_access_key_id = TEMPORARY_ACCESS_KEY
aws_secret_access_key = TEMPORARY_SECRET_KEY
aws_session_token = TEMPORARY_SESSION_TOKEN
```

Configurer la région :

```powershell
aws configure set region us-east-1
```

Vérifier l'authentification :

```powershell
aws sts get-caller-identity
```

Vérifier le profil IAM des EC2 :

```powershell
aws iam get-instance-profile `
  --instance-profile-name LabInstanceProfile
```

Ne jamais enregistrer les identifiants AWS dans Git, Terraform, le Dockerfile ou les scripts du projet.

Les identifiants doivent être renouvelés après expiration de la session Academy.

## 6. Backend distant Terraform

Le backend Terraform utilise Amazon S3 avec :

- Chiffrement AES-256.
- Versioning.
- Blocage des accès publics.
- Communications TLS obligatoires.
- Verrouillage natif S3.
- Restriction des accès IAM.
- Protection contre la destruction accidentelle.
- Séparation des états DEV, TEST et PROD.

### Création du backend

Depuis la racine du projet :

```powershell
terraform fmt -recursive
cd bootstrap

terraform init -input=false
terraform validate
terraform plan -out=tfplan
terraform show -no-color tfplan
```

Après vérification du plan :

```powershell
terraform apply tfplan
```

Récupérer les outputs :

```powershell
$BUCKET = terraform output -raw bucket
$REPOSITORY = terraform output -raw repository
```

Le Bootstrap crée le bucket S3 Terraform State et le dépôt ECR partagé.

L'état initial du Bootstrap est local. Il doit être protégé et sauvegardé dans un emplacement sécurisé hors Git.

### Organisation des états distants

```text
cvbuilder-tfstate-ACCOUNT_ID/
├── dev/
│   └── terraform.tfstate
├── test/
│   └── terraform.tfstate
└── prod/
    └── terraform.tfstate
```

Le backend utilise les paramètres suivants :

```hcl
region       = "us-east-1"
encrypt      = true
use_lockfile = true
```

Le verrouillage empêche les opérations Terraform concurrentes sur un même état.

## 7. Préparation de l'application Django

L'application est développée avec :

- Django
- HTML
- CSS
- Gunicorn
- WhiteNoise
- PostgreSQL
- Docker

L'image Docker doit être construite depuis le dossier séparé de l'application.

### Configuration applicative attendue

L'application doit :

- Écouter sur le port 8000.
- Fournir un endpoint /health/ retournant HTTP 200.
- Utiliser PostgreSQL au lieu de SQLite.
- Utiliser Amazon S3 pour les fichiers utilisateurs.
- Servir les fichiers statiques avec WhiteNoise.
- Désactiver le mode DEBUG.
- Supporter HTTPS derrière le Load Balancer.
- Récupérer les paramètres sensibles depuis les variables d'environnement.
- Utiliser une clé Django commune à toutes les instances d'un même environnement.
- Appliquer les migrations PostgreSQL de manière contrôlée.

### Publication de l'image Docker dans ECR

Dans le dossier de l'application :

```powershell
docker build -t cvbuilder:1.0.0 .
```

Récupérer l'adresse du registre :

```powershell
$REGISTRY = ($REPOSITORY -split "/")[0]
```

S'authentifier auprès d'ECR :

```powershell
aws ecr get-login-password --region us-east-1 |
  docker login --username AWS --password-stdin $REGISTRY
```

Ajouter le tag ECR :

```powershell
$IMAGE_URI = "${REPOSITORY}:1.0.0"

docker tag cvbuilder:1.0.0 $IMAGE_URI
```

Publier l'image :

```powershell
docker push $IMAGE_URI
```

Utiliser un tag différent pour chaque nouvelle version de l'application. Le dépôt ECR utilise des tags immuables.

### Gestion des secrets Django

Créer un secret dans AWS Secrets Manager pour chaque environnement.

Le secret doit contenir uniquement la valeur brute de DJANGO_SECRET_KEY, conformément au script de démarrage des EC2.

Ne jamais versionner cette valeur.

Récupérer uniquement l'ARN du secret pour la configuration Terraform.

Le mot de passe PostgreSQL est généré et géré par Amazon RDS dans Secrets Manager.

## 8. Déploiement Terraform

### Configuration de l'environnement DEV

Depuis la racine du projet :

```powershell
cd environments/dev
```

Copier le fichier d'exemple :

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```

Compléter les paramètres suivants avec les références réelles :

```hcl
project_name = "cvbuilder"
owner        = "student"
aws_region   = "us-east-1"

instance_type     = "t3.micro"
db_instance_class = "db.t3.micro"

min_size = 2
max_size = 4

instance_profile_name = "LabInstanceProfile"

image      = "ECR_IMAGE_URI"
app_secret = "DJANGO_SECRET_ARN"

enable_https    = true
certificate_arn = "ACM_CERTIFICATE_ARN"
domain_name     = "dev.example.com"
```

Remplacer les valeurs d'exemple avant la planification.

Aucun mot de passe ou secret réel ne doit apparaître dans terraform.tfvars.

DEV et TEST peuvent utiliser enable_https = false uniquement pour une démonstration avec des données fictives. HTTPS est obligatoire pour PROD.

### Initialisation

```powershell
terraform init -input=false `
  -backend-config=backend.hcl.example `
  -backend-config="bucket=$BUCKET"
```

### Vérification

```powershell
terraform fmt -check -recursive
terraform validate
```

### Planification

```powershell
terraform plan -input=false -out=tfplan
terraform show -no-color tfplan > plan.txt
```

Examiner les ressources qui seront créées, modifiées ou supprimées.

### Application

Après validation du plan :

```powershell
terraform apply -input=false tfplan
```

### Récupération des informations

```powershell
terraform output
terraform output -raw url
terraform output -raw alb_dns
terraform output -raw asg_name
```

Si HTTPS est activé, configurer le DNS du domaine vers le Load Balancer.

Tester ensuite l'application :

```powershell
$URL = terraform output -raw url

curl.exe "$URL/health/"
```

## 9. Description des modules Terraform

| Module | Responsabilité |
|---|---|
| network | Création du VPC, des six subnets, de l'IGW, du NAT Gateway et des tables de routage |
| security | Configuration des Security Groups et récupération du profil IAM |
| load-balancer | Création de l'ALB, des listeners HTTP/HTTPS et du Target Group |
| compute | Création du Launch Template, de l'ASG et des politiques de scaling |
| database | Création de RDS PostgreSQL, du DB Subnet Group et du Parameter Group |
| storage | Création du bucket S3 applicatif et de ses mécanismes de sécurité |

Le module compute utilise également un script User Data pour :

1. Installer Docker.
2. Authentifier l'instance auprès d'ECR.
3. Télécharger l'image Docker.
4. Récupérer les secrets depuis Secrets Manager.
5. Configurer les variables d'environnement.
6. Démarrer automatiquement CV Builder.

## 10. Variables principales

| Variable | Type | Valeur par défaut | Description |
|---|---|---|---|
| project_name | string | cvbuilder | Nom du projet |
| aws_region | string | us-east-1 | Région AWS |
| owner | string | student | Responsable du projet |
| vpc_cidr | string | Selon environnement | Plage réseau du VPC |
| instance_type | string | t3.micro | Type EC2 |
| db_instance_class | string | db.t3.micro | Type RDS |
| min_size | number | 2 | Capacité minimale et initiale ASG |
| max_size | number | 4 | Capacité maximale ASG |
| instance_profile_name | string | LabInstanceProfile | Profil IAM EC2 |
| image | string | Obligatoire | URI de l'image ECR |
| app_secret | string | Obligatoire | ARN du secret Django |
| enable_https | bool | true | Activation HTTPS |
| certificate_arn | string | Vide | ARN du certificat ACM |
| domain_name | string | Vide | Domaine de l'application |

Les variables sont définies dans les fichiers variables.tf.

Les paramètres sensibles sont référencés par leurs ARN et non par leurs valeurs.

### Outputs principaux

| Output | Description |
|---|---|
| url | URL publique de l'application |
| alb_dns | Adresse DNS du Load Balancer |
| target_arn | ARN du Target Group |
| asg_name | Nom de l'Auto Scaling Group |
| database_host | Endpoint PostgreSQL |
| media_bucket | Bucket S3 applicatif |
| bucket | Bucket Terraform State, output Bootstrap |
| repository | URL du dépôt ECR, output Bootstrap |

## 11. Environnements DEV, TEST et PROD

| Environnement | Objectif | CIDR |
|---|---|---|
| DEV | Développement et essais rapides | 10.20.0.0/16 |
| TEST | Validation fonctionnelle | 10.21.0.0/16 |
| PROD | Environnement final | 10.22.0.0/16 |

Chaque environnement possède :

- Ses propres variables.
- Son propre VPC.
- Son propre état Terraform.
- Sa propre base de données.
- Son propre bucket applicatif.
- Ses propres secrets Django.
- Ses propres paramètres de déploiement.

### Dimensionnement

Configuration actuelle des variables Terraform :

| Ressource | DEV | TEST | PROD |
|---|---|---|---|
| EC2 | t3.micro | t3.micro | t3.micro |
| Min ASG | 2 | 2 | 2 |
| Max ASG | 4 | 4 | 4 |
| RDS | db.t3.micro | db.t3.micro | db.t3.micro |
| RDS Multi-AZ | Non | Non | Non |
| NAT Gateway | 1 | 1 | 1 |
| ALB | 1 | 1 | 1 |

Dimensionnement cible conseillé pour respecter la différenciation des environnements :

| Capacité | DEV | TEST | PROD |
|---|---|---|---|
| Min ASG | 2 | 2 | 2 |
| Max ASG | 2 | 3 | 4 |

Cette différenciation doit être configurée dans les variables de chaque environnement avant le déploiement final.

La capacité maximale DEV peut être augmentée temporairement pour réaliser les tests Auto Scaling.

Compte tenu du budget AWS Academy, il est recommandé de déployer les environnements successivement.

## 12. Pipeline CI/CD

Le pipeline Terraform est défini dans :

```text
.github/workflows/terraform.yml
```

Il automatise la validation, la planification et le déploiement contrôlé de l'infrastructure.

### Étapes du pipeline

1. Récupération du dépôt Git.
2. Installation de Terraform.
3. Vérification du format du code.
4. Initialisation des modules.
5. Validation du code Terraform.
6. Authentification AWS sécurisée.
7. Initialisation du backend distant.
8. Génération des plans Terraform.
9. Publication des plans consultables.
10. Chiffrement du plan binaire de déploiement.
11. Approbation manuelle selon l'environnement.
12. Application du plan exact approuvé.

### Déclenchement du pipeline

| Événement | Action |
|---|---|
| Pull Request interne autorisée | Validate et Plan DEV, TEST et PROD |
| Pull Request provenant d'un fork | Validate uniquement |
| Pull Request Dependabot | Validate uniquement |
| Workflow manuel sur main sans deploy | Validate et Plan |
| Workflow manuel sur main avec deploy | Plan puis Apply après approbation requise |

Les Pull Requests provenant de sources non fiables ne reçoivent pas les identifiants AWS.

### Configuration des GitHub Environments

Dans GitHub :

Settings > Environments

Créer les environnements suivants :

| Environment | Approbation |
|---|---|
| plan-dev | Required reviewers |
| plan-test | Required reviewers |
| plan-prod | Required reviewers |
| dev | Validation légère |
| test | Approbation obligatoire |
| prod | Approbation obligatoire |

Les environnements de déploiement doivent être limités à la branche main protégée.

Les environnements plan doivent protéger les secrets AWS contre l'exécution de code provenant de Pull Requests non vérifiées.

### GitHub Secrets

Configurer les secrets suivants au niveau des environnements autorisés :

| Secret | Description |
|---|---|
| AWS_ACCESS_KEY_ID | Identifiant AWS temporaire |
| AWS_SECRET_ACCESS_KEY | Clé AWS temporaire |
| AWS_SESSION_TOKEN | Jeton de session Academy |
| PLAN_ENCRYPTION_KEY | Clé de chiffrement du plan Terraform |

La même clé de chiffrement doit être disponible pour les jobs Plan et Apply d'un déploiement donné.

Générer une clé de chiffrement :

```powershell
python -c "import secrets; print(secrets.token_urlsafe(48))"
```

Enregistrer cette valeur uniquement dans GitHub Secrets.

### GitHub Variables

Configurer les variables suivantes :

| Variable | Description |
|---|---|
| STATE_BUCKET | Nom du bucket Terraform State |
| IMAGE_URI | URI de l'image Docker ECR |
| APP_SECRET_ARN | ARN du secret Django |
| CERTIFICATE_ARN | ARN du certificat ACM |
| DOMAIN_NAME | Domaine de l'application |
| ENABLE_HTTPS | Activation HTTPS |

Les jobs Apply doivent également disposer de STATE_BUCKET, des identifiants AWS et de PLAN_ENCRYPTION_KEY.

### Déploiement contrôlé

1. Ouvrir GitHub Actions.
2. Sélectionner Terraform CI-CD.
3. Cliquer sur Run workflow.
4. Sélectionner la branche main.
5. Choisir DEV, TEST ou PROD.
6. Activer deploy pour demander un déploiement.
7. Consulter l'artifact readable-plan.
8. Approuver le job de déploiement si le plan est acceptable.
9. Vérifier le résultat de Terraform Apply.

Le plan binaire approuvé est chiffré avant publication et déchiffré dans le job Apply.

Le workflow applique le plan sauvegardé au lieu de générer un nouveau plan après approbation.

Si le plan devient obsolète, une nouvelle planification et une nouvelle approbation sont nécessaires.

Si les approbations GitHub ne sont pas disponibles avec l'offre utilisée, ne pas autoriser Apply pour TEST et PROD sans mécanisme alternatif de validation indépendante.

### Protection des artifacts

- Restreindre l'accès au dépôt et aux artifacts.
- Ne jamais publier un plan binaire non chiffré.
- Vérifier que le plan texte ne divulgue aucune donnée sensible.
- Ne pas activer les journaux de debug contenant des secrets.
- Renouveler les identifiants AWS Academy après expiration.

Le pipeline de construction et de publication de l'application Docker reste séparé du pipeline Terraform.

## 13. Sécurité

### Sécurité réseau

| Source | Destination | Port |
|---|---|---|
| Internet | Load Balancer | 80/443 |
| SG Load Balancer | SG Application | 8000 |
| SG Application | SG Database | 5432 |

Les instances EC2 et RDS sont placées dans des sous-réseaux privés.

Aucun accès SSH ou RDP public n'est autorisé.

L'administration des instances via AWS Systems Manager peut être utilisée si les permissions Academy, l'agent SSM et la connectivité le permettent.

### Protection des données

- Chiffrement des buckets S3.
- Chiffrement des volumes EBS.
- Chiffrement du stockage RDS.
- TLS obligatoire pour PostgreSQL.
- TLS obligatoire pour S3.
- HTTPS côté utilisateur lorsque configuré.
- Gestion des secrets avec AWS Secrets Manager.
- IMDSv2 obligatoire sur les instances EC2.
- Blocage de l'accès public aux buckets S3.

La communication ALB vers EC2 utilise HTTP sur le réseau privé. Elle n'est pas chiffrée de bout en bout.

Pour une production réelle, il est recommandé de configurer PostgreSQL avec sslmode=verify-full et le certificat CA RDS.

L'application doit également utiliser un compte PostgreSQL non administrateur dédié.

### Gestion IAM

AWS Academy fournit LabRole et LabInstanceProfile.

Le projet réutilise ces ressources au lieu de créer des rôles IAM personnalisés.

Le respect strict du moindre privilège n'est pas garanti avec LabRole et voclabs.

Un exemple de politique IAM applicative est fourni dans :

```text
docs/iam-policy-example.json
```

Cette politique est documentaire et n'est pas appliquée automatiquement.

Consulter docs/security.md pour les limites et les mesures de protection complémentaires.

## 14. Conventions Terraform et Git

### Nommage

Convention cible :

```text
<projet>-<environnement>-<ressource>
```

Exemples :

```text
cvbuilder-dev-vpc
cvbuilder-dev-public-a
cvbuilder-test-app-a
cvbuilder-prod-alb
```

Certaines ressources partagées ou fournies par AWS Academy conservent leurs noms spécifiques.

### Tags obligatoires

```hcl
locals {
  common_tags = {
    Project     = var.project_name
    Environment = local.environment
    Owner       = var.owner
    ManagedBy   = "Terraform"
  }
}
```

Les tags communs sont appliqués via default_tags et propagés aux instances EC2 et aux volumes EBS.

### Variables

Toutes les variables utilisent la convention snake_case.

Les variables doivent être typées, documentées et validées lorsque nécessaire.

### Conventions Git

Chaque commit doit correspondre à une modification cohérente.

Exemples :

```text
feat(network): create VPC and subnets
feat(security): configure security groups
feat(database): add PostgreSQL RDS
feat(compute): configure auto scaling
fix(ci): secure Terraform deployments
docs: update infrastructure documentation
```

Ne jamais versionner :

- Les identifiants AWS.
- Les fichiers .env contenant des secrets.
- Les clés privées.
- Les fichiers terraform.tfstate.
- Les fichiers terraform.tfvars réels.
- Les plans Terraform.
- Les dossiers .terraform.

## 15. Coûts et limites connus

### Ressources susceptibles de générer des coûts

| Ressource | Facturation principale |
|---|---|
| EC2 | Durée d'utilisation |
| EBS | Stockage provisionné |
| NAT Gateway | Durée et volume de données |
| Application Load Balancer | Durée et capacité utilisée |
| RDS PostgreSQL | Instance, stockage et sauvegardes |
| S3 | Stockage, versions et requêtes |
| ECR | Stockage des images |
| Secrets Manager | Secrets et appels API |
| IPv4 publiques | Durée d'utilisation |
| CloudWatch | Métriques et journaux éventuels |
| Transfert réseau | Trafic Internet et inter-AZ |
| DNS et domaine | Selon le fournisseur |

Les tarifs dépendent de la région, du dimensionnement et de la durée d'utilisation.

L'estimation chiffrée doit être réalisée avant le déploiement avec AWS Pricing Calculator :

https://calculator.aws/

### Optimisation des coûts

- Utiliser des instances de petite taille.
- Limiter le nombre d'environnements actifs.
- Détruire TEST après validation.
- Éviter les ressources inutilisées.
- Surveiller le budget AWS Academy.
- Nettoyer les anciennes images et les fichiers inutilisés selon une politique approuvée.

### Limites connues

- Identifiants AWS Academy temporaires.
- Permissions IAM limitées et prédéfinies.
- Moindre privilège strict non garanti.
- NAT Gateway unique.
- RDS Single-AZ.
- Certificat ACM et domaine requis pour HTTPS.
- État Bootstrap initialement local.
- Journalisation centralisée applicative non configurée par défaut.
- Approbations GitHub dépendantes de l'offre utilisée.
- Estimation chiffrée et tests réels encore à réaliser.

Consulter docs/costs.md pour plus d'informations.

## 16. Tests et validation

Après le déploiement, vérifier les éléments suivants :

- Terraform fmt exécuté sans erreur.
- Terraform validate exécuté sans erreur.
- Terraform plan consultable.
- Backend S3 distant opérationnel.
- Verrouillage et versioning actifs.
- Load Balancer accessible.
- Endpoint /health/ fonctionnel.
- Instances EC2 saines dans le Target Group.
- Instances réparties sur deux zones.
- Distribution des requêtes entre les instances.
- Remplacement automatique d'une instance défaillante.
- Auto Scaling opérationnel.
- Base PostgreSQL inaccessible depuis Internet.
- Données partagées entre les instances Django.
- Buckets S3 non publics.
- Approbation obligatoire des déploiements TEST et PROD.
- Absence de secrets dans le dépôt Git.

### Vérifier les cibles du Load Balancer

```powershell
$TARGET_ARN = terraform output -raw target_arn

aws elbv2 describe-target-health `
  --target-group-arn $TARGET_ARN
```

### Vérifier l'Auto Scaling Group

```powershell
$ASG_NAME = terraform output -raw asg_name

aws autoscaling describe-auto-scaling-groups `
  --auto-scaling-group-names $ASG_NAME
```

### Vérifier le backend distant

```powershell
aws s3api get-bucket-versioning --bucket $BUCKET

aws s3api get-bucket-encryption --bucket $BUCKET

aws s3api get-public-access-block --bucket $BUCKET

aws s3api get-bucket-policy --bucket $BUCKET
```

Les résultats des tests et les captures d'écran devront être conservés dans le rapport du projet.

## 17. Destruction de l'infrastructure

La destruction des ressources inutilisées permet de maîtriser les coûts.

Avant toute destruction :

1. Vérifier l'environnement sélectionné.
2. Vérifier le compte AWS utilisé.
3. Sauvegarder les données nécessaires.
4. Vérifier les dépendances et les protections.
5. Supprimer les objets et versions S3 uniquement après autorisation et sauvegarde.

### Destruction de TEST

Depuis la racine du dépôt :

```powershell
cd environments/test
```

Initialiser le backend TEST :

```powershell
terraform init -input=false `
  -backend-config=backend.hcl.example `
  -backend-config="bucket=$BUCKET"
```

Préparer le plan de destruction :

```powershell
terraform plan -destroy -out=destroy.tfplan
```

Examiner le plan :

```powershell
terraform show -no-color destroy.tfplan
```

Après validation :

```powershell
terraform apply destroy.tfplan
```

La commande Terraform destroy peut également être utilisée :

```powershell
terraform destroy
```

Ne pas exécuter les deux méthodes successivement : choisir une seule procédure.

### Précautions

- Ne pas détruire le Bootstrap partagé.
- Ne pas supprimer les états DEV ou PROD.
- Ne pas supprimer les images ECR utilisées.
- Sauvegarder les données PostgreSQL avant destruction.
- RDS utilise actuellement skip_final_snapshot = true.
- Nettoyer séparément les secrets Django créés hors Terraform si ceux-ci ne sont plus utilisés.
- Vérifier qu'aucune ressource payante inutile ne subsiste.

## 18. Dépannage

| Erreur | Cause probable | Solution |
|---|---|---|
| ExpiredToken | Session AWS expirée | Renouveler les trois identifiants AWS |
| InvalidClientTokenId | Identifiants invalides | Vérifier le fichier credentials |
| AccessDenied | Permissions insuffisantes | Vérifier les restrictions IAM Academy |
| iam:PassRole | Profil IAM non autorisé | Vérifier LabRole et LabInstanceProfile |
| NoSuchBucket | Backend absent | Exécuter le Bootstrap |
| Error acquiring state lock | Opération concurrente | Attendre la fin de l'opération active |
| Saved plan is stale | État modifié après planification | Générer et approuver un nouveau plan |
| Unhealthy targets | Application indisponible | Vérifier Docker, Gunicorn et /health/ |
| ECR pull failed | Image absente ou accès refusé | Vérifier le tag et les permissions IAM |
| Database connection failed | Erreur RDS, SG ou TLS | Vérifier le réseau, les secrets et Django |
| Secret not found | ARN incorrect | Vérifier Secrets Manager |
| CertificateNotFound | Certificat ACM invalide | Vérifier le certificat dans us-east-1 |
| BucketNotEmpty | Bucket S3 non vide | Sauvegarder puis nettoyer les objets autorisés |
| Terraform fmt failed | Format incorrect | Exécuter terraform fmt -recursive |
| Pipeline approval pending | Approbation manquante | Vérifier les GitHub Environments |
| Insufficient capacity | Capacité EC2 indisponible | Vérifier les types et zones autorisés |
| Budget exceeded | Budget Academy insuffisant | Arrêter ou détruire les ressources inutilisées |

### Diagnostic général

```powershell
aws sts get-caller-identity
terraform version
terraform validate
terraform state list
terraform output
```

Ne jamais supprimer manuellement un fichier de verrouillage Terraform sans avoir confirmé qu'aucune opération n'est en cours.

Ne pas contourner les restrictions IAM imposées par AWS Academy.

## 19. Documentation complémentaire

- docs/architecture.md : architecture Cloud.
- docs/security.md : sécurité et limitations IAM.
- docs/costs.md : coûts et destruction.
- docs/iam-policy-example.json : exemple de politique IAM.
- modules/*/README.md : documentation des modules.

### Références officielles

- Terraform : https://developer.hashicorp.com/terraform
- AWS : https://docs.aws.amazon.com/
- GitHub Actions : https://docs.github.com/actions
- Django : https://docs.djangoproject.com/
- Docker : https://docs.docker.com/

## 20. Licence

Ce projet est distribué sous licence MIT.

Consulter le fichier LICENSE.

Projet académique réalisé dans le cadre du cours Infrastructure Cloud avec Terraform et CI/CD.
