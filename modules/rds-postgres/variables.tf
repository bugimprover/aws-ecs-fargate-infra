variable "name_prefix" {
    type = string 
}

variable "environment" {
    type = string 
}

variable "vpc_id" {
    type = string 
}

# variable "private_subnet_ids" {
#     type = list(string) 
# }

variable "public_subnet_ids" {
    type = list(string) 
}

variable "ecs_tasks_security_group_ids" {
    type = list(string) 
}

variable "instance_class" {
    description = "Eg db.t4g.medium/db.t4g.micro(for \"free tier\") or db.m5.large"
    type        = string
    default     = "db.t4g.micro"
}

variable "allocated_storage" {
    type = number 
    default = 20 
}

variable "max_allocated_storage" {
    type = number 
    default = 100 
}

variable "database_name" {
    type = string 
}

variable "master_username" {
    type = string 
    default = "postgres" 
}

variable "master_password" {
    type      = string
    sensitive = true
}

variable "multi_az" {
    type = bool 
    default = false 
}

variable "backup_retention_period" {
    type = number
    default = 1
}

variable "rds_allowed_cidrs" {
  description = "List of CIDR blocks allowed to access RDS from outside"
  type        = list(string)
}

variable "lambda_sg_id" {
  description = "Security Group ID Lambda для inbound"
  type        = string
  default     = ""
}