locals {
  user_from_yaml = yamldecode(file("${path.module}/users-roles.yaml")).users
  users_map = {
    for user in local.user_from_yaml : user.name => user.roles...
  }
}

resource "aws_iam_user" "users" {
  for_each = { for user in local.user_from_yaml : user.name => user.name }
  name     = each.value
}

resource "aws_iam_user_login_profile" "users" {
  for_each                = aws_iam_user.users
  user                    = each.value.name
  password_reset_required = true
  # password                = random_password.user_passwords[each.key].result
  password_length         = 8

  lifecycle {
    ignore_changes = [
      password_length,
      password_reset_required,
      pgp_key
    ]
  }

}

output "passwords" {
  sensitive = true
  value = {
    for user, user_login in aws_iam_user_login_profile.users : user => user_login.password
  }
}
# terraform output passwords

# output "names" {
#   value = local.user_from_yaml
# }

