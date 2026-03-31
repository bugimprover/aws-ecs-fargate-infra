terraform {
  backend "s3" {
    bucket         = "myapp-dev-tfstate"  # S3 bucket to store the Terraform state file
    key            = "terraform.tfstate"   # Path (key) to the state file within the bucket
    region         = "eu-north-1"               # AWS region where the bucket and DynamoDB table exist
    encrypt        = true                      # Encrypt the state file at rest using S3 server-side encryption
  }
}

