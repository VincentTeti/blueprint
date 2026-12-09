provider "aws" {
  region = var.region

  # Offline mode: lets "terraform plan" run with no AWS account at all.
  access_key                  = var.offline ? "mock" : null
  secret_key                  = var.offline ? "mock" : null
  skip_credentials_validation = var.offline
  skip_requesting_account_id  = var.offline
  skip_metadata_api_check     = var.offline

  default_tags {
    tags = {
      Project   = "Citadel"
      ManagedBy = "Terraform"
    }
  }
}

