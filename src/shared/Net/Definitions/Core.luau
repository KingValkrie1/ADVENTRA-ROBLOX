--!strict
-- Daftar remote milik sistem inti. Tiap sistem punya file definisi sendiri di folder ini.
return {
	-- client -> server
	{ name = "ClientReady", direction = "toServer", args = {}, rate = 1, burst = 3 },
	-- server -> client
	{ name = "Welcome", direction = "toClient" },
}
