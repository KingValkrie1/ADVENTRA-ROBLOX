--!strict
-- Membuka DataStore. Di Studio tanpa akses API, pakai memori sementara (TIDAK tersimpan).

local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local Stores = {}

local function memoryStore()
	local data: { [string]: any } = {}
	return {
		GetAsync = function(_, key: string)
			return data[key]
		end,
		UpdateAsync = function(_, key: string, transform: (any) -> any)
			local value = transform(data[key])
			if value ~= nil then
				data[key] = value
			end
			return value
		end,
		RemoveAsync = function(_, key: string)
			data[key] = nil
		end,
	}
end

-- Mengembalikan store nama, store profil, dan apakah data benar-benar tersimpan.
function Stores.open(): (any, any, boolean)
	local ok, names, profiles = pcall(function()
		local nameStore = DataStoreService:GetDataStore("UsernameReservations_v1")
		local profileStore = DataStoreService:GetDataStore("Characters_v1")
		-- Panggilan percobaan: gagal kalau akses API belum aktif.
		profileStore:GetAsync("0")
		return nameStore, profileStore
	end)
	if ok then
		return names, profiles, true
	end
	if RunService:IsStudio() then
		warn("[ADVENTRA] DataStore tidak tersedia di Studio. Pakai memori sementara: username TIDAK tersimpan.")
		return memoryStore(), memoryStore(), false
	end
	error(`DataStore gagal dibuka: {names}`)
end

return Stores
