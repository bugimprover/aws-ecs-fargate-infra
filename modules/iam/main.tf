resource "aws_iam_role" "ecs_execution" {
  name = "${var.name_prefix}-${var.environment}-ecs-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action = "sts:AssumeRole",
      Effect = "Allow",
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
    }]
  })

  tags = {
    Name = "${var.name_prefix}-${var.environment}-ecs-execution-role"
  }
}

resource "aws_iam_role_policy_attachment" "ecs_execution_policy" {
  role       = aws_iam_role.ecs_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role" "ecs_task_role" {
  name = "${var.name_prefix}-${var.environment}-ecs-task-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action = "sts:AssumeRole",
      Effect = "Allow",
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
    }]
  })

  tags = {
    Name = "${var.name_prefix}-${var.environment}-ecs-task-role"
  }
}

resource "aws_iam_role_policy" "ecs_exec_ssmmessages" {
  name = "${var.name_prefix}-${var.environment}-ecs-exec-ssm-policy"
  role = aws_iam_role.ecs_task_role.id
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "ssmmessages:CreateControlChannel",
          "ssmmessages:CreateDataChannel",
          "ssmmessages:OpenControlChannel",
          "ssmmessages:OpenDataChannel"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy" "custom_task_access" {
  count  = var.create_custom_task_policy ? 1 : 0
  name   = "${var.name_prefix}-${var.environment}-custom-task-policy"
  role   = aws_iam_role.ecs_task_role.name
  policy = var.custom_task_policy_json
}

resource "aws_iam_role_policy" "custom_execution_access" {
  count  = var.create_custom_execution_policy ? 1 : 0
  name   = "${var.name_prefix}-${var.environment}-custom-execution-policy"
  role   = aws_iam_role.ecs_execution.name
  policy = var.custom_execution_policy_json
}
