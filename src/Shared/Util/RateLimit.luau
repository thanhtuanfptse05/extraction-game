--!strict
-- Giới hạn tần suất gọi Remote cho từng người chơi (luật "server không tin client").
-- Thùng token: mỗi giây hồi `rate` lượt, tối đa `rate` lượt dồn lại. Thuần, test bằng Lune.

local RateLimit = {}

export type Bucket = { tokens: number, last: number }
export type Limiter = {
	rate: number,
	buckets: { [any]: Bucket },
}

function RateLimit.new(rate: number): Limiter
	return { rate = rate, buckets = {} }
end

-- true nếu được phép gọi lúc `now`.
function RateLimit.allow(limiter: Limiter, key: any, now: number): boolean
	local bucket = limiter.buckets[key]
	if bucket == nil then
		bucket = { tokens = limiter.rate, last = now }
		limiter.buckets[key] = bucket
	end
	bucket.tokens = math.min(limiter.rate, bucket.tokens + (now - bucket.last) * limiter.rate)
	bucket.last = now
	if bucket.tokens >= 1 then
		bucket.tokens -= 1
		return true
	end
	return false
end

function RateLimit.forget(limiter: Limiter, key: any)
	limiter.buckets[key] = nil
end

return RateLimit
