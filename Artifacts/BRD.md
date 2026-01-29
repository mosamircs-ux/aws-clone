# Business Requirements Document (BRD): AWS Clone

## 1. Business Objectives
The primary goal of the AWS Clone project is to provide a functional, lightweight, and cost-effective private cloud environment.
- **Metric 1**: Achieve >90% compatibility with core AWS SDK actions for IAM, EC2, and S3.
- **Metric 2**: Reduce local development environment setup time to under 5 minutes.
- **Metric 3**: Maintain sub-100ms latency for internal service-to-service communication.

---

## 2. Functional Requirements

### 2.1 Identity and Access Management (IAM-lite)
- **FR-IAM-01**: User creation, deletion, and management via API.
- **FR-IAM-02**: Support for Access Keys and Secret Keys for API authentication.
- **FR-IAM-03**: Role-based access control (RBAC) to restrict access to specific service actions.
- **FR-IAM-04**: Session management and token-based authentication.

### 2.2 Compute Service (EC2-lite)
- **FR-EC2-01**: Ability to launch, stop, restart, and terminate virtual instances.
- **FR-EC2-02**: Support for multiple instance types (defined by CPU/RAM allocations).
- **FR-EC2-03**: Secure shell (SSH) key pair management for instance access.
- **FR-EC2-04**: Monitoring of instance lifecycle states (Pending, Running, Stopping, Terminated).

### 2.3 Object Storage (S3-lite)
- **FR-S3-01**: Creation and deletion of storage buckets.
- **FR-S3-02**: Upload, download, and deletion of objects within buckets.
- **FR-S3-03**: Support for metadata tagging on objects.
- **FR-S3-04**: Public/Private access controls at the bucket and object level.

---

## 3. Non-Functional Requirements
- **NFR-PERF-01 (Performance)**: API response time must be less than 200ms for 95% of requests under normal load.
- **NFR-COMP-01 (Compatibility)**: Must support AWS SDKs (e.g., Python Boto3, AWS CLI) by mimicking standard AWS error codes and response structures.
- **NFR-RELI-01 (Reliability)**: The system must recover automatically from individual service failures without manual intervention.
- **NFR-USE-01 (Usability)**: Setup must be "one-click" via a single deployment script or command.

---

## 4. User Stories & Acceptance Criteria

### US-01: User Authentication
**Story**: As a Developer, I want to authenticate using Access Keys so that I can securely interact with the cloud services via the CLI.
**Gherkin**:
```gherkin
Feature: API Authentication
  Scenario: Successful authentication with valid keys
    Given a valid Access Key and Secret Key have been created
    When I make a request to the IAM service with these credentials
    Then the system should return an authentication token
    And provide access to the requested resource
```
**Acceptance Criteria**:
- API returns 200 OK for valid credentials.
- API returns 403 Forbidden for invalid or expired credentials.

### US-02: Launching a Compute Instance
**Story**: As a DevOps Engineer, I want to launch an EC2 instance so that I can run my application in a private cloud environment.
**Gherkin**:
```gherkin
Feature: Instance Lifecycle
  Scenario: Launching a new instance
    Given I have a valid SSH key pair registered
    And I select a standard instance type
    When I request to "RunInstance"
    Then the system should transition the instance state to "Running"
    And provide a private IP address for access
```
**Acceptance Criteria**:
- Instance state is "Running" within 30 seconds.
- SSH access is verified using the registered key.

### US-03: Storing an Object
**Story**: As a Data Engineer, I want to upload a file to a bucket so that I can persist application data.
**Gherkin**:
```gherkin
Feature: Object Storage
  Scenario: Uploading a file to a bucket
    Given a bucket named "test-bucket" exists
    When I upload a file "data.csv" to "test-bucket"
    Then the file should be accessible via a unique URL
    And the system should return a 200 success code
```
**Acceptance Criteria**:
- Object is retrievable immediately after upload.
- Duplicate filenames in the same bucket are handled (e.g., overwrite or error based on versioning settings).

---

## 5. Edge Cases
- **EC-01**: Handling service requests when resources (CPU/Storage) are exhausted (Return standard "InsufficientInstanceCapacity" errors).
- **EC-02**: Concurrent bucket creation requests with the same name (Return "BucketAlreadyExists").
- **EC-03**: Service interruption during a large file upload (Resume support or clean cleanup).
- **EC-04**: Attempting to terminate an already terminated instance (Idempotent response).

---
**Role: Business Analyst**
**Status: Final Draft**
