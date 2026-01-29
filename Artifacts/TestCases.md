# Test Cases: AWS Clone

This document identifies the test scenarios for the AWS Clone MVP, focusing on IAM, EC2-lite, and S3-lite.

## 1. Identity & Access Management (IAM)

### 1.1 Functional Tests
| Test ID | Scenario | Expected Result |
| :--- | :--- | :--- |
| IAM-F1 | Create a new user with valid username | User record created in `users` table; ARN generated. |
| IAM-F2 | Authenticate using Password (Console) | Successful login; JWT/Session token issued. |
| IAM-F3 | Authenticate using SigV4 (API) | API Gateway validates signature correctly. |
| IAM-F4 | Create Access Key for user | `access_keys` record created; Secret key returned once. |

### 1.2 Edge Cases
| Test ID | Scenario | Expected Result |
| :--- | :--- | :--- |
| IAM-E1 | Username with maximum allowed length (128 chars) | Success. |
| IAM-E2 | Username with special characters (e-mail format) | Success/Failure based on regex validation (TBD). |
| IAM-E3 | Rotate access keys while multiple keys exist | Success; Old keys remain Active until explicitly deactivated. |

### 1.3 Negative Scenarios
| Test ID | Scenario | Expected Result |
| :--- | :--- | :--- |
| IAM-N1 | Create user with duplicate username in same account | `409 Conflict` - Integrity constraint violation. |
| IAM-N2 | Access API with expired/invalid SigV4 signature | `403 Forbidden` - Signature mismatch. |
| IAM-N3 | **[CRITICAL]** Assign policy to user | **FAIL** - Missing `user_policies` junction table in current schema. |
| IAM-N4 | Access resource without required policy | **FAIL** - Without policy mapping, RBAC defaults to Deny (or Allow if buggy). |

---

## 2. Compute Service (EC2-lite)

### 2.1 Functional Tests
| Test ID | Scenario | Expected Result |
| :--- | :--- | :--- |
| EC2-F1 | RunInstance with valid image and type | Instance status `Pending` -> `Running`; Private IP assigned. |
| EC2-F2 | StopInstance while Running | Status `Stopping` -> `Stopped`. |
| EC2-F3 | TerminateInstance | Status `Terminated`; Resource deallocated. |

### 2.2 Edge Cases
| Test ID | Scenario | Expected Result |
| :--- | :--- | :--- |
| EC2-E1 | Request more CPU/RAM than available on host | `InsufficentInstanceCapacity` error. |
| EC2-E2 | Rapid Start/Stop cycle | System handles state transitions without locking or ghost processes. |

### 2.3 Negative Scenarios
| Test ID | Scenario | Expected Result |
| :--- | :--- | :--- |
| EC2-N1 | StartInstance in `Terminated` state | `400 Bad Request` - Invalid state transition. |
| EC2-N2 | Terminate an instance belonging to another user | `403 Forbidden` or `404 Not Found`. |
| EC2-N3 | **[SECURITY]** IP Spoofing within private network | **FAIL** - No Security Group/IP-filtering logic defined in SAD. |

---

## 3. Storage Service (S3-lite)

### 3.1 Functional Tests
| Test ID | Scenario | Expected Result |
| :--- | :--- | :--- |
| S3-F1 | Create Bucket with unique name | Bucket created; DNS-compliant validation. |
| S3-F2 | PutObject (Upload) | Object stored; Metadata persisted in `buckets` (or object table). |
| S3-F3 | GetObject (Download) | Content returned with correct `Content-Type`. |

### 3.2 Edge Cases
| Test ID | Scenario | Expected Result |
| :--- | :--- | :--- |
| S3-E1 | Bucket name at limit (63 chars) | Success. |
| S3-E2 | Zero-byte object upload | Success. |
| S3-E3 | Concurrent PutObject to same Key | Last-writer-wins; No corruption. |

### 3.3 Negative Scenarios
| Test ID | Scenario | Expected Result |
| :--- | :--- | :--- |
| S3-N1 | Create Bucket with existing global name | `409 Conflict`. |
| S3-N2 | Path Traversal in Key (`../../etc/passwd`) | **FAIL** - Must be sanitized; system should return `400`. |
| S3-N3 | Delete non-empty bucket | `409 Conflict` (BucketNotEmpty). |
