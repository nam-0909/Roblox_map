--[[
	성곽: 수원 화성(서쪽 경계) + 한양도성(북쪽 능선, 남산)
	화성 성벽은 맵의 서쪽 경계 역할을 하고, 성벽 위 회곽도는 저격 포인트가 된다.
]]

local Root = script.Parent.Parent
local Builder = require(Root.Core.Builder)
local Palette = require(Root.Core.Palette)
local Text = require(Root.Core.Text)
local Fortress = require(Root.Kit.Fortress)
local Hanok = require(Root.Kit.Hanok)
local Nature = require(Root.Kit.Nature)
local Layout = require(Root.World.Layout)
local Terrain = require(Root.World.Terrain)
local Credits = require(Root.Data.Credits)

local Walls = {}
local V3 = Vector3.new
local Mat = Enum.Material
local Y = Layout.Y

local WALL_H = 22
local function ground(x, z)
	return math.max(Y.walk, Terrain.height(x, z))
end

function Walls.hwaseong(root, rng)
	local model = Builder.model(root, "Hwaseong")
	local x = Layout.wallX
	local opts = { height = WALL_H, thickness = 12, outward = 1, inner = true, parapet = { unit = 9, color = Palette.brickGrey } }
	-- outward = 1 : 남쪽(+Z)으로 진행할 때 오른쪽 = 서쪽(바깥)
	local gateZ = (Layout.boulevard.z0 + Layout.boulevard.z1) / 2
	local C = Layout.channel
	local segments = {
		{ -1090, gateZ - 46 },
		{ gateZ + 46, C.z0 - 6 },
		{ C.z1 + 6, 1250 },
	}
	for _, seg in segments do
		local pts = {}
		local n = math.max(1, math.ceil((seg[2] - seg[1]) / 22))
		for k = 0, n do
			local z = seg[1] + (seg[2] - seg[1]) * k / n
			table.insert(pts, V3(x, 0, z))
		end
		Fortress.pathWall(model, pts, ground, opts)
	end

	-- 치(雉): 성벽 바깥으로 튀어나온 방어 시설
	for _, z in { -820, -560, -120, 520, 860 } do
		local gy = ground(x, z)
		Builder.box(model, V3(16, WALL_H + 2, 22), CFrame.new(x - 12, gy + WALL_H / 2 - 1, z), Palette.granite, Mat.Cobblestone)
		Fortress.parapet(model, CFrame.new(x - 19.2, gy + WALL_H, z), 22, { unit = 7, color = Palette.brickGrey })
	end

	-- 성벽 위로 오르는 경사로 (마도)
	for _, z in { -700, -60, 600, 1000 } do
		Builder.wedge(
			model,
			V3(12, WALL_H, 46),
			CFrame.new(x + 12, Y.walk + WALL_H / 2, z) * CFrame.Angles(0, 0, 0),
			Palette.granite,
			Mat.Cobblestone
		)
	end

	-- 팔달문형 성문 (한빛대로 서쪽 끝, 밖을 향해 서쪽을 바라봄)
	local gcf = CFrame.new(x, Y.walk, gateZ) * CFrame.Angles(0, math.pi / 2, 0)
	Fortress.gate(model, gcf, {
		name = "Paldalmun",
		width = 92,
		depth = 40,
		height = WALL_H,
		arches = { { x = 0, w = 20, spring = 11 } },
		hall = { bays = 5, depthBays = 2, bay = 14, colH = 12, twoStory = true, roofStyle = "hip", japsang = 5 },
		sign = "八達門",
	})
	-- 굳게 닫힌 성문 (맵 밖으로 나가지 못함)
	Builder.box(model, V3(1.2, 20, 20), CFrame.new(x - 14, Y.walk + 10, gateZ), Palette.woodDark, Mat.Wood)
	-- 바깥 옹성
	Fortress.ongseong(model, V3(x - 20, Y.walk, gateZ), 44, math.pi * 0.5, math.pi * 1.5, { height = 18, outward = -1 })

	-- 화홍문: 7칸 홍예 수문 위 누각 (물길이 성 안으로 들어오는 곳)
	local hz = (C.z0 + C.z1) / 2
	local span = (C.z1 - C.z0) + 12
	local arches = {}
	for k = -3, 3 do
		table.insert(arches, { x = k * 14.2, w = 11.2, spring = 7.5 })
	end
	local hcf = CFrame.new(x, Y.riverBed, hz) * CFrame.Angles(0, math.pi / 2, 0)
	local hwModel = Builder.model(model, "Hwahongmun")
	Fortress.archWall(hwModel, hcf, { width = span, height = WALL_H + Y.walk - Y.riverBed - 6, depth = 26, arches = arches })
	local deckY = Y.riverBed + WALL_H + Y.walk - Y.riverBed - 6
	Hanok.hall(hwModel, CFrame.new(x, deckY, hz) * CFrame.Angles(0, -math.pi / 2, 0), {
		bays = 3,
		depthBays = 2,
		bay = 11,
		colH = 10,
		palace = true,
		platformH = 0.8,
		platformMargin = 2,
		walls = "open",
		raisedFloor = 0.1,
		roofStyle = "hipgable",
		japsang = 3,
		sign = "華虹門",
	})
	for _, sz in { -1, 1 } do
		Builder.box(hwModel, V3(26, 1.6, 0.8), CFrame.new(x, deckY + 0.8, hz + sz * (span / 2 - 0.4)), Palette.brickGrey, Mat.Brick)
	end

	-- 방화수류정 (화홍문 북쪽 성벽 안쪽의 정자) + 용연
	local bz = C.z0 - 40
	Builder.box(model, V3(34, WALL_H, 30), CFrame.new(x + 21, Y.walk + WALL_H / 2, bz), Palette.granite, Mat.Cobblestone)
	local pav = CFrame.new(x + 21, Y.walk + WALL_H, bz) * CFrame.Angles(0, -math.pi / 2, 0)
	Hanok.hall(model, pav, {
		name = "Banghwasuryujeong",
		bays = 3,
		depthBays = 2,
		bay = 9,
		colH = 9,
		palace = true,
		platformH = 0.8,
		walls = "open",
		raisedFloor = 0.1,
		roofStyle = "hipgable",
		japsang = 3,
		sign = "訪花隨柳亭",
	})
	Hanok.hall(model, pav * CFrame.new(0, 0, -16) * CFrame.Angles(0, math.pi / 2, 0), {
		name = "Wing",
		bays = 1,
		depthBays = 1,
		bay = 9,
		colH = 8,
		palace = true,
		platformH = 0.8,
		walls = "open",
		roofStyle = "hipgable",
	})
	Builder.cylY(
		model,
		0.4,
		36,
		CFrame.new(x + 60, Y.walk + 0.1, bz - 20),
		Palette.water,
		Mat.Glass,
		{ Transparency = 0.2, CanCollide = false }
	)
	Builder.cylY(model, 1.2, 38, CFrame.new(x + 60, Y.walk - 0.3, bz - 20), Palette.granite, Mat.Cobblestone)
	Builder.cylY(model, 2, 9, CFrame.new(x + 60, Y.walk + 1, bz - 20), Palette.grass, Mat.Grass)
	Nature.tree(model, V3(x + 60, Y.walk + 2, bz - 20), "pine", rng, 0.8)
	Text.infoBoard(model, CFrame.new(x + 46, Y.walk, bz + 22) * CFrame.Angles(0, -math.pi / 2, 0), Credits.byId.hwaseong)
	return model
end

-- 한양도성: 북쪽 산 능선과 남산을 따라가는 성곽
function Walls.hanyang(root)
	local model = Builder.model(root, "Hanyangdoseong")
	local opts = { height = 16, thickness = 9, outward = -1, segment = 26, parapet = { unit = 10, color = Palette.granite } }
	local ridge = {
		V3(-1240, 0, -1075),
		V3(-950, 0, -1120),
		V3(-650, 0, -1150),
		V3(-320, 0, -1160),
		V3(0, 0, -1172),
		V3(320, 0, -1160),
		V3(620, 0, -1168),
		V3(860, 0, -1175),
		V3(1040, 0, -1110),
	}
	Fortress.pathWall(model, ridge, function(x, z)
		return Terrain.height(x, z)
	end, opts)
	-- 남산 구간 (숭례문 쪽에서 정상을 지나 동쪽으로)
	local namsan = {
		V3(400, 0, 80),
		V3(500, 0, 40),
		V3(600, 0, 5),
		V3(700, 0, -25),
		V3(800, 0, -75),
		V3(900, 0, -190),
		V3(990, 0, -315),
	}
	Fortress.pathWall(model, namsan, function(x, z)
		return math.max(Y.walk, Terrain.height(x, z))
	end, { height = 12, thickness = 8, outward = 1, segment = 20, parapet = { unit = 9 } })
	Text.infoBoard(
		model,
		CFrame.new(560, Terrain.height(560, 4) + 0.2, 4) * CFrame.Angles(0, math.rad(-20), 0),
		Credits.byId.hanyangdoseong
	)
	return model
end

return Walls
