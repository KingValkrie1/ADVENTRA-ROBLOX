--!strict
-- Token bucket: membatasi seberapa sering satu pemain boleh mengirim sebuah remote.

local RateLimiter = {}

export type Limiter = {
	allow: (key: any, now: number) -> boolean,
	forget: (key: any) -> (),
}

-- rate: token yang pulih per detik. burst: jumlah token maksimum.
function RateLimiter.new(rate: number, burst: number): Limiter
	local buckets: { [any]: { tokens: number, last: number } } = {}

	return {
		allow = function(key: any, now: number): boolean
			local bucket = buckets[key]
			if not bucket then
				bucket = { tokens = burst, last = now }
				buckets[key] = bucket
			end
			bucket.tokens = math.min(burst, bucket.tokens + (now - bucket.last) * rate)
			bucket.last = now
			if bucket.tokens < 1 then
				return false
			end
			bucket.tokens -= 1
			return true
		end,
		forget = function(key: any)
			buckets[key] = nil
		end,
	}
end

return RateLimiter
