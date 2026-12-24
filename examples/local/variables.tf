variable "name" {
  type    = string
  default = "tf-lab"
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}$", var.name))
    error_message = "Choose 2–31 lowercase letters, digits or hyphens, starting with a letter."
  }
}

variable "host_port" {
  type    = number
  default = 8080
  validation {
    condition     = var.host_port >= 1024 && var.host_port <= 65535 && floor(var.host_port) == var.host_port
    error_message = "Choose an unprivileged integer port (1024–65535)."
  }
}
