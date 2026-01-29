-- AWS Clone Seed Data
-- Goal: Provide initial data for the system to be functional.

-- ==========================================
-- 1. EC2-lite Instance Types
-- ==========================================

INSERT INTO instance_types (name, vcpus, memory_mb) VALUES
('t2.nano', 1, 512),
('t2.micro', 1, 1024),
('t2.small', 1, 2048),
('t2.medium', 2, 4096),
('t2.large', 2, 8192);

-- ==========================================
-- 2. EC2-lite OS Images
-- ==========================================

INSERT INTO images (name, image_path, os_type, version) VALUES
('Ubuntu 22.04 LTS', '/var/lib/libvirt/images/ubuntu-22.04.qcow2', 'Linux', '22.04'),
('Alpine Linux 3.18', '/var/lib/libvirt/images/alpine-3.18.qcow2', 'Linux', '3.18'),
('Debian 12', '/var/lib/libvirt/images/debian-12.qcow2', 'Linux', '12'),
('CentOS Stream 9', '/var/lib/libvirt/images/centos-9.qcow2', 'Linux', '9');

-- ==========================================
-- 3. IAM Default Policies (Example)
-- ==========================================

INSERT INTO policies (name, description, document) VALUES
('AdministratorAccess', 'Provides full access to AWS Clone services.', '{"Version": "2012-10-17", "Statement": [{"Effect": "Allow", "Action": "*", "Resource": "*"}]}'),
('ReadOnlyAccess', 'Provides read-only access to all resources.', '{"Version": "2012-10-17", "Statement": [{"Effect": "Allow", "Action": ["iam:Get*", "ec2:Describe*", "s3:List*", "s3:Get*"], "Resource": "*"}]}');

-- ==========================================
-- 4. Initial Admin Group
-- ==========================================

INSERT INTO groups (name, description) VALUES
('Admins', 'System Administrators with full access');

-- Attach Admin policy to Admin group
INSERT INTO group_policies (group_id, policy_id) 
SELECT g.id, p.id FROM groups g, policies p 
WHERE g.name = 'Admins' AND p.name = 'AdministratorAccess';
