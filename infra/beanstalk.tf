resource "aws_elastic_beanstalk_application" "app" {
  name        = var.app_name
  description = "Flask Application on Elastic Beanstalk (Docker)"
}

resource "aws_elastic_beanstalk_environment" "env" {
  name                = "${var.app_name}-env"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2023 v4.8.0 running Docker"
  # Note: Check for latest solution stack if this fails.

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_instance_profile.eb_instance_profile.name
  }

  setting {
    namespace = "aws:elasticbeanstalk:environment"
    name      = "EnvironmentType"
    value     = "SingleInstance" # Keep costs low
  }
}

output "eb_cname" {
  value = aws_elastic_beanstalk_environment.env.cname
}
