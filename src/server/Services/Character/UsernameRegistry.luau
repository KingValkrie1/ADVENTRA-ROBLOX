--!strict
-- Logika reservasi username. Penyimpanan disuntikkan dari luar supaya bisa dites.

export type Store = {
	GetAsync: (self: any, key: string) -> any,
	UpdateAsync: (self: any, key: string, transform: (any) -> any) -> any,
	RemoveAsync: (self: any, key: string) -> any,
}

export type Rules = {
	isValid: (name: string) -> boolean,
	key: (name: string) -> string,
}

export type Status = "ok" | "exists" | "invalid" | "taken"

local UsernameRegistry = {}

-- names: kunci = username huruf kecil. profiles: kunci = UserId.
-- Method bisa melempar error kalau DataStore gagal; pemanggil wajib pcall.
function UsernameRegistry.new(names: Store, profiles: Store, rules: Rules)
	local registry = {}

	function registry.get(userId: number): string?
		local profile = profiles:GetAsync(tostring(userId))
		return profile and profile.username
	end

	local function release(userId: number, key: string)
		local record = names:GetAsync(key)
		if record and record.userId == userId then
			names:RemoveAsync(key)
		end
	end

	function registry.register(userId: number, name: string): (Status, string?)
		if not rules.isValid(name) then
			return "invalid", nil
		end
		local key = rules.key(name)
		local id = tostring(userId)

		local current = profiles:GetAsync(id)
		if current and current.username then
			return "exists", current.username
		end

		-- 1. Catat niat di profil, supaya reservasi yang menggantung bisa dilepas nanti.
		local previous: string? = nil
		profiles:UpdateAsync(id, function(profile)
			if profile and profile.username then
				return nil
			end
			previous = profile and profile.pending
			return { pending = key }
		end)

		-- 2. Rebut nama secara atomik.
		local mine = false
		names:UpdateAsync(key, function(record)
			if record and record.userId ~= userId then
				mine = false
				return nil
			end
			mine = true
			return { userId = userId, display = name }
		end)

		if previous and previous ~= key then
			release(userId, previous)
		end
		if not mine then
			return "taken", nil
		end

		-- 3. Sahkan di profil. Username yang sudah ada tidak pernah ditimpa.
		local final: string? = nil
		profiles:UpdateAsync(id, function(profile)
			if profile and profile.username then
				final = profile.username
				return nil
			end
			final = name
			return { username = name }
		end)

		local saved = final :: string
		if rules.key(saved) ~= key then
			release(userId, key)
			return "exists", saved
		end
		return "ok", saved
	end

	return registry
end

return UsernameRegistry
