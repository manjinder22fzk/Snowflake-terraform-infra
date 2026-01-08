terraform {
  backend "s3" {
    bucket         = "mycompany-terraform-state"
    key            = "snowflake/dev/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
