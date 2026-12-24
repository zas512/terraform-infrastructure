mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["us-east-1a", "us-east-1b"]
    }
  }
  mock_data "aws_ssm_parameter" {
    defaults = {
      value = "ami-0123456789abcdef0"
    }
  }
}

run "isolated_database" {
  command = plan
  variables {
    name = "mock-aws-lab"
  }
  assert {
    condition     = aws_db_instance.main.publicly_accessible == false && aws_db_instance.main.storage_encrypted
    error_message = "The database must be private and encrypted."
  }
  assert {
    condition     = aws_db_instance.main.manage_master_user_password
    error_message = "RDS should manage the master credential."
  }
  assert {
    condition     = length(aws_security_group.compute.ingress) == 0
    error_message = "Compute must not have public inbound access."
  }
  assert {
    condition     = aws_instance.compute.metadata_options[0].http_tokens == "required"
    error_message = "Only IMDSv2 should be allowed."
  }
}
