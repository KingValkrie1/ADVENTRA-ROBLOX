--!strict
-- Menggabungkan semua file di Definitions menjadi satu daftar.

export type Definition = {
	name: string,
	direction: string, -- "toServer" atau "toClient"
	args: { string }?, -- wajib untuk toServer
	rate: number?,
	burst: number?,
	unreliable: boolean?, -- untuk data yang cepat basi, misalnya posisi
}

local Remotes = {}

Remotes.FOLDER_NAME = "Remotes"

function Remotes.all(): { [string]: Definition }
	local result: { [string]: Definition } = {}
	for _, child in script.Parent.Definitions:GetChildren() do
		if child:IsA("ModuleScript") then
			for _, definition in require(child) :: any do
				assert(not result[definition.name], `Nama remote ganda: {definition.name}`)
				result[definition.name] = definition
			end
		end
	end
	return result
end

return Remotes
