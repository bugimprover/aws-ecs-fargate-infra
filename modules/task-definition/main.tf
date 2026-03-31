resource "aws_ecs_task_definition" "this" {
  family                   = var.family
  requires_compatibilities = [var.launch_type]
  cpu                      = var.cpu
  memory                   = var.memory
  network_mode             = "awsvpc"
  execution_role_arn       = var.execution_role_arn
  task_role_arn            = var.task_role_arn

  container_definitions = jsonencode([
    {
      name      = var.container_name
      image     = "${var.ecr_repository}:${var.tag}"
      cpu       = var.cpu
      memory    = var.memory
      secrets = [
        {
            name     = "NODE_ENV"
            valueFrom = var.node_env_arn
        },
        {
            name     = "DB_HOST"
            valueFrom = var.db_host_arn
        },
        {
            name     = "DB_USER"
            valueFrom = var.db_user_arn
        },
        {
            name     = "DB_PASSWORD"
            valueFrom = var.db_password_arn
        },
        {
            name     = "DB_NAME"
            valueFrom = var.db_name_arn
        },
        {
            name     = "DB_PORT"
            valueFrom = var.db_port_arn
        },
        {
            name     = "OPENAI_API_KEY"
            valueFrom = var.openai_api_key_arn
        },
        {
            name     = "JWT_SECRET"
            valueFrom = var.jwt_secret_arn
        }
      ]
      essential = true
      portMappings = [
        {
          containerPort = var.container_port
          hostPort      = var.container_port
          protocol      = "tcp"
        }
      ],
      lifecycle = { 
        create_before_destroy = true 
      },
      healthCheck = {
         command     = ["CMD-SHELL", "wget --no-verbose --tries=1 --spider http://localhost:${var.container_port}/healthy || exit 1"]
         interval    = 30
         timeout     = 5
         retries     = 3
         startPeriod = 60
      },
      logConfiguration = {
        logDriver = "awslogs",
        options = {
          awslogs-group         = "/ecs/${var.family}"
          awslogs-region        = var.region
          awslogs-stream-prefix = "ecs"
        }
      }
    }
  ])
}

resource "aws_cloudwatch_log_group" "this" {
  name              = "/ecs/${var.family}"
  retention_in_days = 30
}
