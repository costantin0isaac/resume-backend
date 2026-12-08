locals {
    frontend_bucket_arn = "arn:aws:s3:::curriculum-vitae-293532442638-eu-south-2-an"
    frontend_repo_id = "1487302060"
    distribution_id = "E6OET937V6I3G"
}

data "aws_iam_policy_document" "frontend_trust" {
    statement {
        actions = ["sts:AssumeRoleWithWebIdentity"]
        
        principals {
            type = "Federated"
            identifiers = [aws_iam_openid_connect_provider.github.arn]
        }

        condition {
            test = "StringEquals"
            variable = "token.actions.githubusercontent.com:aud"
            values = ["sts.amazonaws.com"]
        }

    condition {
      test = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values = ["repo:costantin0isaac@208513684/resume-frontend@${local.frontend_repo_id}:ref:refs/heads/main"]
    }
  }
}

data "aws_iam_policy_document" "frontend_deploy" {
  statement {
    sid = "ListBucket"
    actions = ["s3:ListBucket"]
    resources = [local.frontend_bucket_arn]
  }

  statement {
    sid = "SyncObjects"
    actions = ["s3:PutObject", "s3:DeleteObject"]
    resources = ["${local.frontend_bucket_arn}/*"]
  }

  statement {
    sid = "Invalidate"
    actions = ["cloudfront:CreateInvalidation"]
    resources = ["arn:aws:cloudfront::${local.account_id}:distribution/${local.distribution_id}"]
  }
}

resource "aws_iam_role" "frontend_deploy" {
  name = "github-resume-frontend-deploy"
  assume_role_policy = data.aws_iam_policy_document.frontend_trust.json
}

resource "aws_iam_role_policy" "frontend_deploy" {
  role = aws_iam_role.frontend_deploy.id
  policy = data.aws_iam_policy_document.frontend_deploy.json
}

output "frontend_deploy_role_arn" {
  value = aws_iam_role.frontend_deploy.arn
}