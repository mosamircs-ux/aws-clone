# Software Architecture Document (SAD): AWS Clone

## 1. Executive Summary
This document defines the technical architecture for the AWS Clone platform. The goal is to provide a high-performance, scalable, and AWS-compatible set of core services (IAM, EC2-lite, S3-lite).

## 2. Technical Stack

| Component | Technology | Justification (WHY) |
| :--- | :--- | :--- |
| **Backend Language** | **Go (Golang)** | High concurrency support with goroutines, compiled binaries for performance, and excellent standard library for networking. Essential for AWS-level throughput. |
| **Database** | **PostgreSQL** | Mature, ACID-compliant, and supports JSONB for flexible policy storage. Reliability is paramount for IAM and metadata management. |
| **Edge Cache/Locking** | **Redis** | Used for rate limiting, session management, and distributed locking (e.g., preventing concurrent bucket creation with same name). |
| **Containerization** | **Docker** | Ensures environment parity and simplifies deployment as per NFR 3.4. |
| **API Gateway** | **Traefik/Envoy** | Cloud-native edge router that handles SSL termination and service discovery efficiently. |

## 3. Architecture Overview

We will adopt a **Modular Monolith** approach for the initial phase, with clear boundaries between services. This minimizes operational complexity while allowing for a future transition to Microservices.

### 3.1 Architecture Diagram
```mermaid
graph TD
    Client[AWS CLI / Console / SDK] -->|HTTPS| GW[API Gateway / Traefik]
    GW -->|Auth check| IAM[IAM Service]
    GW -->|Route| EC2[EC2-lite Service]
    GW -->|Route| S3[S3-lite Service]

    subgraph Service Layer
        IAM
        EC2
        S3
    end

    IAM --> DB[(PostgreSQL)]
    IAM --> Cache[(Redis)]

    EC2 --> DB
    EC2 --> Hypervisor[KVM / Docker Host]

    S3 --> DB
    S3 --> Storage[Local File System / MinIO]
```

## 4. Component Responsibilities

### 4.1 IAM Service
- **Credential Validation**: Validating Access Key/Secret Key pairs via HMAC.
- **Policy Evaluation**: The "Brain" that parses JSON policies and returns Allow/Deny for specific ARNs.
- **Identity Management**: CRUD for users, groups, and roles.

### 4.2 EC2-lite Service
- **Instance Orchestrator**: Manages the lifecycle of virtual machines/containers.
- **Networking**: Managing virtual bridges and IP assignments.
- **Metadata Service**: Providing instance-specific data (e.g., local-ipv4) to the running instances.

### 4.3 S3-lite Service
- **Bucket Manager**: Tracking bucket ownership and region placement.
- **Object Store**: Handling multipart uploads and serving file data with high throughput.
- **ACLs**: Enforcing bucket and object-level permissions.

## 5. Data Flow (Request Lifecycle)

1. **Request Intake**: Client sends an API request (e.g., `ListBuckets`) signed with SigV4.
2. **Authentication**: Gateway/IAM interceptor verifies the signature against stored Secret Keys in PostgreSQL (cached in Redis).
3. **Authorization**: IAM Policy Engine evaluates if the user has `s3:ListBuckets` permission.
4. **Execution**: The request is routed to the S3 service.
5. **Persistence**: S3 service updates/queries PostgreSQL for metadata and interacts with the storage backend.
6. **Response**: Result is returned in an AWS-compatible XML/JSON format.

## 6. Security Considerations

- **Secrets Management**: All `SecretAccessKeys` and passwords are hashed using **Argon2id**. WHY: Resistant to GPU cracking and side-channel attacks.
- **Encryption in Transit**: TLS 1.3 enforced for all endpoints. WHY: Zero-trust requirement for enterprise-grade security.
- **SigV4 Compatibility**: Mandatory signature version 4 verification for all API calls. WHY: Ensures compatibility with official AWS SDKs.

## 7. Scalability Decisions

- **Stateless Services**: All service nodes are stateless. WHY: Allows horizontal scaling via a Load Balancer based on CPU/RAM metrics.
- **Read Replicas**: PostgreSQL read replicas will be used for high-read operations like IAM policy lookups. WHY: NFR 3.1 requires < 200ms latency; offloading reads reduces contention.
- **Object Storage Abstraction**: S3-lite will use an abstraction layer (Local FS or S3-compatible backend). WHY: Allows moving from local disk to distributed storage without code changes.

## 8. Trade-offs

| Decision | Alternative | Trade-off (WHY) |
| :--- | :--- | :--- |
| **Modular Monolith** | **Microservices** | Microservices add significant network overhead and deployment complexity. Modular monolith ensures high developer velocity in Sprint 1 while maintaining clean boundaries. |
| **PostgreSQL** | **DynamoDB-style NoSQL** | While DynamoDB scales better horizontally, PostgreSQL offers superior consistency and relational integrity for IAM structures, which is more critical for a "lite" version. |
| **Go** | **Node.js/Python** | Go provides better performance for the S3 data plane (high throughput) compared to interpreted languages, though development might be slightly slower. |

---
**Role: Solution Architect**
**Status: Final Draft for Review**
