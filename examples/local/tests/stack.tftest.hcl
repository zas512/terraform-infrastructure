mock_provider "docker" {}

run "local_url" {
  command = plan
  assert {
    condition     = output.url == "http://127.0.0.1:8080"
    error_message = "Default URL is wrong."
  }
}

run "custom_port" {
  command = plan
  variables { host_port = 9090 }
  assert {
    condition     = output.url == "http://127.0.0.1:9090"
    error_message = "Custom port was not applied."
  }
}
