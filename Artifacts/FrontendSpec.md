# Frontend Specification: AWS Clone

This document defines the frontend architecture and interaction contracts for the AWS Clone platform.

## 1. Page Map

| Page | Route | Description | Primary Actions |
| :--- | :--- | :--- | :--- |
| **Login** | `/login` | Authentication entry point. | Login, Request Access Keys. |
| **Dashboard** | `/` | Overview of all services. | Quick links to IAM, EC2, S3. |
| **IAM Users** | `/iam/users` | List and manage IAM users. | Create User, Delete User, Manage Policies. |
| **EC2 Instances** | `/ec2/instances` | Manage virtual instances. | Launch Instance, Start/Stop/Terminate. |
| **S3 Buckets** | `/s3` | List and manage storage buckets. | Create Bucket, Delete Bucket. |
| **S3 Browser** | `/s3/:bucket` | Browse objects in a bucket. | Upload Object, Download, Delete. |

---

## 2. Component Architecture

### 2.1 Navigation & Shell
- `AppShell`: Higher-order component containing Sidebar and Topbar.
- `Sidebar`: Links to functional areas (IAM, EC2, S3).
- `ServiceStatus`: Small indicator in Topbar showing global service health.

### 2.2 Functional Components
- **IAM**:
    - `UserTable`: Displays users with their status and attached policies.
    - `PolicyEditor`: A JSON code editor for modifying user policies.
- **EC2**:
    - `InstanceCard`: Compact view of an instance (Status, IP, Type).
    - `LaunchInstanceModal`: Multi-step form for selecting AMI and Instance Type.
- **S3**:
    - `BucketList`: Grid/List view of available buckets.
    - `FileUploader`: Drag-and-drop zone with progress tracking.

---

## 3. State Management

The frontend will use a hybrid state management approach:

- **Server State**: Managed via **TanStack Query (React Query)**.
    - Caches API responses.
    - Handles loading/error states for all CRUD operations.
    - Optimistic updates for Start/Stop instance actions.
- **Local UI State**: Managed via **Zustand** or **React Context**.
    - Sidebar collapse state.
    - Global Notifications (Toasts).
    - Current authenticated user session.

---

## 4. API Integration Mapping

All requests are routed through `/iam`, `/ec2`, or `/s3` as per `API.yaml`.

| Component | Action | Method | Endpoint | Payload / Params |
| :--- | :--- | :--- | :--- | :--- |
| `UserTable` | Fetch Users | `POST` | `/iam` | `{ "Action": "ListUsers" }` |
| `UserTable` | Delete User | `POST` | `/iam` | `{ "Action": "DeleteUser", "UserName": "..." }` |
| `InstanceCard`| Start Instance| `POST` | `/ec2` | `{ "Action": "StartInstances", "InstanceIds": [...] }` |
| `BucketList` | List Buckets | `GET` | `/s3` | - |
| `FileUploader`| Upload Object | `PUT` | `/s3/{bucket}/{key}` | Form Data (File blob) |

> [!NOTE]
> All `POST` requests to `/iam` and `/ec2` follow the AWS "Action" pattern, where the specific operation is defined in the JSON body.

---

## 5. UX Considerations

- **Real-time Feedback**: Instance state changes (Pending -> Running) should be reflected via polling or WebSockets.
- **Safety Checks**: Destructive actions like `Terminate Instance` or `Delete Bucket` must require a confirmation modal.
- **Responsive Design**: The dashboard must be usable on tablets and desktops (CLI is preferred for mobile-like quick checks).
