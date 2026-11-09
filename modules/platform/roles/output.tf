output "roles" {
  value = {
    for _, v in local.roles : v.name => {
      arn         = aws_iam_role.role[v.name].arn
      profile_arn = v.name != "instance" ? null : aws_iam_instance_profile.profile[v.name].arn
    }
  }
}
