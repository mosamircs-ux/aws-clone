-- AWS Clone Constraints
-- Goal: Enforce data integrity across IAM, EC2-lite, and S3-lite services.

-- ==========================================
-- 1. IAM Service Constraints
-- ==========================================

-- Access Keys
ALTER TABLE access_keys 
    ADD CONSTRAINT fk_access_keys_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

-- User Groups
ALTER TABLE user_groups 
    ADD CONSTRAINT fk_user_groups_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_user_groups_group FOREIGN KEY (group_id) REFERENCES groups(id) ON DELETE CASCADE;

-- User Policies
ALTER TABLE user_policies 
    ADD CONSTRAINT fk_user_policies_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_user_policies_policy FOREIGN KEY (policy_id) REFERENCES policies(id) ON DELETE CASCADE;

-- Group Policies
ALTER TABLE group_policies 
    ADD CONSTRAINT fk_group_policies_group FOREIGN KEY (group_id) REFERENCES groups(id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_group_policies_policy FOREIGN KEY (policy_id) REFERENCES policies(id) ON DELETE CASCADE;


-- ==========================================
-- 2. EC2-lite Service Constraints
-- ==========================================

-- SSH Keys
ALTER TABLE ssh_keys 
    ADD CONSTRAINT fk_ssh_keys_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

-- Instances
ALTER TABLE instances 
    ADD CONSTRAINT fk_instances_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_instances_type FOREIGN KEY (instance_type_id) REFERENCES instance_types(id),
    ADD CONSTRAINT fk_instances_image FOREIGN KEY (image_id) REFERENCES images(id),
    ADD CONSTRAINT fk_instances_ssh_key FOREIGN KEY (ssh_key_id) REFERENCES ssh_keys(id) ON DELETE SET NULL;

-- Instance Status check
ALTER TABLE instances 
    ADD CONSTRAINT ck_instance_status CHECK (status IN ('Pending', 'Running', 'Stopping', 'Stopped', 'Shutting-down', 'Terminated'));


-- ==========================================
-- 3. S3-lite Service Constraints
-- ==========================================

-- Buckets
ALTER TABLE buckets 
    ADD CONSTRAINT fk_buckets_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT;

-- Objects
ALTER TABLE objects 
    ADD CONSTRAINT fk_objects_bucket FOREIGN KEY (bucket_id) REFERENCES buckets(id) ON DELETE CASCADE;

-- Object Size check
ALTER TABLE objects 
    ADD CONSTRAINT ck_object_size CHECK (size >= 0);
