variable "family" {
  description = "The name of the task definition family"
  type        = string
}

variable "cpu" {
  description = "The number of CPU units used by the task"
  type        = number
}

variable "memory" {
  description = "The amount of memory (in MiB) used by the task"
  type        = number
}

variable "container_name" {
  description = "The name of the container within the task"
  type        = string
}

variable "tag" {
  description = "Tag of the Docker image to deploy"
  type        = string
}

variable "container_port" {
  description = "The port on the container to expose"
  type        = number
}

variable "execution_role_arn" {
  description = "The ARN of the IAM role that grants permissions for ECS to pull images and publish logs"
  type        = string
}

variable "task_role_arn" {
  description = "The ARN of the IAM role that the container can assume to interact with AWS services"
  type        = string
}

variable "region" {
  description = "AWS region where the ECS service is deployed (used for logs)"
  type        = string
}

variable "launch_type" {
  description = "ECS launch type (e.g. Fargate)"
  type        = string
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