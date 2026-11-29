output "bucket" { value = aws_s3_bucket.state.bucket }
output "repository" { value = aws_ecr_repository.app.repository_url }
