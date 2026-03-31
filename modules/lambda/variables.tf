variable "name_prefix" { type = string }
variable "environment" { type = string }
variable "vpc_id" { type = string }
variable "db_instance_id" { type = string }  # RDS resource ID
variable "db_host" { type = string }  # RDS address
variable "db_name" { type = string }
variable "master_ssm_user_arn" { type = string }
variable "master_ssm_pass_arn" { type = string }
variable "app_user_ssm_pass_arn" { type = string }
variable "db_users" { type = list(string) }

variable "lambda_sg_id" {
  description = "Security Group ID Lambda"
  type        = string
  default     = "" 
}
variable "subnet_ids" {
  description = "Subnet IDs для Lambda VPC (public for dev, private for prod)"
  type        = list(string)
  default     = []
}