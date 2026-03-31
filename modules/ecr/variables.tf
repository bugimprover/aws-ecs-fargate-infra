variable "ecr_repo_name" {
  description = "Name of the ECR Repo"
  type        = string
}

variable "image_tag_mutability" {
  description = "Mutable or Immutable imeges tags"
  type        = string
}

variable "encryption_type" {
  description = "Type of encriptions AES/KMS"
  type        = string
  default     = "AES256"
}

variable "scan_on_push" {
  description = "Scan before uploading to repo"
  type        = bool
  default     = "true"
}

variable "tags" {
    description = "Tags for repository"
    type = map(string)
    default = {}
}
