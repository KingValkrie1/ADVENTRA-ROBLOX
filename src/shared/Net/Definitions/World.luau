--!strict
return {
	-- arah: 0 diam, 1 bawah, 2 kiri, 3 kanan, 4 atas
	{ name = "MoveInput", direction = "toServer", args = { "number" }, rate = 25, burst = 40 },
	-- id, username, userId, x, y, arah
	{ name = "EntityAdd", direction = "toClient" },
	{ name = "EntityRemove", direction = "toClient" },
	-- buffer, lihat World/Snapshot
	{ name = "Snapshot", direction = "toClient", unreliable = true },
}
