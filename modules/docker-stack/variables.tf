variable "name" {
  type = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}$", var.name))
    error_message = "Choose 2–31 lowercase letters, digits or hyphens, starting with a letter."
  }
}
variable "host_port" {
  type = number
  validation {
    condition     = var.host_port >= 1024 && var.host_port <= 65535 && floor(var.host_port) == var.host_port
    error_message = "Choose an unprivileged integer port (1024–65535)."
  }
}
variable "api_image" { type = string }
variable "proxy_image" { type = string }
variable "healthcheck_test" {
  type        = list(string)
  description = "Docker health-check command, including CMD or CMD-SHELL."
  validation {
    condition     = length(var.healthcheck_test) >= 2 && contains(["CMD", "CMD-SHELL"], try(var.healthcheck_test[0], ""))
    error_message = "Supply a CMD or CMD-SHELL health check."
  }
}
variable "data_path" { type = string }
variable "api_env" {
  type        = list(string)
  description = "Non-secret application configuration as KEY=value strings."
  default     = []
}
