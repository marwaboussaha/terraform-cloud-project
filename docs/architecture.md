# Architecture
Internet → ALB public (2 AZ) → ASG (2–4 EC2 privées, image Django identique) → RDS PostgreSQL privée Single-AZ. S3 media partagé; ECR images; Secrets Manager; S3 state séparé. NAT unique public pour sorties APP. DB sans route Internet par défaut.
DEV 10.20.0.0/16 : public 10.20.1.0/24 et 10.20.2.0/24; app 10.20.11.0/24 et 10.20.12.0/24; DB 10.20.21.0/24 et 10.20.22.0/24. TEST 10.21/16; PROD 10.22/16. Chaque état séparé. GitHub Actions valide, planifie et déploie sous approbation configurée dans GitHub.
