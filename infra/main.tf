resource "aws_ecr_repository" "app_repo" {
  name                 = var.app_name
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_codecommit_repository" "source_repo" {
  repository_name = var.app_name
  description     = "Code repository for ${var.app_name}"
}

output "ecr_repository_url" {
  value = aws_ecr_repository.app_repo.repository_url
}

output "codecommit_repository_clone_url_http" {
  value = aws_codecommit_repository.source_repo.clone_url_http
}
