output "instance_id" {
  value = aws_instance.compute.id
}
output "database_endpoint" {
  value = aws_db_instance.main.endpoint
}
