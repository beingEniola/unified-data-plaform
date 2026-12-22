variable "aws_account_id" {
  description = "The AWS account ID where the IAM role will be created."
  type        = string
}

variable "organization_name" {
  description = "The name of the Snowflake organization."
  type        = string
}

variable "account_name" {
  description = "The name of the Snowflake account."
  type        = string
}

variable "private_key_path" {
  description = "The path to the private key file for Snowflake authentication."
  type        = string
}