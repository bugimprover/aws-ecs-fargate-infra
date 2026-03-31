variable "name_prefix" {
  description = "Name prefix of the project"
  type        = string
  default     = "myapp"
}

variable "ecr_repo_name" {
  description = "Name of the ECR Repo"
  type        = string
  default     = "myapp"
}

variable "instance_class" {
  description = " RDS instance class for prod db.m5.large for dev db.t4g.medium"
  type = string
  default = "db.t4g.medium"
}

variable "container_name" {
  description = "Name of the container"
  type        = string
  default     = "myapp"
}

variable "container_image" {
  description = "Docker image to deploy"
  type        = string
  default     = "myapp"
}

variable "container_image_default_tag" {
  description = "Tag of the Docker image to deploy"
  type        = string
  default     = "dev-01bd41f-yj2lq3"
}

variable "enable_https" {
  description = "Turn on HTTPS listener on ALB"
  type        = bool
  default     = false
}

variable "acm_certificate_arn" {
  description = "ARN certificate from ACM for HTTPS (only if enable_https = true)"
  type        = string
  default     = ""
}

variable "container_port" {
  description = "Port the container listens on"
  type        = number
  default     = 5000
}

variable "desired_count" {
  description = "Number of ECS tasks to run"
  type        = number
  default     = 1
}

variable "backup_retention_period" {
  description = "Number of the DB backups"
  type        = number
  default     = 1
}

variable "launch_type" {
  description = "ECS launch type (e.g. Fargate)"
  type        = string
  default     = "FARGATE"
}

variable "cpu" {
  description = "CPU units for the ECS task"
  type        = number
  default     = 256
}

variable "memory" {
  description = "Memory (in MiB) for the ECS task"
  type        = number
  default     = 512
}

variable "region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "eu-north-1"
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = ""
}

variable "vpc_cidr" {
  type = string
}

variable "public_subnet_cidrs" {
  type = list(string)
}

variable "private_subnet_cidrs" {
  type = list(string)
}

variable "rds_db_name" {
  description = "DB name"
  type        = string
  default     = "myapp"
}

variable "rds_admin_user" {
  description = "Master user name"
  type        = string
}

variable "rds_allowed_cidrs" {
  description = "List of CIDR blocks allowed to access RDS from outside"
  type        = list(string)
  default     = []
}

variable "image_tag_mutability" {
  description = "Mutable or Immutable imeges tags"
  type        = string
  default     = "IMMUTABLE"
}

variable "node_env_arn" {
  type        = string
  description = "ARN parameter for NODE_ENV"
}
variable "db_host_arn" {
  type        = string
  description = "ARN parameter for DB_HOST"
}
variable "db_user_arn" {
  type        = string
  description = "ARN parameter for DB_USER"
}
variable "db_password_arn" {
  type        = string
  description = "ARN parameter for DB_PASSWORD"
}
variable "db_name_arn" {
  type        = string
  description = "ARN parameter for DB_NAME"
}
variable "db_port_arn" {
  type        = string
  description = "ARN parameter for DB_PORT"
}
variable "openai_api_key_arn" {
  type        = string
  description = "ARN parameter for OPENAI_API_KEY"
}
variable "jwt_secret_arn" {
  type        = string
  description = "ARN parameter for JWT_SECRET"
}
variable "rds_master_password_arn" {
  description = "DB master password ARN"
  type        = string
}

variable "enable_execute_command" {
  description = "Enables login into container"
  type        = bool
}

variable "db_users" {
  description = "List of DB users to create (e.g., user1, user2, etc)"
  type        = list(string)
  default     = [""]
}

variable "app_user_ssm_arn" {
  description = "SSM ARN for app_user password (only for app_user)"
  type        = string
  default     = ""  # Set in dev.tfvars
}