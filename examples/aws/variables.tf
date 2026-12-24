variable "region" {
  type    = string
  default = "us-east-1"
}
variable "name" {
  type    = string
  default = "tf-aws-lab"
}
# No default: opting into the paid example must be deliberate.
variable "confirm_costs" {
  type = bool
  validation {
    condition     = var.confirm_costs
    error_message = "Set confirm_costs=true only after reviewing AWS costs."
  }
}
