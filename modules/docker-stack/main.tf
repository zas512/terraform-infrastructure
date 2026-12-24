resource "docker_network" "app" {
  name   = "${var.name}-net"
  driver = "bridge"
}

resource "docker_volume" "data" {
  name = "${var.name}-data"
}

resource "docker_image" "api" {
  name         = var.api_image
  keep_locally = true
}

resource "docker_image" "proxy" {
  name         = var.proxy_image
  keep_locally = true
}

resource "docker_container" "api" {
  name    = "${var.name}-api"
  image   = docker_image.api.image_id
  restart = "unless-stopped"
  env     = var.api_env

  networks_advanced {
    name    = docker_network.app.name
    aliases = ["api"]
  }

  volumes {
    volume_name    = docker_volume.data.name
    container_path = var.data_path
  }

  healthcheck {
    test         = var.healthcheck_test
    interval     = "5s"
    timeout      = "4s"
    retries      = 5
    start_period = "5s"
  }
  wait         = true
  wait_timeout = 60

  must_run = true
}

resource "docker_container" "proxy" {
  name    = "${var.name}-proxy"
  image   = docker_image.proxy.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.app.name
  }
  ports {
    internal = 8080
    external = var.host_port
    ip       = "127.0.0.1"
  }
  # Resolve the upstream DNS name only after the application exists.
  depends_on = [docker_container.api]

  # Reload NGINX after a replacement because the IP behind the 'api' alias may change.
  lifecycle {
    replace_triggered_by = [docker_container.api]
  }
}
