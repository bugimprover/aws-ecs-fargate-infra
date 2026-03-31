data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/package/db_init.py"
  output_path = "${path.module}/db_init.zip"
}

resource "aws_iam_role" "lambda_exec" {
  name = "${var.name_prefix}-${var.environment}-lambda-exec"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "lambda_policy" {
  role = aws_iam_role.lambda_exec.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect   = "Allow"
        Action   = ["ssm:GetParameter", "ssm:GetParameters"]
        Resource = [var.master_ssm_user_arn, var.master_ssm_pass_arn, var.app_user_ssm_pass_arn]
      },
      {
        Effect   = "Allow"
        Action   = ["ec2:CreateNetworkInterface", "ec2:DescribeNetworkInterfaces", "ec2:DeleteNetworkInterface"]
        Resource = "*"
      } 
    ]
  })
}

resource "aws_lambda_function" "db_init" {
  filename      = data.archive_file.lambda_zip.output_path
  function_name = "${var.name_prefix}-${var.environment}-db-init"
  role          = aws_iam_role.lambda_exec.arn
  handler       = "db_init.handler"
  runtime       = "python3.12"
  timeout       = 120
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  layers = [
    "arn:aws:lambda:eu-north-1:770693421928:layer:Klayers-p312-psycopg2-binary:2"
  ]

  environment {
    variables = {
      DB_HOST               = var.db_host
      DB_NAME               = var.db_name
      MASTER_SSM_USER_ARN   = var.master_ssm_user_arn
      MASTER_SSM_PASS_ARN   = var.master_ssm_pass_arn
      APP_USER_SSM_PASS_ARN = var.app_user_ssm_pass_arn
      DB_USERS              = jsonencode(var.db_users)
    }
  }

  vpc_config {
    subnet_ids         = var.subnet_ids
    security_group_ids = [aws_security_group.lambda_sg[0].id]
  }

  depends_on = [var.db_instance_id]  # RDS
}

resource "aws_security_group" "lambda_sg" {
  count  = 1
  name   = "${var.name_prefix}-${var.environment}-lambda-sg"
  vpc_id = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.name_prefix}-${var.environment}-lambda-sg"
  }
}

resource "aws_lambda_invocation" "init_users" {
  function_name = aws_lambda_function.db_init.function_name
  input         = jsonencode({})  # No extra payload needed

  triggers = {
    users_hash = sha256(jsonencode(var.db_users))
    #force_rerun    = "2025-02-09-v2"
  }

  depends_on = [aws_lambda_function.db_init]
}