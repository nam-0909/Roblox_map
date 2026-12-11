--[[
	동쪽 해안: 감천문화마을(언덕 위 파스텔 마을), 광안리식 해변 산책로, 항구(컨테이너·크레인·화물선·등대),
	해운대식 북쪽 해변, 제주 돌담 귤밭과 돌하르방
]]

local Root = script.Parent.Parent
local Builder = require(Root.Core.Builder)
local Palette = require(Root.Core.Palette)
local Text = require(Root.Core.Text)
local Modern = require(Root.Kit.Modern)
local Nature = require(Root.Kit.Nature)
local Props = require(Root.Kit.Props)
local Layout = require(Root.World.Layout)
local Streets = require(Root.World.Streets)
local Terrain = require(Root.World.Terrain)
local Credits = require(Root.Data.Credits)

local Busan = {}
local V3 = Vector3.new
local Mat = Enum.Material
local Y = Layout.Y

------------------------------------------------------------------------
-- 감천문화마을
------------------------------------------------------------------------
function Busan.gamcheon(root, rng)
	local G = Layout.gamcheon
	local model = Builder.model(root, "Gamcheon")
	local D, Wz = 11, 13
	local stairZ = {}
	for k = 1, 4 do
		stairZ[k] = G.z0 + (G.z1 - G.z0) * k / 5
	end
	local function nearStair(z)
		for _, sz in stairZ do
			if math.abs(z - sz) < 10 then
				return true
			end
		end
		return false
	end
	local houses = 0
	local vx, vz = G.viewX, (G.z0 + G.z1) / 2
	for x = G.x0 + 14, G.x1 - 10, 16 do
		for z = G.z0 + 10, G.z1 - 10, 15 do
			local viewpoint = math.abs(x - vx) < 22 and math.abs(z - vz) < 24
			if not nearStair(z) and not viewpoint and rng:chance(0.9) then
				local back = Terrain.surface(x + D / 2, z)
				local front = Terrain.surface(x - D / 2, z)
				local floorY = math.max(back, front, Y.walk) + 0.2
				local low = math.min(front, back)
				-- 축대
				Builder.box(
					model,
					V3(D + 2, floorY - low + 3, Wz + 1),
					CFrame.new(x, (floorY + low - 3) / 2, z),
					Palette.concrete,
					Mat.Concrete
				)
				local cf = CFrame.new(x, floorY, z) * CFrame.Angles(0, math.pi / 2, 0)
				Modern.smallHouse(model, cf, { W = Wz, D = D, H = rng:range(7.5, 11) }, rng)
				houses += 1
			end
		end
	end
	-- 오르막 계단 골목 (알록달록한 계단)
	for k, z in stairZ do
		local prev
		for x = G.x0, G.x1, 12 do
			local p = V3(x, math.max(Terrain.surface(x, z), Y.walk) + 0.6, z)
			if prev then
				Builder.beam(model, prev, p, 5, 1.2, Palette.pastels[(k + math.floor(x / 12)) % #Palette.pastels + 1], Mat.SmoothPlastic)
			end
			prev = p
		end
	end
	-- 꼭대기 전망대
	local vy = 0
	for _, c in { { -10, -17 }, { 10, -17 }, { -10, 17 }, { 10, 17 }, { 0, 0 } } do
		vy = math.max(vy, Terrain.surface(vx + c[1], vz + c[2]))
	end
	vy += 1
	Builder.box(model, V3(20, 1, 34), CFrame.new(vx, vy, vz), Palette.woodLight, Mat.WoodPlanks)
	Builder.box(model, V3(1, 26, 34), CFrame.new(vx - 10, vy - 12, vz), Palette.concrete, Mat.Concrete)
	for _, sz in { -1, 1 } do
		Builder.box(model, V3(20, 0.4, 0.4), CFrame.new(vx, vy + 3, vz + sz * 17), Palette.metal, Mat.Metal)
	end
	Builder.box(model, V3(0.4, 0.4, 34), CFrame.new(vx + 10, vy + 3, vz), Palette.metal, Mat.Metal)
	Text.infoBoard(model, CFrame.new(vx - 4, vy + 0.5, vz - 12) * CFrame.Angles(0, math.pi / 2, 0), Credits.byId.gamcheon)
	local sign = Builder.box(model, V3(1, 5, 30), CFrame.new(G.x0 + 4, Y.walk + 2.5, G.z0 + 30), Palette.white, Mat.SmoothPlastic)
	Text.surface(sign, "감천문화마을", { face = Enum.NormalId.Left, color = Palette.dancheongBlue, ppu = 14 })
	return model, houses
end

------------------------------------------------------------------------
-- 남쪽 해안: 해안도로 + 광안리식 해변 산책로
------------------------------------------------------------------------
function Busan.coast(root, rng)
	local model = Builder.model(root, "SouthCoast")
	local C, P = Layout.coastSouth, Layout.promenade
	Builder.bigSlab(model, C.x0, C.x1, C.z0, C.z1, Y.road, 1.4, Palette.asphalt, Mat.Asphalt, { Name = "Road" })
	Streets.markSegment(model, "z", C.x0, C.x1, Layout.bridges.gwangan.rampS + 8, C.z1 - 8, C.x1 - C.x0)
	-- 산책로 + 모래사장
	local walkX1 = P.x0 + 20
	Builder.slab(model, P.x0, walkX1, P.z0, P.z1, Y.walk, 1.2, Palette.sidewalk, Mat.Brick)
	Builder.slab(model, walkX1, P.x1, P.z0, P.z1, 0.4, 1, Palette.sand, Mat.Sand)
	local colors = { Palette.busRed, Palette.tankYellow, Palette.busBlue, Palette.busGreen, Palette.tarpOrange, Palette.white }
	for z = P.z0 + 20, P.z1 - 20, 26 do
		Nature.tree(model, V3(P.x0 + 4, Y.walk, z), "pine", rng, 0.9)
		Props.streetLamp(model, V3(walkX1 - 1.5, Y.walk, z + 13), V3(-1, 0, 0), true)
		if rng:chance(0.55) then
			Props.parasol(model, V3(rng:range(walkX1 + 10, P.x1 - 10), 0.4, z + rng:range(-6, 6)), rng:pick(colors))
		end
		if rng:chance(0.3) then
			Props.bench(model, CFrame.new(walkX1 - 4, Y.walk, z) * CFrame.Angles(0, -math.pi / 2, 0))
		end
	end
	Props.lifeguardTower(model, CFrame.new(P.x1 - 18, 0.4, 620) * CFrame.Angles(0, -math.pi / 2, 0))
	Props.lifeguardTower(model, CFrame.new(P.x1 - 18, 0.4, 820) * CFrame.Angles(0, -math.pi / 2, 0))
	local beachSign = Builder.box(model, V3(24, 4, 1), CFrame.new(P.x0 + 30, Y.walk + 10, 450), Palette.white, Mat.SmoothPlastic)
	Text.surface(beachSign, "광안리 해변 GWANGALLI", { face = Enum.NormalId.Back, color = Palette.busBlue, ppu = 12 })
	Text.surface(beachSign, "광안리 해변 GWANGALLI", { face = Enum.NormalId.Front, color = Palette.busBlue, ppu = 12 })
	for _, sx in { -10, 10 } do
		Builder.box(model, V3(0.6, 10, 0.6), CFrame.new(P.x0 + 30 + sx, Y.walk + 5, 450), Palette.metal, Mat.Metal)
	end
	return model
end

------------------------------------------------------------------------
-- 항구
------------------------------------------------------------------------
local function lighthouse(parent, pos, color)
	local m = Builder.model(parent, "Lighthouse")
	local segs = { { 0, 9 }, { 8, 8 }, { 16, 7 }, { 24, 6.4 }, { 30, 6.4 } }
	for i = 1, #segs - 1 do
		local a, b = segs[i], segs[i + 1]
		Builder.cylY(m, b[1] - a[1], (a[2] + b[2]) / 2, CFrame.new(pos + V3(0, (a[1] + b[1]) / 2, 0)), color, Mat.SmoothPlastic)
	end
	Builder.cylY(m, 0.8, 9, CFrame.new(pos + V3(0, 30.4, 0)), Palette.white, Mat.Metal)
	Builder.cylY(m, 4, 5.2, CFrame.new(pos + V3(0, 32.8, 0)), Color3.fromRGB(200, 230, 240), Mat.Glass, { Transparency = 0.3 })
	Builder.ball(m, 2.4, pos + V3(0, 32.8, 0), Color3.fromRGB(255, 240, 180), Mat.Neon)
	Builder.cylY(m, 1.4, 6, CFrame.new(pos + V3(0, 35.5, 0)), color, Mat.SmoothPlastic)
	return m
end

function Busan.port(root, rng)
	local Pt = Layout.port
	local model = Builder.model(root, "Port")
	Builder.bigSlab(model, Pt.x0, Pt.x1, Pt.z0, Pt.z1, Y.walk, 1.4, Palette.concrete, Mat.Concrete, { Name = "Apron" })
	-- 노란 안전선 (부두 끝)
	Builder.box(
		model,
		V3(1, 0.1, Pt.z1 - Pt.z0),
		CFrame.new(Pt.x1 - 3, Y.walk + 0.05, (Pt.z0 + Pt.z1) / 2),
		Palette.laneYellow,
		Mat.SmoothPlastic,
		{ CastShadow = false, CanCollide = false }
	)
	-- 안벽 크레인 3기 (붐이 바다 쪽)
	for i, z in { 950, 1045, 1140 } do
		Props.crane(
			model,
			CFrame.new(Pt.x1 - 30, Y.walk, z) * CFrame.Angles(0, -math.pi / 2, 0),
			i == 2 and Color3.fromRGB(40, 110, 190) or Color3.fromRGB(200, 50, 40)
		)
	end
	-- 컨테이너 야적장 (줄 사이 통로 = 엄폐물 미로)
	local yard = Builder.folder(model, "ContainerYard")
	local row = 0
	for x = 905, 1080, 10 do
		row += 1
		if row % 4 ~= 0 then
			for z = 930, 1150, 46 do
				if rng:chance(0.85) then
					local stack = rng:int(1, 3)
					for s = 0, stack - 1 do
						Props.container(yard, CFrame.new(x, Y.walk + s * 8.6, z + 22), rng:pick(Palette.containerColors), true)
					end
				end
			end
		end
	end
	-- 창고
	Modern.warehouse(
		model,
		CFrame.new(866, Y.walk, 960) * CFrame.Angles(0, -math.pi / 2, 0),
		{ W = 90, D = 50, H = 28, label = "한빛항 HANBIT PORT" },
		rng
	)
	Modern.warehouse(
		model,
		CFrame.new(866, Y.walk, 1080) * CFrame.Angles(0, -math.pi / 2, 0),
		{ W = 90, D = 50, H = 24, label = "물류센터" },
		rng
	)
	-- 정박한 컨테이너선
	local ship = Builder.model(model, "ContainerShip")
	local sx, sz0, sz1 = 1216, 935, 1150
	local len = sz1 - sz0
	Builder.box(ship, V3(44, 22, len), CFrame.new(sx, -3, (sz0 + sz1) / 2), Color3.fromRGB(30, 50, 80), Mat.Metal)
	Builder.box(ship, V3(44.4, 3, len + 0.4), CFrame.new(sx, -12.5, (sz0 + sz1) / 2), Color3.fromRGB(170, 40, 40), Mat.Metal)
	Builder.wedge(ship, V3(44, 22, 26), CFrame.new(sx, -3, sz0 - 13), Color3.fromRGB(30, 50, 80), Mat.Metal)
	Builder.box(ship, V3(36, 30, 18), CFrame.new(sx, 23, sz1 - 14), Palette.white, Mat.Metal)
	Builder.box(ship, V3(37, 4, 19), CFrame.new(sx, 34, sz1 - 14), Palette.glassDark, Mat.Glass)
	Builder.box(ship, V3(5, 12, 5), CFrame.new(sx, 44, sz1 - 18), Palette.busRed, Mat.Metal)
	for z = sz0 + 14, sz1 - 34, 22 do
		local h = rng:int(2, 4)
		for s = 0, h - 1 do
			for _, dx in { -12, 0, 12 } do
				Props.container(ship, CFrame.new(sx + dx, 8 + s * 8.6, z), rng:pick(Palette.containerColors), false)
			end
		end
	end
	local nameBoard = Builder.box(ship, V3(0.4, 3, 40), CFrame.new(sx - 22.3, 3, sz0 + 40), Color3.fromRGB(30, 50, 80), Mat.Metal)
	Text.surface(nameBoard, "HANBIT STAR", { face = Enum.NormalId.Left, color = Palette.white, ppu = 10 })
	-- 방파제 + 빨간·하얀 등대
	for _, b in { { Pt.z0 + 4, Palette.busRed }, { Pt.z1 - 6, Palette.white } } do
		Builder.slab(model, Layout.seaX, Layout.seaX + 150, b[1] - 6, b[1] + 6, Y.walk + 1, 18, Palette.concrete, Mat.Concrete)
		lighthouse(model, V3(Layout.seaX + 144, Y.walk + 1, b[1]), b[2])
	end
	Text.infoBoard(model, CFrame.new(Pt.x0 + 70, Y.walk, Pt.z0 + 10) * CFrame.Angles(0, math.pi, 0), Credits.byId.busanport)
	return model
end

------------------------------------------------------------------------
-- 북쪽 해변 (해운대 느낌) + 제주 코너
------------------------------------------------------------------------
local function basaltWall(parent, a, b, rng)
	local d = b - a
	local len = d.Magnitude
	local n = math.max(1, math.floor(len / 5.5))
	local cf = Builder.lookAlong((a + b) / 2, d)
	for k = 0, n - 1 do
		local z = -len / 2 + (k + 0.5) * (len / n)
		local h = rng:range(3.2, 4.4)
		Builder.box(
			parent,
			V3(rng:range(2, 2.8), h, len / n + 0.3),
			cf * CFrame.new(rng:range(-0.2, 0.2), h / 2, z) * CFrame.Angles(0, rng:range(-0.06, 0.06), 0),
			Palette.basalt,
			Mat.Basalt
		)
	end
end

function Busan.northBeach(root, rng)
	local B = Layout.beach
	local model = Builder.model(root, "Haeundae")
	local colors =
		{ Palette.busRed, Palette.tankYellow, Palette.busBlue, Palette.busGreen, Palette.tarpOrange, Palette.white, Palette.cherry }
	for z = -780, 120, 24 do
		for _ = 1, 2 do
			if rng:chance(0.6) then
				Props.parasol(model, V3(rng:range(B.x0 + 14, B.x1 - 14), 0.4, z + rng:range(-8, 8)), rng:pick(colors))
			end
		end
	end
	for _, z in { -600, -300, 0 } do
		Props.lifeguardTower(model, CFrame.new(B.x1 - 14, 0.4, z) * CFrame.Angles(0, -math.pi / 2, 0))
	end
	local sign = Builder.box(model, V3(1, 4, 26), CFrame.new(B.x0 + 4, 7, -200), Palette.white, Mat.SmoothPlastic)
	Text.surface(sign, "해운대 해수욕장 HAEUNDAE", { face = Enum.NormalId.Right, color = Palette.busBlue, ppu = 12 })
	Text.surface(sign, "해운대 해수욕장 HAEUNDAE", { face = Enum.NormalId.Left, color = Palette.busBlue, ppu = 12 })
	for _, dz in { -11, 11 } do
		Builder.box(model, V3(0.6, 9, 0.6), CFrame.new(B.x0 + 4, 4.5, -200 + dz), Palette.metal, Mat.Metal)
	end

	-- 제주 코너: 해변 북쪽 끝 현무암 바위 + 돌하르방
	local jeju = Builder.model(model, "JejuShore")
	for _ = 1, 26 do
		local s = rng:range(3, 8)
		Builder.box(
			jeju,
			V3(s, s * rng:range(0.4, 0.8), s * rng:range(0.7, 1.2)),
			CFrame.new(rng:range(B.x0 + 20, B.x1 + 20), rng:range(-1, 1), rng:range(B.z0 + 10, -830))
				* CFrame.Angles(rng:range(-0.3, 0.3), rng:range(0, 3), rng:range(-0.3, 0.3)),
			Palette.basalt,
			Mat.Basalt
		)
	end
	for _, z in { -900, -870, -840 } do
		Props.dolHareubang(jeju, CFrame.new(B.x0 + 8, 0.4, z) * CFrame.Angles(0, math.pi / 2, 0))
	end
	return model
end

-- 제주 돌담 귤밭 (북촌 동쪽 끝 블록)
function Busan.jejuOrchard(root, rng, cell)
	local model = Builder.model(root, "JejuOrchard")
	local x0, x1, z0, z1 = cell.x0 + 4, cell.x1 - 4, cell.z0 + 4, cell.z1 - 4
	Builder.slab(model, x0, x1, z0, z1, Y.walk + 0.1, 0.3, Color3.fromRGB(120, 92, 70), Mat.Ground)
	local gate = (x0 + x1) / 2
	basaltWall(model, V3(x0, Y.walk, z0), V3(gate - 5, Y.walk, z0), rng)
	basaltWall(model, V3(gate + 5, Y.walk, z0), V3(x1, Y.walk, z0), rng)
	basaltWall(model, V3(x1, Y.walk, z0), V3(x1, Y.walk, z1), rng)
	basaltWall(model, V3(x1, Y.walk, z1), V3(x0, Y.walk, z1), rng)
	basaltWall(model, V3(x0, Y.walk, z1), V3(x0, Y.walk, z0), rng)
	for x = x0 + 12, x1 - 50, 14 do
		for z = z0 + 14, z1 - 10, 14 do
			Nature.tree(model, V3(x, Y.walk + 0.2, z), "tangerine", rng, 0.8)
		end
	end
	-- 제주 초가 두 채 (현무암 벽 + 둥근 띠 지붕)
	for _, z in { z0 + 26, z1 - 30 } do
		local cf = CFrame.new(x1 - 26, Y.walk + 0.2, z)
		Builder.box(model, V3(26, 7, 14), cf * CFrame.new(0, 3.5, 0), Palette.basalt, Mat.Basalt)
		Builder.box(model, V3(5, 5.6, 0.4), cf * CFrame.new(-4, 2.8, -7.1), Palette.woodDark, Mat.Wood)
		local thatch = Color3.fromRGB(176, 150, 96)
		Builder.box(model, V3(28, 2.4, 10), cf * CFrame.new(0, 8.6, 0), thatch, Mat.Grass)
		Builder.wedge(model, V3(28, 2.6, 3), cf * CFrame.new(0, 8.5, -6.5), thatch, Mat.Grass)
		Builder.wedge(model, V3(28, 2.6, 3), cf * CFrame.new(0, 8.5, 6.5) * CFrame.Angles(0, math.pi, 0), thatch, Mat.Grass)
		for _, dx in { -9, 0, 9 } do
			Builder.box(model, V3(0.3, 0.3, 16.5), cf * CFrame.new(dx, 9.9, 0), Palette.woodDark, Mat.Fabric)
		end
	end
	for _, dx in { -9, 9 } do
		Props.dolHareubang(model, CFrame.new(gate + dx, Y.walk, z0 - 2))
	end
	Text.infoBoard(model, CFrame.new(gate - 22, Y.walk, z0 - 2), Credits.byId.dolhareubang)
	return model
end

return Busan
