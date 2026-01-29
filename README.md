# AWS Clone

A lightweight, private cloud environment mimicking core AWS services.

## Services Implemented (MVP Phase)
- **IAM-lite**: User and policy management.
- **EC2-lite**: Simple compute orchestration.
- **S3-lite**: Object storage.

## Getting Started

### Prerequisites
- [Go 1.21+](https://go.dev/doc/install)
- [Docker & Docker Compose](https://docs.docker.com/get-docker/)

### Local Development
1. Start the infrastructure (Postgres, Redis):
   ```bash
   docker-compose up -d db redis
   ```
2. Run the server:
   ```bash
   go run ./cmd/server/main.go
   ```

### Running via Docker
```bash
docker-compose up --build
```

## Architecture
The project follows a **Modular Monolith** pattern.
- `cmd/server`: Entry point.
- `internal/gateway`: API routing and SigV4 validation.
- `internal/iam`, `internal/ec2`, `internal/s3`: Service-specific logic.
- `pkg/`: Shared models and utilities.

## API Documentation
Refer to `Artifacts/API.yaml` for the OpenAPI specification.
