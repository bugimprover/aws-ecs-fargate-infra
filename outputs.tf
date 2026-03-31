output "alb_endpoint" {
  description = "Public DNS name of the ALB"
  value       = module.alb.alb_dns_name
}

output "db_created_users" {
  value     = module.lambda_db_init.created_users
  sensitive = true
}