output "asg_name" {
  value = length(aws_autoscaling_group.asg) > 0 ? aws_autoscaling_group.asg[0].name : ""
}

output "ecs_cluster" {
  value = {
    id   = aws_ecs_cluster.cluster.id
    name = aws_ecs_cluster.cluster.name

    # role_arn = {
    #   task = aws_iam_role.role.arn
    #   exec = aws_iam_role.role.arn
    #   svc  = aws_iam_role.role.arn
    # }
  }
}
