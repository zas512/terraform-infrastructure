terraform {
  required_version = ">= 1.7.0, < 2.0.0"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.6"
    }
  }
}

provider "docker" {
  # Use the local Docker socket or the engine specified by DOCKER_HOST.
}
