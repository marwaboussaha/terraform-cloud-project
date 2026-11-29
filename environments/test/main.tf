locals {
  environment = "test"
  name        = "${var.project_name}-${local.environment}"
  common_tags = { Project = var.project_name, Environment = local.environment, Owner = var.owner, ManagedBy = "Terraform" }
}
provider "aws" {
  region = var.aws_region
  default_tags {
    tags = local.common_tags
  }
}
data "aws_caller_identity" "this" {}
module "network" {
  source = "../../modules/network"
  name   = local.name
  cidr   = var.vpc_cidr
  azs    = ["us-east-1a", "us-east-1b"]
}
module "security" {
  source                = "../../modules/security"
  enable_https          = var.enable_https
  instance_profile_name = var.instance_profile_name
  name                  = local.name
  vpc_id                = module.network.vpc_id
}
module "database" {
  source            = "../../modules/database"
  name              = local.name
  subnets           = module.network.db_ids
  sg                = module.security.db_sg
  db_instance_class = var.db_instance_class
}
module "storage" {
  source = "../../modules/storage"
  name   = "${local.name}-media-${data.aws_caller_identity.this.account_id}"
}
module "alb" {
  source          = "../../modules/load-balancer"
  enable_https    = var.enable_https
  certificate_arn = var.certificate_arn
  domain_name     = var.domain_name
  name            = local.name
  subnets         = module.network.public_ids
  sg              = module.security.alb_sg
  vpc_id          = module.network.vpc_id
}
module "compute" {
  source        = "../../modules/compute"
  common_tags   = local.common_tags
  enable_https  = var.enable_https
  domain_name   = var.domain_name
  name          = local.name
  subnets       = module.network.app_ids
  sg            = module.security.app_sg
  profile       = module.security.profile
  target_arn    = module.alb.target_arn
  instance_type = var.instance_type
  min_size      = var.min_size
  max_size      = var.max_size
  image         = var.image
  region        = var.aws_region
  db_host       = module.database.host
  db_secret     = module.database.secret_arn
  app_secret    = var.app_secret
  bucket        = module.storage.bucket
  alb_dns       = module.alb.dns
  depends_on    = [module.network, module.storage, module.alb, module.security]
}
