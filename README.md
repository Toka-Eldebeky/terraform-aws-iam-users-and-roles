# Managing IAM Users and Roles with Terraform

## 🎯 Objective

In this project,how to **automate the creation and management of AWS IAM Users and Roles** using **Terraform** and **YAML**.  
This exercise focuses on securely assigning roles to users and ensuring that **each role can only be assumed by its assigned user**, enhancing the security and governance of AWS environment.

I will:

- Define IAM roles and policies in Terraform.
- Store user information (usernames and roles) in a **YAML file**.
- Dynamically read user data from YAML to create IAM users.
- Assign roles and enforce trust relationships that restrict access to only authorized users.

---

## 🧩 Pre-requisites

Before beginning, make sure you have:

- [Terraform](https://developer.hashicorp.com/terraform/downloads) installed.
- An [AWS account](https://aws.amazon.com/free/) with IAM permissions to create users, roles, and policies.
- Basic understanding of:
  - Terraform resources (`aws_iam_user`, `aws_iam_role`, `aws_iam_policy`)
  - YAML syntax and structure.
  - IAM trust relationships.

---

## 🧠 Expected Outcome

By the end of this project, you should have:

1. A **YAML file** containing user and role definitions.
2. Terraform code that reads from the YAML file to:
   - Create IAM users.
   - Create IAM roles and policies.
   - Attach the correct role to each user.
3. A secure setup where **only assigned users can assume their designated roles**.

---

## ⚙️ Instructions

### Step 1 – Define Users and Roles in YAML

Create a file named **`users.yaml`** with the following structure:

```yaml
users:
  - username: dev_user
    role: DeveloperRole
  - username: admin_user
    role: AdminRole
```

---

### Step 2 – Read YAML Data in Terraform

Install and use the **`yamldecode()`** function to read and parse the YAML file.  
Example snippet for **`main.tf`**:

```hcl
locals {
  user_data = yamldecode(file("${path.module}/users.yaml"))
}

# Create IAM users dynamically
resource "aws_iam_user" "users" {
  for_each = { for u in local.user_data.users : u.username => u }
  name     = each.value.username
}
```

---

### Step 3 – Define IAM Roles and Trust Policies

In **`roles.tf`**, define your IAM roles and policies:

```hcl
resource "aws_iam_role" "user_roles" {
  for_each = { for u in local.user_data.users : u.role => u }

  name = each.value.role

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:user/${each.value.username}"
        }
      }
    ]
  })
}
```

---

### Step 4 – Attach Policies to Roles (Optional)

If desired, you can attach AWS-managed or custom policies:

```hcl
resource "aws_iam_role_policy_attachment" "attach_policy" {
  for_each = aws_iam_role.user_roles
  role     = each.value.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}
```

---

### Step 5 – Initialize and Apply Terraform

Run the following commands:

```bash
terraform init
terraform plan
terraform apply
```

Terraform will:

- Create IAM users.
- Create IAM roles.
- Link each role to its corresponding user through a secure trust relationship.

---

## 🧹 Clean Up

To avoid unwanted charges and maintain a clean environment:

```bash
terraform destroy
```

---

## 🔗 Helpful Links

- [Terraform AWS IAM User](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_user)
- [Terraform AWS IAM Role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role)
- [Terraform YAML Functions](https://developer.hashicorp.com/terraform/language/functions/yamldecode)
- [AWS IAM Best Practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)

---

## ✨ Author

**Toka El-Debeky**  
_Full Stack & Cloud Engineer_
