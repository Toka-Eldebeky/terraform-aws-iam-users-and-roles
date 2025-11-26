locals {
  role_policies = {
    admin = [
      "AdministratorAccess"
    ]
    developer = [

      "AmazonVPCFullAccess",
      "AmazonEC2FullAccess",
      "AmazonRDSFullAccess"
    ]
    viewer = [
      "ViewOnlyAccess"
    ]
    readonly = [
      "ReadOnlyAccess"
    ]
    [auditor] = [
      "SecurityAudit"
    ]
  }

  role_policies_attached = flatten([
    for role, policies in local.role_policies : [
      for policy in policies : {
        role   = role
        policy = policy
      }
    ]
  ])
}

data "aws_iam_policy_document" "assume_role_policy" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type = "AWS"
      identifiers = [
        # "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
        for name in keys(aws_iam_user.name) : "arn:aws:iam::${data.aws_caller_identity.current.account_id}:user/${name}"
        if contains(local.local.users_map[name], each.value)
      ]
    }
  }
}

resource "aws_iam_role" "roles" {
  for_each           = toset(keys(local.role_policies))
  name               = each.key
  assume_role_policy = data.aws_iam_policy_document.assume_role_policy[each.value].json
}

data "aws_iam_policy" "managed_policies" {
  for_each = toset(local.role_policies_attached[*].policy)
  arn      = "arn:aws:iam::aws:policy/${each.value}"
}

resource "aws_iam_role_policy_attachment" "role_policy_attachments" {
  count      = length(local.role_policies_attached)
  policy_arn = data.aws_iam_policy.managed_policies[local.role_policies_attached[count.index].policy].arn
  role       = aws_iam_role.roles[local.role_policies_attached[count.index].role].name
}
