--[[
	도심: 상가·오피스 블록, 청계천(파낸 물길 + 산책로 + 징검다리), 한빛광장, 시청 광장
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
local Fill = require(Root.World.Fill)
local Credits = require(Root.Data.Credits)
local Names = require(Root.Data.Names)

local Downtown = {}
local V3 = Vector3.new
local Mat = Enum.Material
local Y = Layout.Y

local function line(parent, x0, x1, z0, z1, color)
	Builder.box(
		parent,
		V3(x1 - x0, 0.1, z1 - z0),
		CFrame.new((x0 + x1) / 2, Y.road + 0.05, (z0 + z1) / 2),
		color or Palette.laneWhite,
		Mat.SmoothPlastic,
		{
			CastShadow = false,
			CanCollide = false,
			CanQuery = false,
		}
	)
end

-- 흰 점선 (along = "x" 면 동서 방향)
local function dashes(parent, along, c, s0, s1)
	local s = s0
	while s + 6 < s1 do
		if along == "x" then
			line(parent, s, s + 6, c - 0.3, c + 0.3)
		else
			line(parent, c - 0.3, c + 0.3, s, s + 6)
		end
		s += 14
	end
end

------------------------------------------------------------------------
-- 청계천
------------------------------------------------------------------------
local function cheonggyecheon(parent, rng, bridgesX)
	local S = Layout.stream
	local model = Builder.model(parent, "Cheonggyecheon")
	local floor = -13
	local walkTop = -10
	local waterTop = -11
	local wz0, wz1 = S.z0 + 8, S.z1 - 8
	local len = S.x1 - S.x0
	local cx = (S.x0 + S.x1) / 2
	-- 석축 벽
	for _, z in { S.z0 + 0.6, S.z1 - 0.6 } do
		Builder.box(model, V3(len, Y.road - floor, 1.2), CFrame.new(cx, (Y.road + floor) / 2, z), Palette.granite, Mat.Cobblestone)
	end
	Builder.box(
		model,
		V3(1.2, Y.road - floor, S.z1 - S.z0),
		CFrame.new(S.x0 + 0.6, (Y.road + floor) / 2, (S.z0 + S.z1) / 2),
		Palette.granite,
		Mat.Cobblestone
	)
	Builder.box(
		model,
		V3(1.2, Y.road - floor, S.z1 - S.z0),
		CFrame.new(S.x1 - 0.6, (Y.road + floor) / 2, (S.z0 + S.z1) / 2),
		Palette.granite,
		Mat.Cobblestone
	)
	-- 양쪽 산책로 + 물길
	Builder.slab(model, S.x0 + 1.2, S.x1 - 1.2, S.z0 + 1.2, wz0, walkTop, walkTop - floor, Palette.graniteWarm, Mat.Slate)
	Builder.slab(model, S.x0 + 1.2, S.x1 - 1.2, wz1, S.z1 - 1.2, walkTop, walkTop - floor, Palette.graniteWarm, Mat.Slate)
	Builder.slab(model, S.x0 + 1.2, S.x1 - 1.2, wz0, wz1, floor + 0.3, 0.3, Color3.fromRGB(120, 116, 100), Mat.Pebble)
	Builder.slab(model, S.x0 + 1.2, S.x1 - 1.2, wz0, wz1, waterTop, 0.4, Palette.water, Mat.Glass, {
		Transparency = 0.35,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
		Name = "Water",
	})
	-- 물가 수초
	for _, z in { wz0 + 0.6, wz1 - 0.6 } do
		Builder.box(
			model,
			V3(len - 4, 1.2, 1.2),
			CFrame.new(cx, walkTop + 0.4, z),
			Palette.leafDark,
			Mat.LeafyGrass,
			{ CanCollide = false, CastShadow = false }
		)
	end
	-- 징검다리
	for x = S.x0 + 70, S.x1 - 40, 170 do
		for k = 0, 4 do
			Builder.box(
				model,
				V3(3.2, 1.2, 2.6),
				CFrame.new(x + rng:range(-0.4, 0.4), waterTop + 0.3, wz0 + 1.8 + k * 3.1),
				Palette.graniteWarm,
				Mat.Granite
			)
		end
	end
	-- 거리에서 산책로로 내려가는 계단 (벽을 따라)
	local stairsX = { -940, -700, -470, -230, 150, 290 }
	local steps = 12
	local run = 1.4
	for _, sxp in stairsX do
		for _, side in { -1, 1 } do
			local zWall = side < 0 and S.z0 + 1.2 or S.z1 - 1.2
			local zc = zWall - side * 1.9
			for k = 1, steps do
				local top = walkTop + (Y.road - walkTop) * k / steps
				local x = sxp + (steps - k + 0.5) * run
				Builder.box(model, V3(run + 0.05, top - floor, 3.6), CFrame.new(x, (top + floor) / 2, zc), Palette.granite, Mat.Granite)
			end
		end
	end
	-- 거리 쪽 난간 (다리와 계단 자리는 비움)
	local open = {}
	for _, b in bridgesX do
		table.insert(open, { b[1] - 1, b[2] + 1 })
	end
	for _, sxp in stairsX do
		table.insert(open, { sxp - 1, sxp + steps * run + 1 })
	end
	table.sort(open, function(a, b)
		return a[1] < b[1]
	end)
	local prev = S.x0
	local function rail(x0, x1)
		if x1 - x0 < 2 then
			return
		end
		for _, z in { S.z0 - 0.4, S.z1 + 0.4 } do
			Builder.box(model, V3(x1 - x0, 0.4, 0.4), CFrame.new((x0 + x1) / 2, Y.road + 2.6, z), Palette.metal, Mat.Metal)
			Builder.box(
				model,
				V3(x1 - x0, 2.4, 0.15),
				CFrame.new((x0 + x1) / 2, Y.road + 1.3, z),
				Palette.metalDark,
				Mat.DiamondPlate,
				{ Transparency = 0.5 }
			)
		end
	end
	for _, o in open do
		rail(prev, o[1])
		prev = math.max(prev, o[2])
	end
	rail(prev, S.x1)
	-- 다리 (도로 틈마다)
	for _, b in bridgesX do
		local x0, x1 = b[1], b[2]
		Builder.slab(model, x0, x1, S.z0 - 0.5, S.z1 + 0.5, Y.road, 1.6, Palette.asphalt, Mat.Asphalt, { Name = "Bridge" })
		Builder.slab(model, x0, x1, S.z0, S.z1, Y.road - 1.6, 1, Palette.granite, Mat.Granite)
		if x1 - x0 < 60 then
			for _, x in { x0 + 0.6, x1 - 0.6 } do
				Builder.box(
					model,
					V3(1.2, 2.4, S.z1 - S.z0 + 2),
					CFrame.new(x, Y.road + 1.2, (S.z0 + S.z1) / 2),
					Palette.granite,
					Mat.Granite
				)
			end
		end
	end
	-- 광장 아래 폭포 (청계천이 시작되는 곳)
	local fx = 104 + 1.2
	Builder.box(
		model,
		V3(0.6, Y.road - waterTop - 0.4, S.z1 - S.z0 - 18),
		CFrame.new(fx, (Y.road + waterTop) / 2 - 0.4, (S.z0 + S.z1) / 2),
		Color3.fromRGB(180, 220, 240),
		Mat.Glass,
		{
			Transparency = 0.4,
			CanCollide = false,
			CastShadow = false,
		}
	)
	Text.infoBoard(model, CFrame.new(116, Y.walk, S.roadZ0 - 3) * CFrame.Angles(0, math.pi, 0), Credits.byId.cheonggyecheon)
	return model
end

------------------------------------------------------------------------
-- 한빛광장 (광화문광장 느낌의 보행 광장)
------------------------------------------------------------------------
local function plaza(parent, rng)
	local P = Layout.plaza
	local model = Builder.model(parent, "Plaza")
	Builder.slab(model, P.x0, P.x1, P.z0, P.z1, Y.walk, 1.6, Palette.curb, Mat.Concrete)
	Builder.slab(model, P.x0 + 1, P.x1 - 1, P.z0 + 1, P.z1 - 1, Y.walk + 0.1, 0.3, Palette.graniteWarm, Mat.Slate)
	-- 역사 물길 (서쪽 가장자리)
	Builder.slab(
		model,
		P.x0 + 3,
		P.x0 + 6,
		P.z0 + 8,
		P.z1 - 8,
		Y.walk + 0.18,
		0.3,
		Palette.water,
		Mat.Glass,
		{ Transparency = 0.2, CanCollide = false }
	)
	-- 분수, 화단, 태극기
	Props.fountain(model, CFrame.new(0, Y.walk + 0.2, -300), 9)
	Props.fountain(model, CFrame.new(0, Y.walk + 0.2, -180), 7)
	for _, z in { -330, -270, -210, -160 } do
		for _, x in { -22, 22 } do
			Nature.flowerBed(model, CFrame.new(x, Y.walk + 0.2, z), 8, 12, rng)
		end
	end
	for _, z in { -345, -320, -150 } do
		Text.flag(model, V3(-28, Y.walk + 0.2, z), V3(1, 0, 0), 22)
		Text.flag(model, V3(28, Y.walk + 0.2, z), V3(-1, 0, 0), 22)
	end
	for _, z in { -240, -228 } do
		for _, x in { -16, 0, 16 } do
			Props.planter(model, CFrame.new(x, Y.walk + 0.2, z), 10, rng)
		end
	end
	for k = 0, 5 do
		Nature.tree(model, V3(P.x0 + 4, Y.walk + 0.2, P.z0 + 20 + k * 36), "zelkova", rng, 0.95)
		Nature.tree(model, V3(P.x1 - 4, Y.walk + 0.2, P.z0 + 20 + k * 36), "zelkova", rng, 0.95)
	end
	-- 도시 이름 표지석
	local stone = Builder.box(model, V3(26, 6, 3), CFrame.new(0, Y.walk + 3.2, -146), Palette.granite, Mat.Granite)
	Text.surface(stone, Names.cityName .. "  " .. Names.cityNameEn, { face = Enum.NormalId.Back, color = Palette.boardBlack, ppu = 16 })
	Text.surface(stone, Names.cityName .. "  " .. Names.cityNameEn, { face = Enum.NormalId.Front, color = Palette.boardBlack, ppu = 16 })
	return model
end

------------------------------------------------------------------------
-- 시청 + 잔디 광장
------------------------------------------------------------------------
local function cityHall(parent, cell, rng)
	local model = Builder.model(parent, "CityHall")
	local cx = (cell.x0 + cell.x1) / 2
	-- 잔디 광장 (북쪽 절반)
	Builder.slab(model, cell.x0 + 8, cell.x1 - 8, cell.z0 + 8, cell.z0 + 54, Y.walk + 0.15, 0.3, Palette.grassLight, Mat.Grass)
	-- 석조 본관 (가운데 시계탑)
	local cf = CFrame.new(cx, Y.walk, cell.z1 - 26)
	Builder.lbox(model, cf, V3(0, 18, 0), V3(120, 36, 30), Palette.graniteWarm, Mat.Granite)
	for f = 0, 4 do
		Builder.lbox(model, cf, V3(0, 5 + f * 7, -15.1), V3(112, 3.4, 0.3), Palette.glassWindow, Mat.Glass)
	end
	for k = -6, 6 do
		Builder.lbox(model, cf, V3(k * 9, 18, -15.4), V3(1.4, 34, 0.6), Palette.granite, Mat.Granite)
	end
	Builder.lbox(model, cf, V3(0, 37, 0), V3(124, 2, 34), Palette.graniteDark, Mat.Granite)
	Builder.lbox(model, cf, V3(0, 46, -6), V3(18, 18, 18), Palette.graniteWarm, Mat.Granite)
	Builder.lbox(model, cf, V3(0, 56.5, -6), V3(12, 3, 12), Palette.roofGreen, Mat.Metal)
	local clock =
		Builder.cylY(model, 0.5, 9, cf * CFrame.new(0, 47, -15.3) * CFrame.Angles(math.pi / 2, 0, 0), Palette.white, Mat.SmoothPlastic)
	clock.Name = "Clock"
	Builder.lbox(model, cf, V3(0, 6, -18), V3(30, 1, 6), Palette.graniteDark, Mat.Granite)
	Text.sign(
		model,
		cf * CFrame.new(0, 31, -15.5),
		V3(34, 3.6, 0.4),
		Names.cityName .. "청",
		{ bg = Palette.graniteDark, color = Palette.white, ppu = 14 }
	)
	Text.flag(model, V3(cx - 20, Y.walk, cell.z1 - 46), V3(0, 0, -1), 26)
	Text.flag(model, V3(cx + 20, Y.walk, cell.z1 - 46), V3(0, 0, -1), 26)
	for k = 0, 6 do
		Nature.tree(model, V3(cell.x0 + 14 + k * 34, Y.walk, cell.z0 + 4), "ginkgo", rng, 0.9)
	end
	return model
end

------------------------------------------------------------------------
function Downtown.build(root, rng)
	local Dn = Layout.downtown
	local S = Layout.stream
	local model = Builder.model(root, "Downtown")
	local spec = {
		x0 = Dn.x0,
		x1 = Dn.x1,
		z0 = Dn.z0,
		z1 = Dn.z1,
		xBlocks = Dn.xBlocks,
		zBlocks = Dn.zBlocks,
		base = "asphalt",
		skipMarks = function(axis, g0)
			return (axis == "x" and g0 == S.roadZ0) or (axis == "z" and g0 == -104)
		end,
	}
	local cells = Streets.district(model, spec)
	local marks = Builder.folder(model, "CustomMarkings")

	-- 청계천 양쪽 일방통행로 차선
	local xg = Streets.gaps(Dn.xBlocks, Dn.x0, Dn.x1)
	local prev = Dn.x0
	for _, g in xg do
		dashes(marks, "x", (S.roadZ0 + S.z0) / 2, prev + 6, g[1] - 6)
		dashes(marks, "x", (S.z1 + S.roadZ1) / 2, prev + 6, g[1] - 6)
		prev = g[2]
	end
	-- 중앙대로: 광장 양옆 차로 + 숭례문 남쪽 구간
	for _, c in { -92, -81, -70, -59, -48, 48, 59, 70, 81, 92 } do
		dashes(marks, "z", c, Dn.z0 + 8, Layout.plaza.z1 - 6)
	end
	Streets.markSegment(marks, "z", -104, 104, Layout.sungnyemun.z1 + 10, Dn.zBlocks[4][2] - 6, 208)
	for _, z in { Layout.plaza.z1 + 4, Layout.sungnyemun.z0 - 6 } do
		for _, x in { -96, -84, -72, -60, -48, 48, 60, 72, 84, 96 } do
			Builder.box(
				marks,
				V3(2, 0.1, 7),
				CFrame.new(x, Y.road + 0.06, z),
				Palette.laneWhite,
				Mat.SmoothPlastic,
				{ CastShadow = false, CanCollide = false }
			)
		end
	end
	-- 청계천을 덮는 중앙대로 구간
	Builder.slab(model, -104, 104, S.z0 - 0.5, S.z1 + 0.5, Y.road, 1.6, Palette.asphalt, Mat.Asphalt, { Name = "Road" })

	-- 블록 채우기
	for _, cell in cells do
		local i, j = cell.i, cell.j
		if i == 5 and j == 3 then
			cityHall(model, cell, rng)
		elseif i >= 5 then
			-- 오피스 지구
			local _, inner = Fill.buildings(model, cell, rng, { depth = 40, minW = 34, maxW = 52, gap = 3 }, function(lot)
				local tall = j <= 2
				Modern.office(model, lot.cf, {
					W = lot.w - 3,
					D = math.min(38, lot.d - 2),
					floors = tall and rng:int(14, 30) or rng:int(8, 16),
				}, rng)
			end)
			Fill.courtyard(model, inner, rng, "zelkova")
		else
			-- 상가 거리 (종로·을지로 느낌)
			local _, inner = Fill.buildings(model, cell, rng, { depth = 30, minW = 20, maxW = 32, gap = 1 }, function(lot)
				if lot.corner and rng:chance(0.5) then
					Modern.office(model, lot.cf, { W = lot.w - 2, D = 28, floors = rng:int(6, 12), company = false }, rng)
				else
					Modern.shop(model, lot.cf, { W = lot.w - 1, D = 28, floors = rng:int(3, 6), sides = lot.corner }, rng)
				end
			end)
			Fill.courtyard(model, inner, rng, "parking")
		end
		Streets.sidewalkProps(model, cell, rng, { tree = "ginkgo", spacing = 38 })
		Fill.parkedCars(model, cell, rng, 0.12)
	end
	Fill.trafficLights(model, spec, 24, rng)

	-- 지하철 입구, 버스 정류장
	Props.subwayEntrance(model, CFrame.new(8, Y.walk + 0.2, -335), 1, "한빛광장")
	Props.subwayEntrance(model, CFrame.new(-124, Y.walk, -60) * CFrame.Angles(0, -math.pi / 2, 0), 2, "시청")
	Props.busStop(model, CFrame.new(-106.5, Y.walk, -160) * CFrame.Angles(0, -math.pi / 2, 0), "광화문광장")
	Props.busStop(model, CFrame.new(106.5, Y.walk, 60) * CFrame.Angles(0, math.pi / 2, 0), "숭례문")

	-- 정지 차량 (중앙대로)
	for _, p in { { -80, -200 }, { 70, -300 }, { -60, 50 }, { 30, 80 }, { 90, -120 } } do
		local yaw = p[1] < 0 and math.pi or 0
		if rng:chance(0.4) then
			Props.bus(
				model,
				CFrame.new(p[1], Y.road, p[2]) * CFrame.Angles(0, yaw, 0),
				rng:pick({ Palette.busBlue, Palette.busGreen }),
				tostring(rng:int(100, 799))
			)
		else
			Props.car(model, CFrame.new(p[1], Y.road, p[2]) * CFrame.Angles(0, yaw, 0), rng)
		end
	end

	local bridgesX = {}
	for _, g in xg do
		if g[1] > S.x0 - 1 and g[2] < S.x1 + 1 and g[1] ~= -104 then
			table.insert(bridgesX, g)
		end
	end
	cheonggyecheon(model, rng, bridgesX)
	plaza(model, rng)
	return model
end

return Downtown
