--!strict
-- Kabar antar-modul di sisi yang sama, tanpa saling require.

local Events = {}

function Events.new()
	local listeners: { [string]: { (...any) -> () } } = {}
	return {
		on = function(name: string, listener: (...any) -> ())
			listeners[name] = listeners[name] or {}
			table.insert(listeners[name], listener)
		end,
		fire = function(name: string, ...: any)
			for _, listener in listeners[name] or {} do
				listener(...)
			end
		end,
	}
end

return Events
