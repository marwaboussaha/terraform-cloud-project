output "url" { value = var.enable_https ? "https://${var.domain_name}" : "http://${module.alb.dns}" }
output "target_arn" { value = module.alb.target_arn }
output "asg_name" { value = module.compute.asg_name }
output "alb_dns" { value = module.alb.dns }
output "database_host" { value = module.database.host }
output "media_bucket" { value = module.storage.bucket }
