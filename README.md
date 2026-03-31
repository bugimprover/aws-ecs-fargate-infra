# aws-ecs-fargate-infra

Terraform infrastructure for deploying a containerized backend application on AWS.

Originally built as a real production project, adapted for portfolio purposes with sensitive details removed.

## Stack

- **ECS Fargate** — containerized workloads
- **ECR** — container image registry
- **RDS PostgreSQL** — managed database
- **ALB** — application load balancer with optional HTTPS
- **VPC** — custom network with public/private subnets, NAT Gateway
- **SSM Parameter Store** — secrets management
- **Lambda** — database initialization on deploy
- **IAM** — least privilege roles for ECS execution and task

## Structure
```
├── environments/
│   ├── dev/          # Backend config only — symlinked to root modules and tf files
│   └── prod/         # Backend config only — symlinked to root modules and tf files
├── modules/
│   ├── alb/
│   ├── ecr/
│   ├── ecs/
│   ├── ecs_service/
│   ├── iam/
│   ├── lambda/
│   ├── rds-postgres/
│   ├── security-group/
│   ├── task-definition/
│   └── vpc/
├── main.tf
├── variables.tf
└── outputs.tf
```

## Usage
```bash
terraform init --backend-config=environments/dev/backend.tf
terraform plan -var-file=environments/dev/dev.tfvars
terraform apply -var-file=environments/dev/dev.tfvars
```

## Notes

- Two environments: `dev` and `prod`, each with its own backend and tfvars — example tfvars coming soon
- `environments/dev` and `environments/prod` contain only backend and tfvars configs — all other files are symlinked from the root
- Prod state uses DynamoDB for locking — table must be created manually before first apply
- This project is a work in progress and will be updated over time

## Requirements

- Terraform >= 1.6
- AWS provider ~> 5.70
