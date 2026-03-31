variable "name_prefix" {}
variable "vpc_id" {}
variable "public_subnet_ids" {}
variable "security_group_ids" {}
variable "target_port" {}
variable "enable_https" {}
variable "acm_certificate_arn" {}
variable "environment" {
  default = "dev"
}
