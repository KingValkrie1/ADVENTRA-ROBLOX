--!strict
return {
	{ name = "RequestCharacter", direction = "toServer", args = {}, rate = 0.2, burst = 3 },
	{ name = "RegisterUsername", direction = "toServer", args = { "string" }, rate = 0.2, burst = 3 },
	-- status: "exists" | "ok" | "none" | "invalid" | "taken" | "filtered" | "error"; username ("" bila belum ada)
	{ name = "CharacterState", direction = "toClient" },
}
