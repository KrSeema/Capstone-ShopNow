terraform {
  required_version = ">= 1.5.0"

  backend "s3" {
    bucket       = "seema-shopnow-tfstate-495504746163"
    key          = "shopnow/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
}