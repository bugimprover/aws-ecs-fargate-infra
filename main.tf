provider "aws" {
  region = var.region
}

data "aws_ssm_parameter" "rds_master_password" {
  arn             = var.rds_master_password_arn
  with_decryption = true
}

data "aws_availability_zones" "available" {
  state = "available"
}

module "vpc" {
  source = "./modules/vpc"

  name_prefix          = var.name_prefix
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  azs                  = slice(data.aws_availability_zones.available.names, 0, 2)
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}

module "alb_sg" {
  source = "./modules/security-group"

  name   = "${var.name_prefix}-${var.environment}-alb-sg"
  vpc_id = module.vpc.vpc_id

  ingress_rules = [
    {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
  # Default egress is already set to allow all outbound traffic
}

module "ecs_sg" {
  source = "./modules/security-group"

  name   = "${var.name_prefix}-${var.environment}-tasks-sg"
  vpc_id = module.vpc.vpc_id
  
  ingress_rules = [
    {
      from_port       = var.container_port
      to_port         = var.container_port
      protocol        = "tcp"
      cidr_blocks     = []
      security_groups = [module.alb_sg.security_group_id]
    }
  ]
  # Default egress is already set to allow all outbound traffic
}

module "iam" {
  source                   = "./modules/iam"
  name_prefix              = var.name_prefix
  environment              = var.environment
  create_custom_task_policy = true
  
  # Add custom policy for execution role
  create_custom_execution_policy = true
  custom_execution_policy_json = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ],
        Effect   = "Allow",
        Resource = "*"
      },
      {
        Action = [
          "ecr:GetAuthorizationToken",
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage"
        ],
        Effect   = "Allow",
        Resource = "*"
      },
      {
        Action = ["ssm:GetParameters","ssm:GetParameter"],
        Effect   = "Allow",
        Resource = [
          var.node_env_arn,
          var.db_host_arn,
          var.db_user_arn,
          var.db_password_arn,
          var.db_name_arn,
          var.db_port_arn,
          var.openai_api_key_arn,
          var.jwt_secret_arn
        ]
      }
    ]
  })

  custom_task_policy_json = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ],
        Effect   = "Allow",
        Resource = [
          "arn:aws:s3:::my-secure-bucket",
          "arn:aws:s3:::my-secure-bucket/*"
        ]
      }
    ]
  })
}

module "ecr" { 
  source = "./modules/ecr"
  ecr_repo_name = var.ecr_repo_name
  image_tag_mutability = var.image_tag_mutability
  scan_on_push = true
}

module "ecs" {
  source      = "./modules/ecs"
  name_prefix = var.name_prefix
  environment = var.environment

  enable_container_insights = true

  capacity_providers = ["FARGATE", "FARGATE_SPOT"]

  default_capacity_provider_strategy = [
    {
      capacity_provider = "FARGATE"
      weight            = 1
      base              = 1
    }
  ]
}

module "ecs_task_definition" {
  source             = "./modules/task-definition"

  family             = var.container_name
  cpu                = var.cpu
  memory             = var.memory
  container_name     = var.container_name
  image              = var.container_image
  ecr_repository     = module.ecr.repository_url
  tag                = var.container_image_default_tag
  container_port     = var.container_port
  region             = var.region
  launch_type        = var.launch_type

  ##ENV variables
  db_password_arn = var.db_password_arn
  db_port_arn = var.db_port_arn
  jwt_secret_arn = var.jwt_secret_arn
  node_env_arn = var.node_env_arn
  db_host_arn = var.db_host_arn
  db_name_arn = var.db_name_arn
  db_user_arn = var.db_user_arn
  openai_api_key_arn = var.openai_api_key_arn

  execution_role_arn = module.iam.ecs_execution_role_arn
  task_role_arn      = module.iam.ecs_task_role_arn
}

module "ecs_service" {
  source                        = "./modules/ecs_service"

  name_prefix                   = var.name_prefix
  cluster_id                    = module.ecs.cluster_id
  task_definition_arn           = module.ecs_task_definition.task_definition_arn
  desired_count                 = var.desired_count
  launch_type                   = var.launch_type
  target_group_arn              = module.alb.target_group_arn
  container_name                = var.container_name
  container_port                = var.container_port

  enable_execute_command        = var.enable_execute_command
  force_new_deployment              = true
  health_check_grace_period_seconds = 60

  private_subnet_ids            = module.vpc.private_subnet_ids
  security_group_ids            = [module.ecs_sg.security_group_id]
  environment                   = var.environment
}


module "alb" {
  source = "./modules/alb"

  name_prefix         = "${var.name_prefix}-${var.environment}-ecs"
  vpc_id              = module.vpc.vpc_id
  public_subnet_ids   = module.vpc.public_subnet_ids
  security_group_ids  = [module.alb_sg.security_group_id]
  target_port         = var.container_port
  environment         = var.environment
  enable_https        = var.enable_https
  acm_certificate_arn = var.acm_certificate_arn
}

module "rds_postgres" {
  source = "./modules/rds-postgres"

  name_prefix                    = var.name_prefix
  environment                    = var.environment
  vpc_id                         = module.vpc.vpc_id
  public_subnet_ids              = module.vpc.public_subnet_ids
  rds_allowed_cidrs              = var.rds_allowed_cidrs
  lambda_sg_id                   = module.lambda_db_init.lambda_sg_id
  ecs_tasks_security_group_ids   = [module.ecs_sg.security_group_id]

  database_name                  = var.rds_db_name
  master_username                = var.rds_admin_user
  master_password                = data.aws_ssm_parameter.rds_master_password.value

  instance_class                 = var.instance_class
  multi_az                       = var.environment == "prod"
  backup_retention_period        = var.environment == "prod" ? 30 : var.backup_retention_period

}

module "lambda_db_init" {
  source = "./modules/lambda"

  name_prefix             = var.name_prefix
  environment             = var.environment
  vpc_id                  = module.vpc.vpc_id

  subnet_ids              = module.vpc.private_subnet_ids

  db_instance_id          = module.rds_postgres.rds_arn
  db_host                 = module.rds_postgres.rds_address
  db_name                 = var.rds_db_name
  master_ssm_user_arn     = var.db_user_arn
  master_ssm_pass_arn     = var.db_password_arn
  app_user_ssm_pass_arn   = var.app_user_ssm_arn
  db_users                = var.db_users
}