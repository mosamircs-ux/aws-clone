-- AWS Clone Database Schema
-- Goal: Design optimized database schema for IAM, EC2-lite, and S3-lite.
-- Engine: PostgreSQL

-- ==========================================
-- 1. IAM Service (Identity & Access Management)
-- ==========================================

-- Core user accounts
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username VARCHAR(128) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL, -- Bcrypt/Argon2
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- API Credentials
CREATE TABLE access_keys (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    access_key_id VARCHAR(20) UNIQUE NOT NULL, -- AWS style (e.g., AKIA...)
    secret_access_key_hash TEXT NOT NULL,
    status VARCHAR(20) DEFAULT 'Active', -- Active, Inactive
    last_used_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Groups for RBAC
CREATE TABLE groups (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(128) UNIQUE NOT NULL,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- User-Group Junction
CREATE TABLE user_groups (
    user_id UUID NOT NULL,
    group_id UUID NOT NULL,
    PRIMARY KEY (user_id, group_id)
);

-- IAM Policies (JSON based)
CREATE TABLE policies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(128) UNIQUE NOT NULL,
    description TEXT,
    document JSONB NOT NULL, -- JSON policy document
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Policy Attachments (to Users)
CREATE TABLE user_policies (
    user_id UUID NOT NULL,
    policy_id UUID NOT NULL,
    PRIMARY KEY (user_id, policy_id)
);

-- Policy Attachments (to Groups)
CREATE TABLE group_policies (
    group_id UUID NOT NULL,
    policy_id UUID NOT NULL,
    PRIMARY KEY (group_id, policy_id)
);

-- ==========================================
-- 2. EC2-lite Service (Compute)
-- ==========================================

-- Predefined instance configurations
CREATE TABLE instance_types (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(50) UNIQUE NOT NULL, -- e.g., t2.micro
    vcpus INT NOT NULL,
    memory_mb INT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- OS Images
CREATE TABLE images (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(128) UNIQUE NOT NULL,
    image_path TEXT NOT NULL, -- Path to qcow2/raw file
    os_type VARCHAR(50) NOT NULL,
    version VARCHAR(50),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- SSH Key Pairs
CREATE TABLE ssh_keys (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    name VARCHAR(128) NOT NULL,
    public_key TEXT NOT NULL,
    fingerprint VARCHAR(128),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, name)
);

-- VM Instances
CREATE TABLE instances (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    instance_type_id UUID NOT NULL,
    image_id UUID NOT NULL,
    ssh_key_id UUID,
    display_name VARCHAR(128),
    private_ip INET,
    status VARCHAR(20) DEFAULT 'Pending', -- Pending, Running, Stopped, Terminated
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================
-- 3. S3-lite Service (Storage)
-- ==========================================

-- Data storage containers
CREATE TABLE buckets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    name VARCHAR(63) UNIQUE NOT NULL, -- S3 bucket name rules
    region VARCHAR(50) DEFAULT 'us-east-1',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Object metadata
CREATE TABLE objects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    bucket_id UUID NOT NULL,
    key TEXT NOT NULL, -- Full path of the object
    size BIGINT NOT NULL,
    content_type VARCHAR(255),
    etag TEXT,
    version_id VARCHAR(128),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(bucket_id, key)
);
