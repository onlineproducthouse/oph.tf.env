resource "aws_iam_role" "role" {
  for_each = {
    for _, v in local.roles : v.name => v
  }

  name                  = "${var.name}-${each.key}"
  path                  = "/system/"
  permissions_boundary  = ""
  force_detach_policies = true
  assume_role_policy    = each.value.assume_role_policy
}

resource "aws_iam_instance_profile" "profile" {
  for_each = {
    for _, v in local.roles : v.name => null if v.name == "instance"
  }

  name = "${aws_iam_role.role[each.key].name}-ecs"
  path = "/system/"
  role = aws_iam_role.role[each.key].name
}

resource "aws_iam_policy" "policy" {
  for_each = {
    for _, v in local.roles : v.name => v
  }

  name        = "${var.name}-${each.key}"
  policy      = each.value.policy
  path        = "/system/"
  description = "${var.name} policy for launch template"
}

resource "aws_iam_role_policy_attachment" "policy_att" {
  for_each = {
    for _, v in local.roles : v.name => null
  }

  role       = aws_iam_role.role[each.key].name
  policy_arn = aws_iam_policy.policy[each.key].arn
}

resource "aws_iam_role_policy_attachment" "ec2_policy_att" {
  for_each = {
    for _, v in local.roles : v.name => null if v.name == "instance"
  }

  role       = aws_iam_role.role[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEC2ContainerServiceforEC2Role"
}

locals {
  roles = [
    {
      name = "instance"

      policy = jsonencode({
        Version : "2012-10-17",
        Statement : [
          {
            Effect   = "Allow",
            Resource = "*",
            Action = [
              "elasticloadbalancing:*",
              # "elasticloadbalancing:AddListenerCertificates",
              # "elasticloadbalancing:AddTags",
              # "elasticloadbalancing:CreateListener",
              # "elasticloadbalancing:CreateLoadBalancer",
              # "elasticloadbalancing:CreateRule",
              # "elasticloadbalancing:CreateTargetGroup",
              # "elasticloadbalancing:DeleteListener",
              # "elasticloadbalancing:DeleteLoadBalancer",
              # "elasticloadbalancing:DeleteRule",
              # "elasticloadbalancing:DeleteTargetGroup",
              # "elasticloadbalancing:DeregisterTargets",
              # "elasticloadbalancing:Describe*",
              # "elasticloadbalancing:ModifyListener",
              # "elasticloadbalancing:ModifyLoadBalancerAttributes",
              # "elasticloadbalancing:ModifyRule",
              # "elasticloadbalancing:ModifyTargetGroup",
              # "elasticloadbalancing:ModifyTargetGroupAttributes",
              # "elasticloadbalancing:RegisterTargets",
              # "elasticloadbalancing:RemoveListenerCertificates",
              # "elasticloadbalancing:RemoveTags",
              # "elasticloadbalancing:SetIpAddressType",
              # "elasticloadbalancing:SetRulePriorities",
              # "elasticloadbalancing:SetSecurityGroups",
              # "elasticloadbalancing:SetSubnets",
              # "elasticloadbalancing:SetWebAcl",

              "s3:*",
              # "s3:DeleteObject",
              # "s3:DeleteObjectTagging",
              # "s3:DeleteObjectVersion",
              # "s3:Describe*",
              # "s3:GetObject",
              # "s3:GetObjectAttributes",
              # "s3:GetObjectTagging",
              # "s3:GetObjectVersion",
              # "s3:GetObjectVersionAttributes",
              # "s3:GetObjectVersionTagging",
              # "s3:ListAllMyBuckets",
              # "s3:ListBucket",
              # "s3:ListBucketVersions",
              # "s3:ListTagsForResource",
              # "s3:PutObject",
              # "s3:PutObjectTagging",
              # "s3:PutObjectVersionTagging",
              # "s3:TagResource",
              # "s3:UntagResource",

              "ecr:*",
              # "ecr:BatchGetImage",
              # "ecr:Describe*",
              # "ecr:Get*",
              # "ecr:List*",

              "ec2:*",
              # "ec2:AssociateAddress",
              # "ec2:AssociateIamInstanceProfile",
              # "ec2:AssociateNatGatewayAddress",
              # "ec2:AttachNetworkInterface",
              # "ec2:AuthorizeSecurityGroupEgress",
              # "ec2:AuthorizeSecurityGroupIngress",
              # "ec2:CreateCapacityReservation",
              # "ec2:Describe*",
              # "ec2:DetachNetworkInterface",
              # "ec2:DisassociateAddress",
              # "ec2:DisassociateIamInstanceProfile",
              # "ec2:DisassociateNatGatewayAddress",
              # "ec2:Get*",
              # "ec2:List*",
              # "ec2:ReleaseAddress",
              # "ec2:RevokeSecurityGroupEgress",
              # "ec2:RevokeSecurityGroupIngress",

              "ecs:*",
              # "ecs:DeregisterContainerInstance",
              # "ecs:DeregisterTaskDefinition",
              # "ecs:Describe*",
              # "ecs:List*",
              # "ecs:PutClusterCapacityProviders",
              # "ecs:RegisterContainerInstance",
              # "ecs:RegisterTaskDefinition",
              # "ecs:RunTask",
              # "ecs:StartTask",
              # "ecs:StopTask",
              # "ecs:TagResource",
              # "ecs:UntagResource",

              "iam:*",
              # "iam:AddRoleToInstanceProfile",
              # "iam:AttachRolePolicy",
              # "iam:DetachRolePolicy",
              # "iam:Get*",
              # "iam:List*",
              # "iam:PassRole",
              # "iam:TagInstanceProfile",
              # "iam:TagPolicy",
              # "iam:TagRole",
              # "iam:Untag*",

              "ssm:*",
              # "ssm:Describe*",
              # "ssm:Get*",
              # "ssm:List*",

              "autoscaling:*",
              # "autoscaling:CreateOrUpdateTags",
              # "autoscaling:Describe*",

              "logs:*",
              # "logs:CreateDelivery",
              # "logs:CreateLogDelivery",
              # "logs:CreateLogGroup",
              # "logs:CreateLogStream",
              # "logs:Describe*",
              # "logs:Get*",
              # "logs:List*",
              # "logs:Tag*",
              # "logs:Untag*",
              # "logs:Put*",
            ],
          }
        ]
      })

      assume_role_policy = jsonencode({
        Version : "2012-10-17",
        Statement : [
          {
            Sid : "OPHEC2AssumedRole",
            Action : "sts:AssumeRole",
            Effect : "Allow",
            Principal : {
              Service : "ec2.amazonaws.com"
            }
          },
          {
            Sid : "OPHECSTASKAssumedRole",
            Action : "sts:AssumeRole",
            Effect : "Allow",
            Principal : {
              Service : "ecs-tasks.amazonaws.com"
            }
          },
          {
            Sid : "OPHECSAssumedRole",
            Action : "sts:AssumeRole",
            Effect : "Allow",
            Principal : {
              Service : "ecs.amazonaws.com"
            }
          }
        ]
      })
    },
    {
      name = "service"

      policy = jsonencode({
        Version : "2012-10-17",
        Statement : [
          {
            Effect   = "Allow",
            Resource = "*",
            Action = [
              "elasticloadbalancing:*",
              # "elasticloadbalancing:AddListenerCertificates",
              # "elasticloadbalancing:AddTags",
              # "elasticloadbalancing:CreateListener",
              # "elasticloadbalancing:CreateLoadBalancer",
              # "elasticloadbalancing:CreateRule",
              # "elasticloadbalancing:CreateTargetGroup",
              # "elasticloadbalancing:DeleteListener",
              # "elasticloadbalancing:DeleteLoadBalancer",
              # "elasticloadbalancing:DeleteRule",
              # "elasticloadbalancing:DeleteTargetGroup",
              # "elasticloadbalancing:DeregisterTargets",
              # "elasticloadbalancing:Describe*",
              # "elasticloadbalancing:ModifyListener",
              # "elasticloadbalancing:ModifyLoadBalancerAttributes",
              # "elasticloadbalancing:ModifyRule",
              # "elasticloadbalancing:ModifyTargetGroup",
              # "elasticloadbalancing:ModifyTargetGroupAttributes",
              # "elasticloadbalancing:RegisterTargets",
              # "elasticloadbalancing:RemoveListenerCertificates",
              # "elasticloadbalancing:RemoveTags",
              # "elasticloadbalancing:SetIpAddressType",
              # "elasticloadbalancing:SetRulePriorities",
              # "elasticloadbalancing:SetSecurityGroups",
              # "elasticloadbalancing:SetSubnets",
              # "elasticloadbalancing:SetWebAcl",

              "s3:*",
              # "s3:DeleteObject",
              # "s3:DeleteObjectTagging",
              # "s3:DeleteObjectVersion",
              # "s3:Describe*",
              # "s3:GetObject",
              # "s3:GetObjectAttributes",
              # "s3:GetObjectTagging",
              # "s3:GetObjectVersion",
              # "s3:GetObjectVersionAttributes",
              # "s3:GetObjectVersionTagging",
              # "s3:ListAllMyBuckets",
              # "s3:ListBucket",
              # "s3:ListBucketVersions",
              # "s3:ListTagsForResource",
              # "s3:PutObject",
              # "s3:PutObjectTagging",
              # "s3:PutObjectVersionTagging",
              # "s3:TagResource",
              # "s3:UntagResource",

              "ecr:*",
              # "ecr:BatchGetImage",
              # "ecr:Describe*",
              # "ecr:Get*",
              # "ecr:List*",

              "ec2:*",
              # "ec2:AssociateAddress",
              # "ec2:AssociateIamInstanceProfile",
              # "ec2:AssociateNatGatewayAddress",
              # "ec2:AttachNetworkInterface",
              # "ec2:AuthorizeSecurityGroupEgress",
              # "ec2:AuthorizeSecurityGroupIngress",
              # "ec2:CreateCapacityReservation",
              # "ec2:Describe*",
              # "ec2:DetachNetworkInterface",
              # "ec2:DisassociateAddress",
              # "ec2:DisassociateIamInstanceProfile",
              # "ec2:DisassociateNatGatewayAddress",
              # "ec2:Get*",
              # "ec2:List*",
              # "ec2:ReleaseAddress",
              # "ec2:RevokeSecurityGroupEgress",
              # "ec2:RevokeSecurityGroupIngress",

              "ecs:*",
              # "ecs:DeregisterContainerInstance",
              # "ecs:DeregisterTaskDefinition",
              # "ecs:Describe*",
              # "ecs:List*",
              # "ecs:PutClusterCapacityProviders",
              # "ecs:RegisterContainerInstance",
              # "ecs:RegisterTaskDefinition",
              # "ecs:RunTask",
              # "ecs:StartTask",
              # "ecs:StopTask",
              # "ecs:TagResource",
              # "ecs:UntagResource",

              "iam:*",
              # "iam:AddRoleToInstanceProfile",
              # "iam:AttachRolePolicy",
              # "iam:DetachRolePolicy",
              # "iam:Get*",
              # "iam:List*",
              # "iam:PassRole",
              # "iam:TagInstanceProfile",
              # "iam:TagPolicy",
              # "iam:TagRole",
              # "iam:Untag*",

              "ssm:*",
              # "ssm:Describe*",
              # "ssm:Get*",
              # "ssm:List*",

              "autoscaling:*",
              # "autoscaling:CreateOrUpdateTags",
              # "autoscaling:Describe*",

              "logs:*",
              # "logs:CreateDelivery",
              # "logs:CreateLogDelivery",
              # "logs:CreateLogGroup",
              # "logs:CreateLogStream",
              # "logs:Describe*",
              # "logs:Get*",
              # "logs:List*",
              # "logs:Tag*",
              # "logs:Untag*",
              # "logs:Put*",
            ],
          }
        ]
      })

      assume_role_policy = jsonencode({
        Version : "2012-10-17",
        Statement : [
          {
            Sid : "OPHEC2AssumedRole",
            Action : "sts:AssumeRole",
            Effect : "Allow",
            Principal : {
              Service : "ec2.amazonaws.com"
            }
          },
          {
            Sid : "OPHECSTASKAssumedRole",
            Action : "sts:AssumeRole",
            Effect : "Allow",
            Principal : {
              Service : "ecs-tasks.amazonaws.com"
            }
          },
          {
            Sid : "OPHECSAssumedRole",
            Action : "sts:AssumeRole",
            Effect : "Allow",
            Principal : {
              Service : "ecs.amazonaws.com"
            }
          }
        ]
      })
    },
    {
      name = "execution"

      policy = jsonencode({
        Version : "2012-10-17",
        Statement : [
          {
            Effect   = "Allow",
            Resource = "*",
            Action = [
              "elasticloadbalancing:*",
              # "elasticloadbalancing:AddListenerCertificates",
              # "elasticloadbalancing:AddTags",
              # "elasticloadbalancing:CreateListener",
              # "elasticloadbalancing:CreateLoadBalancer",
              # "elasticloadbalancing:CreateRule",
              # "elasticloadbalancing:CreateTargetGroup",
              # "elasticloadbalancing:DeleteListener",
              # "elasticloadbalancing:DeleteLoadBalancer",
              # "elasticloadbalancing:DeleteRule",
              # "elasticloadbalancing:DeleteTargetGroup",
              # "elasticloadbalancing:DeregisterTargets",
              # "elasticloadbalancing:Describe*",
              # "elasticloadbalancing:ModifyListener",
              # "elasticloadbalancing:ModifyLoadBalancerAttributes",
              # "elasticloadbalancing:ModifyRule",
              # "elasticloadbalancing:ModifyTargetGroup",
              # "elasticloadbalancing:ModifyTargetGroupAttributes",
              # "elasticloadbalancing:RegisterTargets",
              # "elasticloadbalancing:RemoveListenerCertificates",
              # "elasticloadbalancing:RemoveTags",
              # "elasticloadbalancing:SetIpAddressType",
              # "elasticloadbalancing:SetRulePriorities",
              # "elasticloadbalancing:SetSecurityGroups",
              # "elasticloadbalancing:SetSubnets",
              # "elasticloadbalancing:SetWebAcl",

              "s3:*",
              # "s3:DeleteObject",
              # "s3:DeleteObjectTagging",
              # "s3:DeleteObjectVersion",
              # "s3:Describe*",
              # "s3:GetObject",
              # "s3:GetObjectAttributes",
              # "s3:GetObjectTagging",
              # "s3:GetObjectVersion",
              # "s3:GetObjectVersionAttributes",
              # "s3:GetObjectVersionTagging",
              # "s3:ListAllMyBuckets",
              # "s3:ListBucket",
              # "s3:ListBucketVersions",
              # "s3:ListTagsForResource",
              # "s3:PutObject",
              # "s3:PutObjectTagging",
              # "s3:PutObjectVersionTagging",
              # "s3:TagResource",
              # "s3:UntagResource",

              "ecr:*",
              # "ecr:BatchGetImage",
              # "ecr:Describe*",
              # "ecr:Get*",
              # "ecr:List*",

              "ec2:*",
              # "ec2:AssociateAddress",
              # "ec2:AssociateIamInstanceProfile",
              # "ec2:AssociateNatGatewayAddress",
              # "ec2:AttachNetworkInterface",
              # "ec2:AuthorizeSecurityGroupEgress",
              # "ec2:AuthorizeSecurityGroupIngress",
              # "ec2:CreateCapacityReservation",
              # "ec2:Describe*",
              # "ec2:DetachNetworkInterface",
              # "ec2:DisassociateAddress",
              # "ec2:DisassociateIamInstanceProfile",
              # "ec2:DisassociateNatGatewayAddress",
              # "ec2:Get*",
              # "ec2:List*",
              # "ec2:ReleaseAddress",
              # "ec2:RevokeSecurityGroupEgress",
              # "ec2:RevokeSecurityGroupIngress",

              "ecs:*",
              # "ecs:DeregisterContainerInstance",
              # "ecs:DeregisterTaskDefinition",
              # "ecs:Describe*",
              # "ecs:List*",
              # "ecs:PutClusterCapacityProviders",
              # "ecs:RegisterContainerInstance",
              # "ecs:RegisterTaskDefinition",
              # "ecs:RunTask",
              # "ecs:StartTask",
              # "ecs:StopTask",
              # "ecs:TagResource",
              # "ecs:UntagResource",

              "iam:*",
              # "iam:AddRoleToInstanceProfile",
              # "iam:AttachRolePolicy",
              # "iam:DetachRolePolicy",
              # "iam:Get*",
              # "iam:List*",
              # "iam:PassRole",
              # "iam:TagInstanceProfile",
              # "iam:TagPolicy",
              # "iam:TagRole",
              # "iam:Untag*",

              "ssm:*",
              # "ssm:Describe*",
              # "ssm:Get*",
              # "ssm:List*",

              "autoscaling:*",
              # "autoscaling:CreateOrUpdateTags",
              # "autoscaling:Describe*",

              "logs:*",
              # "logs:CreateDelivery",
              # "logs:CreateLogDelivery",
              # "logs:CreateLogGroup",
              # "logs:CreateLogStream",
              # "logs:Describe*",
              # "logs:Get*",
              # "logs:List*",
              # "logs:Tag*",
              # "logs:Untag*",
              # "logs:Put*",
            ],
          }
        ]
      })

      assume_role_policy = jsonencode({
        Version : "2012-10-17",
        Statement : [
          {
            Sid : "OPHEC2AssumedRole",
            Action : "sts:AssumeRole",
            Effect : "Allow",
            Principal : {
              Service : "ec2.amazonaws.com"
            }
          },
          {
            Sid : "OPHECSTASKAssumedRole",
            Action : "sts:AssumeRole",
            Effect : "Allow",
            Principal : {
              Service : "ecs-tasks.amazonaws.com"
            }
          },
          {
            Sid : "OPHECSAssumedRole",
            Action : "sts:AssumeRole",
            Effect : "Allow",
            Principal : {
              Service : "ecs.amazonaws.com"
            }
          }
        ]
      })
    },
    {
      name = "task"

      policy = jsonencode({
        Version : "2012-10-17",
        Statement : [
          {
            Effect   = "Allow",
            Resource = "*",
            Action = [
              "elasticloadbalancing:*",
              # "elasticloadbalancing:AddListenerCertificates",
              # "elasticloadbalancing:AddTags",
              # "elasticloadbalancing:CreateListener",
              # "elasticloadbalancing:CreateLoadBalancer",
              # "elasticloadbalancing:CreateRule",
              # "elasticloadbalancing:CreateTargetGroup",
              # "elasticloadbalancing:DeleteListener",
              # "elasticloadbalancing:DeleteLoadBalancer",
              # "elasticloadbalancing:DeleteRule",
              # "elasticloadbalancing:DeleteTargetGroup",
              # "elasticloadbalancing:DeregisterTargets",
              # "elasticloadbalancing:Describe*",
              # "elasticloadbalancing:ModifyListener",
              # "elasticloadbalancing:ModifyLoadBalancerAttributes",
              # "elasticloadbalancing:ModifyRule",
              # "elasticloadbalancing:ModifyTargetGroup",
              # "elasticloadbalancing:ModifyTargetGroupAttributes",
              # "elasticloadbalancing:RegisterTargets",
              # "elasticloadbalancing:RemoveListenerCertificates",
              # "elasticloadbalancing:RemoveTags",
              # "elasticloadbalancing:SetIpAddressType",
              # "elasticloadbalancing:SetRulePriorities",
              # "elasticloadbalancing:SetSecurityGroups",
              # "elasticloadbalancing:SetSubnets",
              # "elasticloadbalancing:SetWebAcl",

              "s3:*",
              # "s3:DeleteObject",
              # "s3:DeleteObjectTagging",
              # "s3:DeleteObjectVersion",
              # "s3:Describe*",
              # "s3:GetObject",
              # "s3:GetObjectAttributes",
              # "s3:GetObjectTagging",
              # "s3:GetObjectVersion",
              # "s3:GetObjectVersionAttributes",
              # "s3:GetObjectVersionTagging",
              # "s3:ListAllMyBuckets",
              # "s3:ListBucket",
              # "s3:ListBucketVersions",
              # "s3:ListTagsForResource",
              # "s3:PutObject",
              # "s3:PutObjectTagging",
              # "s3:PutObjectVersionTagging",
              # "s3:TagResource",
              # "s3:UntagResource",

              "ecr:*",
              # "ecr:BatchGetImage",
              # "ecr:Describe*",
              # "ecr:Get*",
              # "ecr:List*",

              "ec2:*",
              # "ec2:AssociateAddress",
              # "ec2:AssociateIamInstanceProfile",
              # "ec2:AssociateNatGatewayAddress",
              # "ec2:AttachNetworkInterface",
              # "ec2:AuthorizeSecurityGroupEgress",
              # "ec2:AuthorizeSecurityGroupIngress",
              # "ec2:CreateCapacityReservation",
              # "ec2:Describe*",
              # "ec2:DetachNetworkInterface",
              # "ec2:DisassociateAddress",
              # "ec2:DisassociateIamInstanceProfile",
              # "ec2:DisassociateNatGatewayAddress",
              # "ec2:Get*",
              # "ec2:List*",
              # "ec2:ReleaseAddress",
              # "ec2:RevokeSecurityGroupEgress",
              # "ec2:RevokeSecurityGroupIngress",

              "ecs:*",
              # "ecs:DeregisterContainerInstance",
              # "ecs:DeregisterTaskDefinition",
              # "ecs:Describe*",
              # "ecs:List*",
              # "ecs:PutClusterCapacityProviders",
              # "ecs:RegisterContainerInstance",
              # "ecs:RegisterTaskDefinition",
              # "ecs:RunTask",
              # "ecs:StartTask",
              # "ecs:StopTask",
              # "ecs:TagResource",
              # "ecs:UntagResource",

              "iam:*",
              # "iam:AddRoleToInstanceProfile",
              # "iam:AttachRolePolicy",
              # "iam:DetachRolePolicy",
              # "iam:Get*",
              # "iam:List*",
              # "iam:PassRole",
              # "iam:TagInstanceProfile",
              # "iam:TagPolicy",
              # "iam:TagRole",
              # "iam:Untag*",

              "ssm:*",
              # "ssm:Describe*",
              # "ssm:Get*",
              # "ssm:List*",

              "autoscaling:*",
              # "autoscaling:CreateOrUpdateTags",
              # "autoscaling:Describe*",

              "logs:*",
              # "logs:CreateDelivery",
              # "logs:CreateLogDelivery",
              # "logs:CreateLogGroup",
              # "logs:CreateLogStream",
              # "logs:Describe*",
              # "logs:Get*",
              # "logs:List*",
              # "logs:Tag*",
              # "logs:Untag*",
              # "logs:Put*",
            ],
          }
        ]
      })

      assume_role_policy = jsonencode({
        Version : "2012-10-17",
        Statement : [
          {
            Sid : "OPHEC2AssumedRole",
            Action : "sts:AssumeRole",
            Effect : "Allow",
            Principal : {
              Service : "ec2.amazonaws.com"
            }
          },
          {
            Sid : "OPHECSTASKAssumedRole",
            Action : "sts:AssumeRole",
            Effect : "Allow",
            Principal : {
              Service : "ecs-tasks.amazonaws.com"
            }
          },
          {
            Sid : "OPHECSAssumedRole",
            Action : "sts:AssumeRole",
            Effect : "Allow",
            Principal : {
              Service : "ecs.amazonaws.com"
            }
          }
        ]
      })
    },
  ]
}
