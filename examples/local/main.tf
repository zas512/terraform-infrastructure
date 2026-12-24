module "stack" {
  source = "../../modules/docker-stack"

  name             = var.name
  host_port        = var.host_port
  api_image        = "tf-lab-api:local"
  proxy_image      = "tf-lab-proxy:local"
  healthcheck_test = ["CMD", "python", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/health', timeout=3)"]
  data_path        = "/data"
}

output "url" {
  value = module.stack.url
}
