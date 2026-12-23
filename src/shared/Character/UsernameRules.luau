--!strict
-- Aturan bentuk username. Dipakai server (penentu) dan client (pesan cepat).

local UsernameRules = {}

UsernameRules.MIN = 3
UsernameRules.MAX = 16

-- Hanya huruf A-Z, angka, dan garis bawah.
function UsernameRules.isValid(name: string): boolean
	return #name >= UsernameRules.MIN and #name <= UsernameRules.MAX and string.match(name, "^[A-Za-z0-9_]+$") ~= nil
end

-- Kunci DataStore: huruf kecil, supaya "Aria" dan "ARIA" dianggap sama.
function UsernameRules.key(name: string): string
	return string.lower(name)
end

return UsernameRules
