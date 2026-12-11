--[[
	Layout: 한빛시 도시 계획 (모든 구역 좌표를 한곳에서 관리)

	좌표계: 1 stud ≈ 0.3 m (사람 기준 실제 비율). 북쪽 = -Z, 동쪽 = +X.
	초고층 랜드마크만 게임 플레이를 위해 높이를 줄였다.

	               북쪽 산 + 한양도성
	  ┌──────┬──────────────┬──────────────┬─────┐
	  │서촌   │   경복궁      │  북촌 한옥마을  │해변 │
	  │독립문 │  (광화문)     │               │제주 │
	화├──────┴─── 한빛대로 ─┴── 흥인지문 ────┤     │
	성│ 도심 (청계천)  광장/숭례문 │  남산 + 서울타워 │광안 │
	  ├───────────── 한강 (63빌딩 섬) ─────────────┤대교 │
	  │경주 역사공원  │ 아파트·시장 │ 강남 CBD·롯데타워 │감천 │
	  │첨성대·대릉원  │             │                  │부산항│
	  │불국사         │             │                  │     │
	  └───────────── 남쪽 산 ──────────────────────┴─────┘
]]

local Layout = {}

Layout.SEED = 20261211

Layout.Y = {
	ground = 0, -- 잔디/흙 기본 지면 윗면
	road = 0.2, -- 차도 윗면
	walk = 0.8, -- 보도·대지 윗면
	water = -2.5, -- 수면
	riverBed = -8,
	seaBed = -14,
}

-- 보이는 전체 범위와 플레이 가능 범위
Layout.map = { x0 = -1500, x1 = 2300, z0 = -1350, z1 = 1500 }
Layout.play = { x0 = -1252, x1 = 1250, z0 = -1080, z1 = 1290 }

-- 물
Layout.river = { x0 = -1000, x1 = 1180, z0 = 150, z1 = 370 }
Layout.channel = { x0 = -1500, x1 = -1000, z0 = 210, z1 = 310 }
Layout.island = { x0 = -900, x1 = -650, z0 = 196, z1 = 324 }
Layout.seaX = 1180

-- 성곽
Layout.wallX = -1240 -- 수원 화성 서쪽 성벽 중심선
-- 한양도성 경로 (x, z): 북쪽 산 능선, 남산 구간
Layout.hanyangRidge = {
	{ -1240, -1075 },
	{ -950, -1120 },
	{ -650, -1150 },
	{ -320, -1160 },
	{ 0, -1172 },
	{ 320, -1160 },
	{ 620, -1168 },
	{ 860, -1175 },
	{ 1040, -1110 },
}
Layout.hanyangNamsan = { { 400, 80 }, { 500, 40 }, { 600, 5 }, { 700, -25 }, { 800, -75 }, { 900, -190 }, { 990, -315 } }

-- 점에서 꺾은선까지의 수평 거리
function Layout.distToPath(x, z, path)
	local best = math.huge
	for k = 1, #path - 1 do
		local ax, az, bx, bz = path[k][1], path[k][2], path[k + 1][1], path[k + 1][2]
		local dx, dz = bx - ax, bz - az
		local t = math.clamp(((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz), 0, 1)
		local px, pz = ax + dx * t - x, az + dz * t - z
		best = math.min(best, math.sqrt(px * px + pz * pz))
	end
	return best
end

-- 북쪽 구역
Layout.seochon = {
	x0 = -1234,
	x1 = -330,
	z0 = -960,
	z1 = -420,
	xBlocks = { { -1218, -1030 }, { -1006, -820 }, { -796, -610 }, { -586, -360 } },
	zBlocks = { { -940, -800 }, { -776, -620 }, { -596, -420 } },
}
Layout.palace = { x0 = -330, x1 = 330, z0 = -950, z1 = -480 }
Layout.bukchon = {
	x0 = 330,
	x1 = 1036,
	z0 = -960,
	z1 = -420,
	xBlocks = { { 364, 480 }, { 494, 610 }, { 624, 740 }, { 754, 870 }, { 884, 1036 } },
	zBlocks = { { -940, -830 }, { -816, -706 }, { -692, -582 }, { -568, -420 } },
}
Layout.boulevard = { x0 = -1234, x1 = 1036, z0 = -420, z1 = -354 }
Layout.heunginjimun = { x = 660, z = -494, cell = { x0 = 624, x1 = 740, z0 = -568, z1 = -420 } }

-- 도심
Layout.downtown = {
	x0 = -1234,
	x1 = 346,
	z0 = -354,
	z1 = 120,
	xBlocks = {
		{ -1218, -1030 },
		{ -1006, -820 },
		{ -796, -610 },
		{ -586, -360 },
		{ -336, -104 },
		{ 104, 226 },
		{ 250, 346 },
	},
	zBlocks = { { -354, -272 }, { -208, -118 }, { -94, 12 }, { 36, 96 } },
}
Layout.stream = { x0 = -1218, x1 = 346, z0 = -256, z1 = -224, roadZ0 = -272, roadZ1 = -208 }
Layout.centralAve = { x0 = -104, x1 = 104, z0 = -354, z1 = 96 }
Layout.plaza = { x0 = -36, x1 = 36, z0 = -354, z1 = -140 }
Layout.sungnyemun = { x = 0, z = -30, x0 = -80, x1 = 80, z0 = -62, z1 = 2 }
Layout.namsan = { x0 = 380, x1 = 1036, z0 = -330, z1 = 96, peakX = 700, peakZ = -110, h = 150 }
Layout.coastRoad = { x0 = 1036, x1 = 1096, z0 = -960, z1 = 120 }
Layout.beach = { x0 = 1096, x1 = 1180, z0 = -960, z1 = 150 }
Layout.riversideNorth = { z0 = 120, z1 = 150 }
Layout.riversideSouth = { z0 = 370, z1 = 400 }
Layout.northRiverRoad = { z0 = 96, z1 = 120 }
Layout.southRiverRoad = { z0 = 400, z1 = 430 }

-- 남쪽 구역
Layout.gyeongju = { x0 = -1234, x1 = -712, z0 = 430, z1 = 1184 }
Layout.south = {
	x0 = -712,
	x1 = 834,
	z0 = 400,
	z1 = 1184,
	xBlocks = { { -686, -360 }, { -336, -60 }, { 60, 300 }, { 330, 560 }, { 590, 806 } },
	zBlocks = { { 430, 630 }, { 660, 870 }, { 900, 1160 } },
}
Layout.lotte = { x = 698, z = 765, lake = { x0 = 350, x1 = 540, z0 = 680, z1 = 850 } }
Layout.gamcheon = { x0 = 834, x1 = 1060, z0 = 430, z1 = 880, h = 70, viewX = 1010 }
Layout.coastSouth = { x0 = 1060, x1 = 1110, z0 = 400, z1 = 900 }
Layout.promenade = { x0 = 1110, x1 = 1180, z0 = 400, z1 = 900 }
Layout.port = { x0 = 834, x1 = 1180, z0 = 900, z1 = 1184 }

-- 다리
Layout.bridges = {
	main = { x0 = -46, x1 = 46, z0 = 96, z1 = 430 },
	arirang = { x0 = -360, x1 = -336, z0 = 96, z1 = 430 },
	gwangan = { x = 1078, width = 36, rampN = 0, z0 = 130, z1 = 430, rampS = 560, deckY = 24 },
}

-- 랜드마크 위치
Layout.landmarks = {
	building63 = { x = -775, z = 260 },
	dongnimmun = { x = -700, z = -700 },
	cheomseongdae = { x = -1090, z = 560 },
	daereungwon = { x0 = -1000, x1 = -760, z0 = 620, z1 = 900 },
	bulguksa = { x = -980, z = 1060 },
}

-- 지면을 파낸 곳 (청계천, 경회루 연못, 석촌호수)
Layout.holes = {
	{ x0 = -1218, x1 = 346, z0 = -256, z1 = -224, name = "stream", floor = -13 },
	{ x0 = -318, x1 = -168, z0 = -900, z1 = -720, name = "pond", floor = -7 },
	{ x0 = 350, x1 = 540, z0 = 680, z1 = 850, name = "lake", floor = -7 },
}

-- 사각형 겹침 판정 도우미
function Layout.overlaps(a, b, margin)
	margin = margin or 0
	return a.x0 < b.x1 + margin and a.x1 > b.x0 - margin and a.z0 < b.z1 + margin and a.z1 > b.z0 - margin
end

function Layout.inside(x, z, r, margin)
	margin = margin or 0
	return x >= r.x0 - margin and x <= r.x1 + margin and z >= r.z0 - margin and z <= r.z1 + margin
end

return Layout
