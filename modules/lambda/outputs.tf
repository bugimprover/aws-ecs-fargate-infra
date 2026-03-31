output "created_users" {
  description = "Generated passwords for non-app users (check CloudWatch or apply output)"
  value       = aws_lambda_invocation.init_users.result  # JSON with created_users
  sensitive   = true
}

output "lambda_sg_id" {
  value = aws_security_group.lambda_sg[0].id
}