resource "aws_db_instance" "this" {
  identifier              = "${var.name_prefix}-${var.environment}-db"
  engine                  = "postgres"
  engine_version          = "18.1"
  instance_class          = var.instance_class
  allocated_storage       = var.allocated_storage
  max_allocated_storage   = var.max_allocated_storage
  storage_type            = "gp3"
  storage_encrypted       = true

  db_name  = var.database_name
  username = var.master_username
  password = var.master_password

  vpc_security_group_ids = [aws_security_group.rds.id]
  db_subnet_group_name   = aws_db_subnet_group.this.name
  multi_az               = var.multi_az
  publicly_accessible    = true

  backup_retention_period = var.backup_retention_period
  backup_window           = "03:00-04:00"
  maintenance_window      = "sun:04:00-sun:05:00"

  skip_final_snapshot       = var.environment == "dev"
  final_snapshot_identifier = "${var.name_prefix}-${var.environment}-final-snapshot"

  performance_insights_enabled    = true
  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]
  deletion_protection             = var.environment != "dev"
  
  # Uncomment this if you want to disable SSL for dev environment. Not recommended for production.
  # parameter_group_name = aws_db_parameter_group.no_ssl.name
  apply_immediately    = true

  tags = {
    Name        = "${var.name_prefix}-${var.environment}-postgres"
    Environment = var.environment
  }
}

resource "aws_security_group" "rds" {
  name        = "${var.name_prefix}-${var.environment}-rds-sg"
  vpc_id      = var.vpc_id
  tags        = { Name = "${var.name_prefix}-${var.environment}-rds-sg" }

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = var.ecs_tasks_security_group_ids
  }

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = var.lambda_sg_id != "" ? [var.lambda_sg_id] : []
  }

  # for public access from allowed IPs
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = var.rds_allowed_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.name_prefix}-${var.environment}"
  subnet_ids = var.public_subnet_ids
  tags       = { Name = "${var.name_prefix}-${var.environment}-db-subnet-group" }
}

resource "random_password" "this" { 
  count = var.master_password == "" ? 1 : 0
  length = 20
  special = false 
}

# Uncomment this if you want to disable SSL for dev environment. Not recommended for production.
# resource "aws_db_parameter_group" "no_ssl" {
#   name        = "${var.name_prefix}-${var.environment}-no-ssl"
#   family      = "postgres18"
#   description = "Force SSL off for dev"

#   parameter {
#     name         = "rds.force_ssl"
#     value        = "0"
#     apply_method = "pending-reboot"
#   }
# }
