-- AWS Clone Initial Schema

-- IAM Service
CREATE TABLE accounts (
    id SERIAL PRIMARY KEY,
    account_id VARCHAR(12) UNIQUE NOT NULL,
    root_email VARCHAR(255) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    arn VARCHAR(255) UNIQUE NOT NULL,
    username VARCHAR(128) NOT NULL,
    account_id INTEGER REFERENCES accounts(id),
    password_hash TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE access_keys (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    access_key_id VARCHAR(20) UNIQUE NOT NULL,
    secret_access_key TEXT NOT NULL,
    status VARCHAR(20) DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE policies (
    id SERIAL PRIMARY KEY,
    arn VARCHAR(255) UNIQUE NOT NULL,
    name VARCHAR(128) NOT NULL,
    document JSONB NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- EC2 Service
CREATE TABLE instances (
    id SERIAL PRIMARY KEY,
    instance_id VARCHAR(32) UNIQUE NOT NULL,
    user_id INTEGER REFERENCES users(id),
    image_id VARCHAR(64) NOT NULL,
    instance_type VARCHAR(32) NOT NULL,
    state VARCHAR(20) DEFAULT 'Pending',
    private_ip VARCHAR(15),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- S3 Service
CREATE TABLE buckets (
    id SERIAL PRIMARY KEY,
    name VARCHAR(63) UNIQUE NOT NULL,
    owner_id INTEGER REFERENCES users(id),
    region VARCHAR(32) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
