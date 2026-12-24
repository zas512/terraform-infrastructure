module "stack" {
  source = "../../modules/aws-stack"
  name   = var.name
}

output "instance_id" {
  value = module.stack.instance_id
}
output "database_endpoint" {
  value = module.stack.database_endpoint
}
