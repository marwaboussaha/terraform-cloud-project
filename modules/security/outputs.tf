output "alb_sg" {
  value = aws_security_group.this["alb"].id
}
output "app_sg" {
  value = aws_security_group.this["app"].id
}
output "db_sg" {
  value = aws_security_group.this["db"].id
}
output "profile" {
  value = data.aws_iam_instance_profile.lab.name
}
