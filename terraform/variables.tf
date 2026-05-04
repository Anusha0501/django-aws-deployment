variable "aws_region" {
  description = "AWS region"
  default     = "us-east-1"
}

variable "db_name" {
  description = "Database name"
  default     = "django_api"
}

variable "db_username" {
  description = "Database username"
  default     = "django_user"
}

variable "db_password" {
  description = "Database password"
  sensitive   = true
}

variable "secret_key" {
  description = "Django secret key"
  sensitive   = true
}

variable "domain_name" {
  description = "Domain name for the application"
  default     = "your-domain.com"
}

variable "docker_username" {
  description = "Docker Hub username"
}
