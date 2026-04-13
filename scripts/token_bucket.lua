-- Token Bucket Algorithm in Redis Lua
-- KEYS[1] = bucket key (e.g., "ratelimit:user:123")
-- ARGV[1] = burst capacity (max tokens)
-- ARGV[2] = refill rate (tokens per second)
-- ARGV[3] = current timestamp (seconds)
-- ARGV[4] = cost (tokens to consume, usually 1)

local bucket_key = KEYS[1]
local capacity = tonumber(ARGV[1])
local refill_rate = tonumber(ARGV[2])
local now = tonumber(ARGV[3])
local cost = tonumber(ARGV[4])

-- Get current bucket state
local last_tokens = tonumber(redis.call('HGET', bucket_key, 'tokens'))
local last_refill = tonumber(redis.call('HGET', bucket_key, 'last_refill'))

-- Initialize if bucket doesn't exist
if last_tokens == nil then
    last_tokens = capacity
    last_refill = now
end

-- Calculate tokens to add based on time elapsed
local time_elapsed = math.max(0, now - last_refill)
local tokens_to_add = time_elapsed * refill_rate

-- Calculate current tokens (capped at capacity)
local current_tokens = math.min(capacity, last_tokens + tokens_to_add)

-- Check if we have enough tokens
local allowed = 0
local remaining = current_tokens

if current_tokens >= cost then
    -- Consume tokens
    remaining = current_tokens - cost
    allowed = 1

    -- Update bucket state
    redis.call('HSET', bucket_key, 'tokens', remaining)
    redis.call('HSET', bucket_key, 'last_refill', now)
    redis.call('EXPIRE', bucket_key, 3600)  -- Expire after 1 hour of inactivity
else
    -- Not enough tokens, but update the refill timestamp
    redis.call('HSET', bucket_key, 'tokens', current_tokens)
    redis.call('HSET', bucket_key, 'last_refill', now)
    redis.call('EXPIRE', bucket_key, 3600)
end

-- Return: allowed (1/0), remaining tokens, time until next refill
return {allowed, math.floor(remaining), math.ceil((cost - remaining) / refill_rate)}
