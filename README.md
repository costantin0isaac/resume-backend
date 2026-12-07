# Cloud Resume Challenge: Backend

Serverless visitor counter for my [online resume](https://isaac.costantino.es).

## Architecture

Browser → API Gateway (HTTP API) → Lambda (Python) → DynamoDB

- **Infrastructure as code:** Terraform
- **Tests:** pytest + moto
- **CI/CD:** GitHub Actions

## Run the tests

    python -m venv .venv && source .venv/bin/activate
    pip install -r requirements-dev.txt
    pytest

## Deploy

    cd terraform
    terraform init
    terraform apply

Related: [frontend repo](https://github.com/costantin0isaac/resume-frontend)