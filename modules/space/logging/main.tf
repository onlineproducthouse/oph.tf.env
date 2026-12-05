resource "aws_cloudwatch_log_group" "lg" {
  name              = var.name
  retention_in_days = var.retention_in_days
}
