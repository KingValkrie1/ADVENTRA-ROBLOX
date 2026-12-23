--!strict
-- Menjalankan semua modul dalam dua tahap: Init (siapkan) lalu Start (jalan).
-- Modul yang error tidak menghentikan modul lain.

export type Module = {
	Init: ((context: any) -> ())?,
	Start: (() -> ())?,
}

export type Entry = { name: string, module: Module }

local Loader = {}

-- Mengembalikan daftar pesan error (kosong berarti semua berhasil).
function Loader.run(entries: { Entry }, context: any): { string }
	local errors: { string } = {}
	local ready: { Entry } = {}

	local sorted = table.clone(entries)
	table.sort(sorted, function(a: Entry, b: Entry)
		return a.name < b.name
	end)

	for _, entry in sorted do
		local init = entry.module.Init
		local ok, err = true, nil
		if init then
			ok, err = pcall(init, context)
		end
		if ok then
			table.insert(ready, entry)
		else
			table.insert(errors, `{entry.name}.Init: {err}`)
		end
	end

	-- Start dijalankan di thread terpisah supaya loop di satu modul tidak menahan yang lain.
	for _, entry in ready do
		local start = entry.module.Start
		if start then
			local thread = coroutine.create(start)
			local ok, err = coroutine.resume(thread)
			if not ok then
				table.insert(errors, `{entry.name}.Start: {err}`)
			end
		end
	end

	return errors
end

return Loader
