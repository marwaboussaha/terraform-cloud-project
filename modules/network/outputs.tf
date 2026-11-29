output "vpc_id" {
  value = aws_vpc.this.id
}
output "public_ids" {
  value = [for k in ["public-a", "public-b"] : aws_subnet.this[k].id]
}
output "app_ids" {
  value = [for k in ["app-a", "app-b"] : aws_subnet.this[k].id]
}
output "db_ids" {
  value = [for k in ["db-a", "db-b"] : aws_subnet.this[k].id]
}
