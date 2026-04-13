-- Rate limit configurations
CREATE TABLE IF NOT EXISTS rate_limits (
    id SERIAL PRIMARY KEY,
    user_id TEXT NOT NULL UNIQUE,
    requests_per_minute INTEGER NOT NULL,
    burst_capacity INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert some example configs
INSERT INTO rate_limits (user_id, requests_per_minute, burst_capacity) VALUES
    ('user:free:123', 60, 10),      -- Free tier: 60/min, burst of 10
    ('user:pro:456', 300, 50),      -- Pro tier: 300/min, burst of 50
    ('user:enterprise:789', 1000, 100); -- Enterprise: 1000/min, burst of 100
