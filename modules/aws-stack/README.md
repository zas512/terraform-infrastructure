# AWS stack module

Creates one VPC with a public compute subnet and two isolated database subnets in distinct availability zones. The EC2 instance has outbound internet access for Systems Manager but no inbound ports. Its security group is the only permitted PostgreSQL client. RDS creates its master credential in Secrets Manager rather than passing a password through Terraform.

The example provisions infrastructure and an HTTP endpoint, not an application that automatically connects to RDS. A real application needs a database user, a least-privilege IAM grant for secret access, certificate verification, migration handling and monitoring. Do not give it the RDS master account. The disposable topology is single-AZ compute and single-AZ RDS; it is not a production HA design.

This module costs money when applied. Run only with permission to create IAM, EC2, VPC, RDS and related resources; choose a region with two available AZs and supported instance classes. Use a dedicated test account and review the AWS pricing calculator first.
