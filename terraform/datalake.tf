resource "aws_s3_bucket" "cdebite_data_lake_bucket" {
  bucket = "cdebite-data-lake-bucket"

  tags = {
    Team        = "Data Engineering"
    Environment = "Production"
    Managed_By  = "Terraform"

  }
}
