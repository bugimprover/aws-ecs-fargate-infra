resource "aws_ecs_service" "this" {
  name            = "${var.name_prefix}-${var.environment}-service"
  cluster         = var.cluster_id
  task_definition = var.task_definition_arn
  launch_type     = var.launch_type
  enable_execute_command            = var.enable_execute_command
  desired_count                      = var.desired_count
  force_new_deployment             = var.force_new_deployment
  health_check_grace_period_seconds = var.health_check_grace_period_seconds

  network_configuration {
    subnets         = var.private_subnet_ids
    security_groups = var.security_group_ids
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = var.container_name
    container_port   = var.container_port
  }

  deployment_controller {
    type = "ECS"
  }

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  lifecycle { 
    create_before_destroy = true
    
    ignore_changes = [
      task_definition
    ]
  }

  tags = {
    Name        = "${var.name_prefix}-${var.environment}-service"
    Environment = var.environment
  }
}