output "rds_endpoint" {
  description = "Endpoint for connections"
  value       = aws_db_instance.this.endpoint
}

output "rds_address" {
  value = aws_db_instance.this.address
}

output "rds_port" {
  value = aws_db_instance.this.port
}

output "rds_arn" {
  value = aws_db_instance.this.arn
}