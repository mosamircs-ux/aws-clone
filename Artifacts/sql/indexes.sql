-- AWS Clone Indexes
-- Goal: Optimize performance for common query patterns.

-- ==========================================
-- 1. IAM Service Indexes
-- ==========================================

-- Fast lookup for auth
CREATE INDEX idx_access_keys_id ON access_keys (access_key_id);
CREATE INDEX idx_access_keys_user ON access_keys (user_id);

-- Policy evaluation lookups
CREATE INDEX idx_user_groups_user ON user_groups (user_id);
CREATE INDEX idx_user_groups_group ON user_groups (group_id);
CREATE INDEX idx_user_policies_user ON user_policies (user_id);
CREATE INDEX idx_group_policies_group ON group_policies (group_id);

-- User search
CREATE INDEX idx_users_username ON users (username);
CREATE INDEX idx_users_email ON users (email);


-- ==========================================
-- 2. EC2-lite Service Indexes
-- ==========================================

-- Instance management
CREATE INDEX idx_instances_user ON instances (user_id);
CREATE INDEX idx_instances_status ON instances (status);
CREATE INDEX idx_instances_type ON instances (instance_type_id);

-- SSH Keys
CREATE INDEX idx_ssh_keys_user ON ssh_keys (user_id);


-- ==========================================
-- 3. S3-lite Service Indexes
-- ==========================================

-- Bucket listing per user
CREATE INDEX idx_buckets_user ON buckets (user_id);

-- Object listing in bucket (common for large buckets)
CREATE INDEX idx_objects_bucket ON objects (bucket_id);
CREATE INDEX idx_objects_key ON objects (key);
