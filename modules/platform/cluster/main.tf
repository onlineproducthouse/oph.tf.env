resource "aws_ecs_cluster" "cluster" {
  name = var.name
  setting {
    name  = "containerInsights"
    value = "disabled"
  }
}

resource "aws_launch_template" "lt" {
  count       = var.compute.enable ? 1 : 0
  name_prefix = var.name

  image_id               = var.compute.image_id
  instance_type          = var.compute.instance_type
  vpc_security_group_ids = var.security_group_ids

  iam_instance_profile {
    arn = var.iam_instance_profile_arn
  }

  user_data = base64encode(templatefile("${path.module}/content/user_data.sh", {
    ecs_cluster_name = aws_ecs_cluster.cluster.name
    ecs_log_driver   = "[\"awslogs\"]"
  }))
}

resource "aws_autoscaling_group" "asg" {
  count = length(aws_launch_template.lt)

  name = var.name

  vpc_zone_identifier       = var.asg.subnet_ids
  health_check_type         = var.svc_disc_arch == "alb" ? "ELB" : null
  health_check_grace_period = var.svc_disc_arch == "alb" ? 500 : null
  min_size                  = var.asg.min
  max_size                  = var.asg.max
  desired_capacity          = var.asg.desired

  launch_template {
    id      = element(aws_launch_template.lt.*.id, count.index)
    version = "$Latest"
  }

  lifecycle {
    create_before_destroy = false
    ignore_changes        = [tag]
  }
}

resource "aws_ecs_capacity_provider" "ecs_cap_provider" {
  count = length(aws_autoscaling_group.asg)
  name  = element(aws_autoscaling_group.asg.*.name, count.index)

  auto_scaling_group_provider {
    auto_scaling_group_arn         = element(aws_autoscaling_group.asg.*.arn, count.index)
    managed_termination_protection = var.svc_disc_arch == "alb" ? "DISABLED" : "ENABLED"

    managed_scaling {
      maximum_scaling_step_size = 1
      minimum_scaling_step_size = 1
      status                    = "ENABLED"
      target_capacity           = 100
    }
  }
}

resource "aws_ecs_cluster_capacity_providers" "cluster_cap_provider" {
  count = length(aws_autoscaling_group.asg)

  cluster_name       = aws_ecs_cluster.cluster.name
  capacity_providers = [element(aws_autoscaling_group.asg.*.name, count.index)]

  default_capacity_provider_strategy {
    base              = 1
    weight            = 100
    capacity_provider = element(aws_autoscaling_group.asg.*.name, count.index)
  }
}

resource "aws_autoscaling_attachment" "api" {
  count = var.svc_disc_arch == "alb" && length(aws_autoscaling_group.asg) > 0 ? length(var.alb_target_groups) : 0

  autoscaling_group_name = aws_autoscaling_group.asg[0].name
  lb_target_group_arn    = var.alb_target_groups[count.index]
}
