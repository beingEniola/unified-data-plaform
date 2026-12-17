terraform {
  backend "s3" {
    bucket = "cdebite-state-bucket"
    key    = "terraform.tfstate"
    use_lockfile = true
    region = "eu-central-1"
  }
}