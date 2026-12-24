--!strict
-- Desa awal (milik AI 3). Satu huruf = satu tile.
-- . rumput   ; rumput lebat   f bunga   , jalan   p lantai alun-alun
-- T pohon   b semak   o batu   ~ air   F pagar   G+X Pohon Induk   P panji   h bangku   m meja   k api unggun   n papan
-- A/R atap merah   V/B atap biru   W dinding   J jendela   D pintu
export type MapData = {
	spawn: { x: number, y: number },
	solid: { [string]: boolean },
	rows: { string },
}

local map: MapData = {
	spawn = { x = 23.5, y = 19.5 },
	solid = {
		T = true, b = true, o = true, ["~"] = true, F = true, G = true, X = true, P = true, h = true, m = true, k = true, n = true,
		A = true, R = true, V = true, B = true, W = true, J = true, D = true,
	},
	rows = {
		"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		"TTT..T.TT...T.TTT.....TT...T..T.T.TT..TTTTTTTTTT",
		"TTT...f..b....;T.b...f;,,.of..b;;;.....TT.b;.TTT",
		"TT..b.....f......;f....,,..ff...;.~~~~....o..TTT",
		"TTTf....T..T...........,,.Tb..f~~~~~~~~~~f.TfTTT",
		"TTT.b..;;..;;;VVVVVV..;,,.bb..~~~~~~~~~~~~fT..TT",
		"TTT...o.;b.T..BBBBBB...,,..b..~~~~~~~~~~~~;.T.TT",
		"TTT.;T..;....;WJWDJW...,,....~~~~~~~~~~~~~~...TT",
		"TT..b.;AAAAA...;;,f...f,,..;..~~~~~~~~~~~~..f.TT",
		"TT..T..RRRRRf;...,.;T;.,,.;.;.~~~~~~~~~~~~....TT",
		"TTT.;T.WJDJW.;...,fof;;,,f;.b..~~~~~~~~~~f;f.TTT",
		"TT.;.;;..,;f.b...,.....,,.......f.~~~~.f......TT",
		"TTTo;;.;.,f;.;b..pPppppppppnpPp....;;...ob.;.TTT",
		"TTTTb.f;f,f.f.;..pppppppppppppp..fT.;T.f....f.TT",
		"TTTb.f.f.,..;To;.pppphpXXphpppp.;...;..;.b.o..TT",
		"TT...;f..,;..ff;.ppppppGXpppppp...f..;.;..f.;.TT",
		"TTT,,,,,,,,,,,,,,pppphpppphpppp,,,,,,,,,,,,,,TTT",
		"TTT,,,,,,,,,,,,,,pppppppppppppp,,,,,,,,,,,,,,.TT",
		"TTT......;..;.,..pppppppppppppp...,,;f...;;...TT",
		"TTT.b;.;.;..bf,..pppppppppppmpp.;.,,;;.;f;.b..TT",
		"TT.......b.T..,;.pPppppppppmkPp.;.,,.;b.f..f.TTT",
		"TTTTT....;....,..pppppppppppppp..;,,..f...f...TT",
		"TTT.ffT.VVVVVV,f.......,,.....FFFF..FFFFF....TTT",
		"TT....;;BBBBBB,.o.;..f;,,ff;T.F;;;;;;;;;F.T...TT",
		"TT...T.;WJWDJW,...;b...,,..;.;F;fffffff;F.;o.TTT",
		"TT.;.;...;,,,,,f....f.;,,.o;..F;;;;;;;;;F..;;TTT",
		"TTTT.b;fb.f..;.;AAAAA..,,.o..;F;fffffff;F.T..TTT",
		"TTT;;..fo..TT.;.RRRRRff,,..f..F;;;;;;;;;F..TTTTT",
		"TTT..;.....ffo..WJDJW;.,,..;.;F;;;;;;;;;F.f..TTT",
		"TT.;To.T..;.....f;,,,,,,,;;b..FFFFFFFFFFF....TTT",
		"TTTo.T..;f;....T;.;...;,,;......f;.f.;..;.;.bTTT",
		"TT...T.;f...;.;;...;T..,,..;fT;........;.f;.bTTT",
		"TT.....T.T..TTT....T..TTTT.T.T.TT.TTTT..TT..TTTT",
		"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
	},
}

return map
