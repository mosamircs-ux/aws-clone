# Sprint Backlog: Sprint 1 (Core Infrastructure)

## 1. Sprint Goal
Establish the foundational infrastructure for AWS Clone by implementing the API Gateway, core IAM user management/authentication, and basic lifecycle/CRUD operations for EC2-lite and S3-lite.

## 2. User Stories & Tasks

### [IAM] Identity & Access Management
**User Story**: As a Developer, I want to manage my identity and authenticate my requests so that I can securely interact with the platform services.

| Task ID | Task Description | Estimate (Days) | Dependencies | Priority |
| :--- | :--- | :--- | :--- | :--- |
| IAM-001 | Initialize PostgreSQL schema for Users, Groups, and Policies | 1 | None | P0 |
| IAM-002 | Implement User Management API (Create, List, Delete) | 1 | IAM-001 | P1 |
| IAM-003 | Implement AWS-compatible Signature V4 Auth validation | 2 | IAM-001 | P0 |
| IAM-004 | Implement JSON Policy Engine (Basic Allow/Deny evaluation) | 2 | IAM-001 | P1 |

### [GW] API Gateway
**User Story**: As a System, I want a single entry point that validates requests and routes them to the correct service to ensure security and scalability.

| Task ID | Task Description | Estimate (Days) | Dependencies | Priority |
| :--- | :--- | :--- | :--- | :--- |
| GW-001 | Setup API Gateway routing logic (IAM, EC2, S3 endpoints) | 1 | IAM-003 | P0 |
| GW-002 | Implement TLS encryption and request/response logging | 1 | None | P1 |

### [EC2] EC2-lite (Compute)
**User Story**: As a Developer, I want to provision and manage the lifecycle of virtual instances to run my applications.

| Task ID | Task Description | Estimate (Days) | Dependencies | Priority |
| :--- | :--- | :--- | :--- | :--- |
| EC2-001 | Initialize Python service and bridge to Libvirt/Docker | 1 | None | P2 |
| EC2-002 | Implement `RunInstances` API (Provisioning basic instances) | 2 | GW-001, EC2-001 | P1 |
| EC2-003 | Implement Lifecycle APIs (`Start`, `Stop`, `Terminate`) | 1 | EC2-002 | P1 |

### [S3] S3-lite (Storage)
**User Story**: As a Developer, I want to store and retrieve objects in buckets so that I can persist my application data.

| Task ID | Task Description | Estimate (Days) | Dependencies | Priority |
| :--- | :--- | :--- | :--- | :--- |
| S3-001 | Initialize S3-lite Go/Node service with local FS backend | 1 | None | P2 |
| S3-002 | Implement Bucket APIs (`CreateBucket`, `ListBuckets`, `DeleteBucket`) | 1 | GW-001, S3-001 | P1 |
| S3-003 | Implement Object APIs (`PutObject`, `GetObject`, `DeleteObject`) | 2 | S3-002 | P1 |

## 3. Definition of Done (DoD)
A task is considered **Done** when:
- [ ] Code is merged into the `main` branch.
- [ ] Service container builds and runs successfully in Docker Compose.
- [ ] API responses meet the performance NFR (< 200ms latency).
- [ ] Unit tests are implemented with > 80% code coverage.
- [ ] API documentation/contracts are updated and verified.
- [ ] Manual verification via CLI or Postman is successful.

## 4. Automation Metadata (JSON-ready)
```json
{
  "sprint": 1,
  "goal": "Core Services Infrastructure and Security Foundations",
  "status": "Planned",
  "task_counts": {
    "IAM": 4,
    "GW": 2,
    "EC2": 3,
    "S3": 3
  },
  "total_estimate_days": 16
}
```
