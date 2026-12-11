--[[
	남쪽 구역: 아파트 단지, 전통시장, 포장마차 먹자골목, 강남 오피스 지구, 중앙버스정류장
	(롯데월드타워 블록과 석촌호수 블록은 Landmarks/Towers 가 채운다)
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
local Names = require(Root.Data.Names)

local South = {}
local V3 = Vector3.new
local Mat = Enum.Material
local Y = Layout.Y

------------------------------------------------------------------------
-- 아파트 단지: 남향 판상형 동 3열 × 3줄 + 놀이터 + 주차
------------------------------------------------------------------------
local function apartments(parent, cell, rng, firstNumber, brand)
	local model = Builder.model(parent, "ApartmentComplex")
	local inset = 10
	local x0, x1, z0, z1 = cell.x0 + inset, cell.x1 - inset, cell.z0 + inset, cell.z1 - inset
	local accent = rng:pick({ Palette.aptAccent, Color3.fromRGB(60, 140, 110), Color3.fromRGB(170, 80, 70), Color3.fromRGB(90, 90, 150) })
	local cols = math.max(1, math.floor((x1 - x0 + 16) / (80 + 16)))
	local W = (x1 - x0 - (cols - 1) * 16) / cols
	local rows = math.max(1, math.floor((z1 - z0) / 58))
	local floors = rng:int(14, 24)
	local n = firstNumber
	for r = 0, rows - 1 do
		local zc = z0 + 21 + r * 58
		for c = 0, cols - 1 do
			local xc = x0 + W / 2 + c * (W + 16)
			Modern.apartment(model, CFrame.new(xc, Y.walk, zc) * CFrame.Angles(0, math.pi, 0), {
				W = W,
				D = 20,
				floors = floors + rng:int(-2, 2),
				number = n,
				brand = brand,
				accent = accent,
			}, rng)
			n += 1
		end
		-- 동 사이 공간: 놀이터 또는 주차
		local gz = zc + 10 + 14
		if gz < z1 - 6 then
			if r == 0 then
				Props.playground(model, CFrame.new((x0 + x1) / 2, Y.walk, gz))
				Nature.tree(model, V3(x0 + 10, Y.walk, gz), "zelkova", rng, 0.9)
				Nature.tree(model, V3(x1 - 10, Y.walk, gz), "zelkova", rng, 0.9)
			else
				for k = 0, math.floor((x1 - x0 - 20) / 10) do
					if rng:chance(0.45) then
						Props.car(model, CFrame.new(x0 + 10 + k * 10, Y.walk, gz + rng:range(-1, 1)), rng)
					end
				end
			end
		end
	end
	-- 단지 울타리(산울타리) + 정문 간판
	local midX = (cell.x0 + cell.x1) / 2
	local e = 4
	Nature.hedge(model, CFrame.new((cell.x0 + e + midX - 12) / 2, Y.walk, cell.z0 + e), midX - 12 - cell.x0 - e, 2.6)
	Nature.hedge(model, CFrame.new((midX + 12 + cell.x1 - e) / 2, Y.walk, cell.z0 + e), cell.x1 - e - midX - 12, 2.6)
	Nature.hedge(model, CFrame.new(midX, Y.walk, cell.z1 - e), cell.x1 - cell.x0 - 2 * e, 2.6)
	Nature.hedge(
		model,
		CFrame.new(cell.x0 + e, Y.walk, (cell.z0 + cell.z1) / 2) * CFrame.Angles(0, math.pi / 2, 0),
		cell.z1 - cell.z0 - 2 * e,
		2.6
	)
	Nature.hedge(
		model,
		CFrame.new(cell.x1 - e, Y.walk, (cell.z0 + cell.z1) / 2) * CFrame.Angles(0, math.pi / 2, 0),
		cell.z1 - cell.z0 - 2 * e,
		2.6
	)
	for _, sx in { -1, 1 } do
		Builder.box(model, V3(2, 10, 2), CFrame.new(midX + sx * 11, Y.walk + 5, cell.z0 + e), Palette.graniteDark, Mat.Granite)
	end
	Text.sign(model, CFrame.new(midX, Y.walk + 11, cell.z0 + e), V3(26, 3, 1), brand, { bg = accent, both = true, ppu = 14 })
	return model
end

------------------------------------------------------------------------
-- 전통시장: 지붕 덮인 두 줄 아케이드 + 좌판
------------------------------------------------------------------------
local function market(parent, cell, rng)
	local model = Builder.model(parent, "Market")
	local x0, x1 = cell.x0 + 8, cell.x1 - 8
	local aisles = { cell.z0 + 62, cell.z1 - 62 }
	local goods = {
		Color3.fromRGB(230, 60, 40),
		Color3.fromRGB(250, 170, 30),
		Color3.fromRGB(110, 170, 60),
		Color3.fromRGB(240, 230, 200),
		Color3.fromRGB(150, 90, 50),
		Color3.fromRGB(220, 120, 160),
		Color3.fromRGB(60, 120, 200),
	}
	for _, az in aisles do
		-- 바닥, 지붕, 늑재
		Builder.slab(model, x0, x1, az - 8, az + 8, Y.walk + 0.1, 0.3, Palette.sidewalkGrey, Mat.Concrete)
		Builder.box(
			model,
			V3(x1 - x0, 0.5, 30),
			CFrame.new((x0 + x1) / 2, Y.walk + 17, az),
			Color3.fromRGB(210, 225, 230),
			Mat.Glass,
			{ Transparency = 0.5, CastShadow = false }
		)
		for x = x0, x1, 20 do
			for _, sz in { -1, 1 } do
				Builder.box(model, V3(1, 17, 1), CFrame.new(x, Y.walk + 8.5, az + sz * 15), Palette.metalDark, Mat.Metal)
			end
			Builder.box(model, V3(1, 1, 31), CFrame.new(x, Y.walk + 16.5, az), Palette.metalDark, Mat.Metal)
		end
		-- 아케이드 입구 간판
		for _, gx in { x0, x1 } do
			Text.sign(
				model,
				CFrame.new(gx, Y.walk + 13.5, az) * CFrame.Angles(0, math.pi / 2, 0),
				V3(24, 4, 0.8),
				Names.market[1],
				{ bg = Palette.busRed, both = true, ppu = 14 }
			)
		end
		-- 좌판 (양쪽 줄)
		for _, side in { -1, 1 } do
			local zc = az + side * 13
			for x = x0 + 9, x1 - 9, 15 do
				-- 정면(로컬 -Z)이 통로 쪽: 북쪽 줄은 남쪽을, 남쪽 줄은 북쪽을 본다
				local cf = CFrame.new(x, Y.walk, zc) * CFrame.Angles(0, side < 0 and math.pi or 0, 0)
				Builder.box(model, V3(13, 3, 4), cf * CFrame.new(0, 1.5, -2.5), Palette.woodLight, Mat.WoodPlanks)
				Builder.box(model, V3(13, 9, 1), cf * CFrame.new(0, 4.5, 4.5), Palette.concrete, Mat.Concrete)
				Builder.box(
					model,
					V3(14, 0.4, 7),
					cf * CFrame.new(0, 9.5, -1.5) * CFrame.Angles(-0.25, 0, 0),
					rng:pick(Palette.signSets).bg,
					Mat.Fabric
				)
				for k = -1, 1 do
					Builder.box(model, V3(3.2, 1.2, 2.4), cf * CFrame.new(k * 4, 3.6, -2.5), rng:pick(goods), Mat.SmoothPlastic)
				end
				Text.sign(
					model,
					cf * CFrame.new(0, 7.6, 3.9),
					V3(9, 1.6, 0.3),
					rng:pick(Names.market),
					{ bg = Palette.white, color = Palette.busRed, ppu = 18 }
				)
			end
		end
	end
	-- 시장 바깥 상가
	local mid = (cell.z0 + cell.z1) / 2
	for x = x0 + 12, x1 - 12, 30 do
		Modern.shop(model, CFrame.new(x, Y.walk, cell.z0 + 22), { W = 28, D = 26, floors = rng:int(2, 3) }, rng)
		Modern.shop(
			model,
			CFrame.new(x, Y.walk, cell.z1 - 22) * CFrame.Angles(0, math.pi, 0),
			{ W = 28, D = 26, floors = rng:int(2, 3) },
			rng
		)
	end
	-- 가운데 짐 부리는 골목
	for _ = 1, 12 do
		Builder.box(
			model,
			V3(rng:range(2, 4), rng:range(1.5, 3), rng:range(2, 4)),
			CFrame.new(rng:range(x0 + 10, x1 - 10), Y.walk + 1, mid + rng:range(-8, 8)),
			rng:pick(goods),
			Mat.Cardboard
		)
	end
	return model
end

------------------------------------------------------------------------
-- 먹자골목: 네온 간판 상가 + 가운데 포장마차 거리
------------------------------------------------------------------------
local function foodAlley(parent, cell, rng)
	local model = Builder.model(parent, "FoodAlley")
	local _, inner = Fill.buildings(model, cell, rng, { depth = 30, minW = 20, maxW = 30, gap = 1 }, function(lot)
		Modern.shop(model, lot.cf, {
			W = lot.w - 1,
			D = 28,
			floors = rng:int(3, 5),
			neon = true,
			groundNames = Names.night,
			sides = lot.corner,
		}, rng)
	end)
	Builder.slab(model, inner.x0, inner.x1, inner.z0, inner.z1, Y.walk + 0.1, 0.3, Palette.asphaltLight, Mat.Asphalt)
	local cz = (inner.z0 + inner.z1) / 2
	local k = 0
	for x = inner.x0 + 12, inner.x1 - 12, 22 do
		k += 1
		Props.pojangmacha(model, CFrame.new(x, Y.walk + 0.2, cz - 14) * CFrame.Angles(0, math.pi, 0), rng, rng:pick(Names.night))
		Props.pojangmacha(model, CFrame.new(x, Y.walk + 0.2, cz + 14), rng, rng:pick(Names.night))
	end
	-- 골목을 가로지르는 전구 줄
	for x = inner.x0 + 20, inner.x1 - 20, 30 do
		local a, b = V3(x, Y.walk + 16, inner.z0 + 1), V3(x, Y.walk + 16, inner.z1 - 1)
		Props.wire(model, a, b, 3)
		for t = 0.15, 0.86, 0.14 do
			local p = a:Lerp(b, t) - V3(0, 3 * (1 - (2 * t - 1) ^ 2), 0)
			Builder.ball(
				model,
				0.8,
				p - V3(0, 0.5, 0),
				rng:pick({ Palette.tankYellow, Palette.cherry, Palette.white }),
				Mat.Neon,
				{ CanCollide = false }
			)
		end
	end
	return model
end

------------------------------------------------------------------------
function South.build(root, rng)
	local S = Layout.south
	local model = Builder.model(root, "SouthCity")
	local lakeCell = function(c)
		return c.i == 4 and c.j == 2
	end
	local lotteCell = function(c)
		return c.i == 5 and c.j == 2
	end
	local spec = {
		x0 = S.x0,
		x1 = S.x1,
		z0 = S.z0,
		z1 = S.z1,
		xBlocks = S.xBlocks,
		zBlocks = S.zBlocks,
		base = "asphalt",
	}
	local cells = Streets.district(model, spec)
	local aptNo = { 101, 201, 301, 401, 501 }
	local aptK = 0
	for _, cell in cells do
		local i, j = cell.i, cell.j
		local props = true
		if lakeCell(cell) or lotteCell(cell) then
			props = lakeCell(cell) and false or true
		elseif i == 1 or (i == 2 and j == 3) or (i == 5 and j == 3) then
			aptK += 1
			apartments(model, cell, rng, aptNo[aptK] or 101, Names.apartments[(aptK - 1) % #Names.apartments + 1])
			props = false
		elseif i == 2 and j == 1 then
			market(model, cell, rng)
		elseif i == 2 and j == 2 then
			foodAlley(model, cell, rng)
		elseif (i == 3 and j <= 2) or (j == 1 and i >= 4) then
			-- 강남 오피스 지구 (넓은 보도)
			local _, inner = Fill.buildings(model, cell, rng, { inset = 12, depth = 44, minW = 40, maxW = 60, gap = 4 }, function(lot)
				Modern.office(model, lot.cf, { W = lot.w - 4, D = math.min(42, lot.d - 2), floors = rng:int(18, 36), bandEvery = 2 }, rng)
			end)
			Fill.courtyard(model, inner, rng, "ginkgo")
		else
			local _, inner = Fill.buildings(model, cell, rng, { depth = 30, minW = 22, maxW = 34, gap = 1.2 }, function(lot)
				if rng:chance(0.5) then
					Modern.shop(model, lot.cf, { W = lot.w - 1.2, D = 28, floors = rng:int(3, 6), sides = lot.corner }, rng)
				else
					Modern.villa(model, lot.cf, { W = math.min(36, lot.w - 1.5), D = 28, floors = rng:int(4, 5) }, rng)
				end
			end)
			Fill.courtyard(model, inner, rng, rng:chance(0.5) and "parking" or "zelkova")
		end
		if props then
			Streets.sidewalkProps(model, cell, rng, { tree = (i >= 3) and "ginkgo" or "zelkova", spacing = 38 })
		end
		if not lakeCell(cell) and not lotteCell(cell) then
			Fill.parkedCars(model, cell, rng, 0.14)
		end
	end
	Fill.trafficLights(model, spec, 28, rng)

	-- 강남대로 중앙버스전용차로 + 중앙정류장
	local bus = Builder.model(model, "MedianBusStation")
	for _, x in { -20, -9, 9, 20 } do
		Builder.box(
			bus,
			V3(0.6, 0.1, S.z1 - S.z0 - 60),
			CFrame.new(x, Y.road + 0.07, (S.z0 + S.z1) / 2),
			Palette.busBlue,
			Mat.SmoothPlastic,
			{ CastShadow = false, CanCollide = false }
		)
	end
	for i, zc in { 560, 1020 } do
		Builder.slab(bus, -8, 8, zc - 30, zc + 30, Y.walk, 1, Palette.sidewalkGrey, Mat.Concrete)
		Props.busStop(bus, CFrame.new(-3.5, Y.walk, zc - 12) * CFrame.Angles(0, math.pi / 2, 0), i == 1 and "강남역" or "석촌호수")
		Props.busStop(bus, CFrame.new(3.5, Y.walk, zc + 12) * CFrame.Angles(0, -math.pi / 2, 0), i == 1 and "강남역" or "석촌호수")
		Props.bus(bus, CFrame.new(-14.5, Y.road, zc + 20), Palette.busBlue, "740")
		Props.bus(bus, CFrame.new(14.5, Y.road, zc - 24) * CFrame.Angles(0, math.pi, 0), Palette.busGreen, "3412")
	end
	Props.subwayEntrance(model, CFrame.new(66, Y.walk, 848), 2, "강남역")
	Props.subwayEntrance(model, CFrame.new(66, Y.walk, 455), 2, "한빛시장")
	return model
end

return South
