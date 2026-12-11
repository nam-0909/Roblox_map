--[[
	HanbitCity (한빛시): 한국의 명소를 한 도시에 섞어 만든 FPS 맵 생성기

	Studio 에서 직접 만들기 (명령줄 또는 서버 스크립트):
		local HanbitCity = require(game.ServerStorage.HanbitCity)
		HanbitCity.Build(workspace, { onStep = function() task.wait() end })

	같은 코드를 Lune 으로 돌려 build/HanbitCity.rbxm 을 미리 만들어 두었다 (lune/build.luau).
	모든 지오메트리는 Roblox 기본 파트로만 만들었고, 외부 메시·텍스처·지도 데이터는 쓰지 않았다.
	명소별 출처는 Data/Credits 와 게임 속 갈색 안내판, CREDITS.md 에 있다.
]]

local Builder = require(script.Core.Builder)
local Nature = require(script.Kit.Nature)
local LightingPreset = require(script.World.LightingPreset)
local Rng = require(script.Core.Rng)
local Layout = require(script.World.Layout)
local Terrain = require(script.World.Terrain)
local Fill = require(script.World.Fill)
local Streets = require(script.World.Streets)

local Gyeongbokgung = require(script.Landmarks.Gyeongbokgung)
local Gates = require(script.Landmarks.Gates)
local Walls = require(script.Landmarks.Walls)
local Towers = require(script.Landmarks.Towers)
local GwanganBridge = require(script.Landmarks.GwanganBridge)
local Gyeongju = require(script.Landmarks.Gyeongju)

local North = require(script.Districts.North)
local Downtown = require(script.Districts.Downtown)
local Riverside = require(script.Districts.Riverside)
local South = require(script.Districts.South)
local Busan = require(script.Districts.Busan)

local HanbitCity = {}
HanbitCity.Layout = Layout
HanbitCity.Credits = require(script.Data.Credits)
HanbitCity.VERSION = "1.2.0"

-- 조명 프리셋 (맵 모델에는 조명이 없으니 게임에 넣은 뒤 한 번 실행)
function HanbitCity.ApplyLighting(lighting, options)
	return LightingPreset.apply(lighting, options)
end

local V3 = Vector3.new
local Y = Layout.Y

-- 스폰 지점 (보이지 않는 파트, 속성 Zone)
local function spawnPoints(root)
	local folder = Builder.folder(root, "SpawnPoints")
	local N = Layout.namsan
	local G = Layout.gamcheon
	local nsY = Terrain.height(N.peakX, N.peakZ) + 1.5
	local list = {
		{ "Gwanghwamun", V3(0, Y.walk + 0.4, -452), "Palace" },
		{ "PalaceCourt", V3(0, Y.walk + 0.4, -700), "Palace" },
		{ "DongnipPark", V3(-760, Y.walk + 0.4, -740), "Seochon" },
		{ "SeochonAlley", V3(-1018, Y.road, -700), "Seochon" },
		{ "BukchonAlley", V3(487, Y.road, -760), "Bukchon" },
		{ "HanbitPlaza", V3(0, Y.walk + 0.4, -200), "Downtown" },
		{ "Cheonggyecheon", V3(-800, -10, -252), "Downtown" },
		{ "DowntownWest", V3(-1018, Y.road, -100), "Downtown" },
		{ "NamsanTower", V3(N.peakX - 20, nsY, N.peakZ + 24), "Namsan" },
		{ "HanbitBridge", V3(0, 8.2, 260), "River" },
		{ "Yeouido", V3(-850, Y.ground + 0.6, 214), "River" },
		{ "HwaseongWall", V3(Layout.wallX, Y.walk + 22.6, -250), "West" },
		{ "Cheomseongdae", V3(-1030, Y.ground + 0.6, 580), "Gyeongju" },
		{ "Bulguksa", V3(-990, Y.ground + 0.6, 1000), "Gyeongju" },
		{ "Apartments", V3(-523, Y.road, 645), "South" },
		{ "Market", V3(-200, Y.walk + 0.4, Layout.south.zBlocks[1][1] + 62), "South" },
		{ "GangnamStation", V3(0, Y.walk, 560), "South" },
		{ "LottePlaza", V3(720, Y.walk + 0.5, 680), "South" },
		{ "GamcheonView", V3(G.viewX + 4, Terrain.surface(G.viewX + 4, (G.z0 + G.z1) / 2) + 6, (G.z0 + G.z1) / 2), "Busan" },
		{ "Gwangalli", V3(1120, Y.walk, 700), "Busan" },
		{ "PortYard", V3(935, Y.walk, 1040), "Busan" },
		{ "Haeundae", V3(1140, 0.4, -400), "Coast" },
	}
	for _, s in list do
		Fill.spawn(folder, s[1], s[2], s[3])
	end
	return folder
end

-- 북쪽·남쪽·서쪽 산의 숲 (성곽·물길·바다는 비움)
local function forests(root, rng)
	local folder = Builder.folder(root, "Forest")
	local meshes = Terrain.meshes()
	local big = { meshes[1], meshes[2], meshes[3] }
	local C = Layout.channel
	local function place(x, z)
		if x > Layout.seaX - 25 or math.abs(x - Layout.wallX) < 32 then
			return nil
		end
		if x < -1000 and z > C.z0 - 30 and z < C.z1 + 30 then
			return nil
		end
		local h = Terrain.height(x, z)
		if h < 6 then
			return nil
		end
		local gx = Terrain.height(x + 6, z) - Terrain.height(x - 6, z)
		local gz = Terrain.height(x, z + 6) - Terrain.height(x, z - 6)
		if math.sqrt(gx * gx + gz * gz) / 12 > 1.15 then
			return nil
		end
		if Layout.distToPath(x, z, Layout.hanyangRidge) < 20 then
			return nil
		end
		return Terrain.meshHeight(x, z, big)
	end
	local n = 0
	for _, m in big do
		n += Nature.forest(folder, { x0 = m[1], x1 = m[2], z0 = m[3], z1 = m[4] }, 27, rng, place)
	end
	folder:SetAttribute("Trees", n)
	return folder
end

--[[
	Build(parent, options) -> Model
	options.seed     난수 시드 (기본 Layout.SEED, 같은 시드 = 같은 도시)
	options.name     모델 이름 (기본 "HanbitCity")
	options.onStep   단계마다 불리는 함수 (Studio 에서 task.wait 로 멈춤 방지)
	options.verbose  단계별 파트 수 출력
	options.only     { "Terrain", "Palace", ... } 일부 단계만 만들기 (테스트용)
]]
function HanbitCity.Build(parent, options)
	options = options or {}
	local seed = options.seed or Layout.SEED
	Builder.stats.parts = 0
	local root = Builder.model(nil, options.name or "HanbitCity")
	local function rng(salt)
		return Rng.new(seed + salt * 7919)
	end
	local jejuCell = nil
	for _, cell in Streets.cells(Layout.bukchon) do
		if cell.x0 == North.JEJU_CELL_X0 and cell.j == 1 then
			jejuCell = cell
		end
	end
	local steps = {
		{
			"Terrain",
			function()
				Terrain.build(root)
			end,
		},
		{
			"Palace",
			function()
				Gyeongbokgung.build(root, rng(1))
			end,
		},
		{
			"Gates",
			function()
				Gates.sungnyemun(root, rng(2))
				Gates.heunginjimun(root, rng(3))
			end,
		},
		{
			"Walls",
			function()
				Walls.hwaseong(root, rng(4))
				Walls.hanyang(root)
			end,
		},
		{
			"Towers",
			function()
				Towers.namsan(root, rng(5))
				Towers.lotte(root, rng(6))
				Towers.building63(root, rng(7))
			end,
		},
		{
			"GwanganBridge",
			function()
				GwanganBridge.build(root)
			end,
		},
		{
			"Gyeongju",
			function()
				Gyeongju.build(root, rng(8))
			end,
		},
		{
			"North",
			function()
				North.seochon(root, rng(9))
				North.bukchon(root, rng(10))
				North.boulevard(root, rng(11))
			end,
		},
		{
			"Downtown",
			function()
				Downtown.build(root, rng(12))
			end,
		},
		{
			"Riverside",
			function()
				Riverside.build(root, rng(13))
			end,
		},
		{
			"South",
			function()
				South.build(root, rng(14))
			end,
		},
		{
			"Busan",
			function()
				Busan.gamcheon(root, rng(15))
				Busan.coast(root, rng(16))
				Busan.port(root, rng(17))
				Busan.northBeach(root, rng(18))
				if jejuCell then
					Busan.jejuOrchard(root, rng(19), jejuCell)
				end
			end,
		},
		{
			"Forest",
			function()
				forests(root, rng(20))
			end,
		},
		{
			"SpawnPoints",
			function()
				spawnPoints(root)
			end,
		},
	}
	local wanted = nil
	if options.only then
		wanted = {}
		for _, name in options.only do
			wanted[name] = true
		end
	end
	local report = {}
	for _, step in steps do
		if not wanted or wanted[step[1]] then
			local before = Builder.stats.parts
			step[2]()
			table.insert(report, { step[1], Builder.stats.parts - before })
			if options.verbose then
				print(string.format("[HanbitCity] %-14s %6d parts", step[1], Builder.stats.parts - before))
			end
			if options.onStep then
				options.onStep(step[1])
			end
		end
	end
	root:SetAttribute("Version", HanbitCity.VERSION)
	root:SetAttribute("Seed", seed)
	root:SetAttribute("PartCount", Builder.stats.parts)
	root.Parent = parent
	return root, report
end

return HanbitCity
