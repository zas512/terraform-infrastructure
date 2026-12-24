# Terraform infrastructure

A reusable Terraform lab that provisions a network, reverse proxy, application and persistent data volume. The default target is a local Docker engine, so you can practice the IaC workflow without a cloud account. A separate AWS module demonstrates network and compute isolation with EC2 and RDS.

```mermaid
flowchart LR
  Host[localhost:8080] --> Proxy[NGINX proxy]
  subgraph Docker private network
    Proxy --> API[Python HTTP API]
    API --> DB[(SQLite named volume)]
  end
```

## Requirements

Terraform 1.7 or newer (1.x), Docker Engine/Desktop with Linux containers, Bash, curl and Python 3 for the test scripts. On Windows, use a Docker-enabled WSL distribution. Don't run against a shared or production Docker daemon. The Terraform provider downloads on `init`.

## Run locally

From the repository root:

```sh
bash scripts/build-images.sh
cd examples/local
terraform init
terraform plan -out=lab.tfplan
terraform apply lab.tfplan
terraform output -raw url
cd ../..
bash scripts/smoke.sh
```

The API reads a count from SQLite at `GET /`, increments it at `POST /increment`, and checks database availability at `GET /health`. Only the proxy is accessible from the host, on 127.0.0.1.

## Use the template in your project

Copy `modules/docker-stack` into the infrastructure directory of your project. Declare the Docker provider and call the module as in `examples/local/main.tf`. Supply the built application and proxy images, a unique resource name, the host port, the health-check command, and the path where the application stores data. The example uses Python for a lightweight HTTP check, but the module accepts any command supported by the application image. You can pass non-secret environment values through `api_env`. Configure the proxy to listen on port 8080 and forward to the Docker network alias `api:<your-app-port>`. Adapt the data mount path for your data store and keep secrets out of images and state.

A second configuration using the same module with a different port:

```sh
cd examples/local
cp terraform.tfvars.example terraform.tfvars
# Edit host_port to 9090 (leave the same name to change the existing stack).
terraform plan -out=lab.tfplan
terraform apply lab.tfplan
terraform output -raw url    # http://127.0.0.1:9090
```

Run images with a unique tag per release, and update the module inputs to that tag. The example's locally built image tags are deliberately fixed for the first run; changing source requires rebuilding and using a new tag.

## Practice a failure and recovery

1. Read the count through the proxy, then run `docker stop tf-lab-api`. The request should fail or receive a gateway error. Inspect `docker logs tf-lab-proxy` and `docker inspect tf-lab-api`.
2. Restore it using `docker start tf-lab-api`. Run `bash scripts/smoke.sh` from the repo root. Confirm the previous count survived and the increment succeeds.
3. Test a failed configuration without changing the host: `terraform plan -var=host_port=80` from `examples/local`. Validation should reject the privileged port. Choose a free port above 1023 and plan again.

The application unit test exercises database failure and recovery using a temporary SQLite file. The Terraform tests exercise default and changed outputs plus input validation with a mocked Docker provider. Run:

```sh
python3 -m unittest discover -s tests -v
terraform fmt -check -recursive
terraform -chdir=examples/local validate
terraform -chdir=examples/local test
terraform -chdir=modules/docker-stack init -backend=false
terraform -chdir=modules/docker-stack test
```

Provider initialization is required for the latter two commands; mock tests do not need a running Docker engine. To verify the actual resources, run the local apply and smoke test above. Inspect the Terraform plan before applying changes.

## AWS experiment (optional, billed)

```mermaid
flowchart LR
  Operator --> SSM[Session Manager]
  subgraph VPC
    subgraph Public compute subnet
      SSM --> EC2[EC2 no inbound ports]
    end
    subgraph Isolated DB subnets in two AZs
      EC2 --> RDS[(Private encrypted PostgreSQL RDS)]
    end
  end
```

EC2, public IPv4, EBS, RDS, storage and Secrets Manager can incur charges even with idle services. Do not assume this qualifies for a free tier. The example never runs automatically. Use a dedicated AWS account with least-privilege permissions, configure the AWS CLI and a region, and review the [AWS pricing calculator](https://calculator.aws/). The module assumes the chosen region supports two AZs and its instance classes.

```sh
cd examples/aws
terraform init
terraform plan -var=confirm_costs=true -out=aws.tfplan
# Apply only if you accept the resources and the cost.
terraform apply aws.tfplan
```

The EC2 instance runs a loopback-only HTTP endpoint. With AWS CLI Session Manager Plugin installed and identity permissions to start SSM sessions, open a port forward:

```sh
aws ssm start-session --region us-east-1 --target "$(terraform output -raw instance_id)" \
  --document-name AWS-StartPortForwardingSession \
  --parameters '{"portNumber":["8080"],"localPortNumber":["8081"]}'
# From a separate terminal:
curl http://127.0.0.1:8081/
```

If you changed the Terraform region, use the same region in the CLI. Instance registration can take several minutes. The RDS endpoint is exposed as a Terraform output but is not publicly reachable; the EC2 sample page does not connect to the database. An application must configure its own DB user and restricted access to a suitable Secrets Manager credential. See `modules/aws-stack/README.md`. This module intentionally does not open SSH or PostgreSQL publicly.

For module tests without contacting AWS APIs, initialize the module and run its mocked plan:

```sh
terraform -chdir=modules/aws-stack init -backend=false
terraform -chdir=modules/aws-stack validate
terraform -chdir=modules/aws-stack test
```

## Cleanup

Local (destroys the named volume and its counter history):

```sh
terraform -chdir=examples/local destroy
docker image rm tf-lab-api:local tf-lab-proxy:local
```

AWS (irreversible deletion of lab data; RDS final snapshot disabled):

```sh
terraform -chdir=examples/aws destroy -var=confirm_costs=true
```

Review the destroy plan. Confirm resources are gone and check billing in the AWS console; do not delete your local state until destruction is verified. Never commit `.tfstate`, `.tfplan`, real `.tfvars` or credentials. For collaboration, configure an encrypted locking remote backend. Commit provider lockfiles once each root has been initialized.

## CI

The GitHub Actions workflow runs Python tests, Terraform formatting, local provider validation, mocked plans, and an actual Docker apply/smoke/recovery/destroy exercise on an ephemeral Ubuntu runner. A separate job only validates and tests the optional AWS module with mocks; it never configures AWS credentials or executes an AWS apply. The CI workflow has not yet been executed in GitHub Actions in this delivery.

## References

- [Terraform standard module structure](https://developer.hashicorp.com/terraform/language/modules/develop/structure)
- [Docker Terraform provider](https://registry.terraform.io/providers/kreuzwerker/docker/latest/docs)
- [Terraform mock provider tests](https://developer.hashicorp.com/terraform/language/tests/mocking)
- [RDS resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_instance)
- [SSM port forwarding](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-sessions-start.html)
