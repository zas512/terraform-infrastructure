mock_provider "docker" {}

variables {
  name             = "mock-stack"
  host_port        = 8080
  api_image        = "mock-api:local"
  proxy_image      = "mock-proxy:local"
  data_path        = "/data"
  healthcheck_test = ["CMD", "true"]
}

run "reject_privileged_port" {
  command = plan
  variables { host_port = 80 }
  expect_failures = [var.host_port]
}
