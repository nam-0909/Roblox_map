--[[
	북쪽 구역: 서촌(빌라·상가·한옥·독립공원), 북촌 한옥마을, 한빛대로
]]

local Root = script.Parent.Parent
local Builder = require(Root.Core.Builder)
local Palette = require(Root.Core.Palette)
local Text = require(Root.Core.Text)
local Hanok = require(Root.Kit.Hanok)
local Modern = require(Root.Kit.Modern)
local Props = require(Root.Kit.Props)
local Layout = require(Root.World.Layout)
local Streets = require(Root.World.Streets)
local Fill = require(Root.World.Fill)
local Gates = require(Root.Landmarks.Gates)
local Credits = require(Root.Data.Credits)
local Names = require(Root.Data.Names)

local North = {}
North.JEJU_CELL_X0 = 884
local V3 = Vector3.new
local Mat = Enum.Material
local Y = Layout.Y

local function villaOrShop(parent, lot, rng)
	local W = math.min(lot.w - 1.5, 36)
	local D = math.min(lot.d - 2, 28)
	if rng:chance(0.5) then
		Modern.villa(parent, lot.cf, { W = W, D = D, floors = rng:int(3, 4) }, rng)
	else
		Modern.shop(parent, lot.cf, { W = W, D = D, floors = rng:int(2, 4) }, rng)
	end
end

------------------------------------------------------------------------
-- 서촌
------------------------------------------------------------------------
function North.seochon(root, rng)
	local S = Layout.seochon
	local model = Builder.model(root, "Seochon")
	local park = { i = 3, j = 2 }
	local hanokCells = { ["1,1"] = true, ["2,1"] = true }
	local cells = Streets.district(model, {
		x0 = S.x0,
		x1 = S.x1,
		z0 = S.z0,
		z1 = S.z1,
		xBlocks = S.xBlocks,
		zBlocks = S.zBlocks,
		base = "asphalt",
	})
	for _, cell in cells do
		local key = cell.i .. "," .. cell.j
		if cell.i == park.i and cell.j == park.j then
			-- 독립공원
			local pm = Builder.model(model, "DongnipPark")
			Builder.slab(pm, cell.x0 + 3, cell.x1 - 3, cell.z0 + 3, cell.z1 - 3, Y.walk + 0.1, 0.3, Palette.grass, Mat.Grass)
			Builder.slab(pm, cell.x0 + 3, cell.x1 - 3, -706, -694, Y.walk + 0.25, 0.3, Palette.graniteWarm, Mat.Slate)
			Builder.slab(pm, -706, -694, cell.z0 + 3, cell.z1 - 3, Y.walk + 0.25, 0.3, Palette.graniteWarm, Mat.Slate)
			local D = Layout.landmarks.dongnimmun
			Builder.slab(pm, D.x - 30, D.x + 30, D.z - 22, D.z + 46, Y.walk + 0.4, 0.4, Palette.granite, Mat.Slate)
			Gates.dongnimmun(pm, CFrame.new(D.x, Y.walk + 0.4, D.z) * CFrame.Angles(0, math.pi, 0))
			Text.infoBoard(pm, CFrame.new(D.x + 24, Y.walk + 0.4, D.z + 40) * CFrame.Angles(0, math.pi, 0), Credits.byId.dongnimmun)
			Fill.trees(
				pm,
				{ x0 = cell.x0 + 8, x1 = cell.x1 - 8, z0 = cell.z0 + 8, z1 = cell.z1 - 8 },
				18,
				{ "zelkova", "ginkgo", "pine" },
				rng,
				{
					{ x0 = D.x - 36, x1 = D.x + 36, z0 = D.z - 28, z1 = D.z + 52 },
					{ x0 = cell.x0, x1 = cell.x1, z0 = -710, z1 = -690 },
					{ x0 = -710, x1 = -690, z0 = cell.z0, z1 = cell.z1 },
				},
				Y.walk + 0.2
			)
			for i = 0, 3 do
				Props.bench(pm, CFrame.new(cell.x0 + 20 + i * 14, Y.walk + 0.4, -710))
			end
		elseif hanokCells[key] then
			Fill.hanokBlock(model, cell, rng, { W = 56, D = 60, density = 0.8 })
		else
			local _, inner = Fill.buildings(model, cell, rng, { depth = 28, minW = 22, maxW = 36, gap = 1.2 }, function(lot)
				villaOrShop(model, lot, rng)
			end)
			Fill.courtyard(model, inner, rng, rng:chance(0.5) and "parking" or "zelkova")
			Fill.parkedCars(model, cell, rng, 0.2)
			Streets.clutter(model, cell, rng, { spacing = 34 })
		end
	end
	-- 골목 전봇대 (동서 도로 몇 줄)
	for _, z in { -788, -608 } do
		Fill.poles(model, V3(-1200, Y.walk, z), V3(-820, Y.walk, z), 36, rng, V3(1, 0, 0))
	end
	Fill.poles(model, V3(-1018, Y.walk, -930), V3(-1018, Y.walk, -430), 36, rng, V3(0, 0, 1))
	return model
end

------------------------------------------------------------------------
-- 북촌 한옥마을 (돌길 골목)
------------------------------------------------------------------------
local function hanokCafe(parent, lot, rng)
	local m = Builder.model(parent, "HanokCafe")
	local bays = math.max(2, math.floor((lot.w - 6) / 8))
	local _, top = Hanok.hall(m, lot.cf, {
		bays = bays,
		depthBays = 2,
		bay = 8,
		depthBay = 7,
		colH = 9,
		platformH = 1.2,
		platformMargin = 1.6,
		roofStyle = rng:chance(0.5) and "hipgable" or "gable",
		overhang = 3.2,
		roofSegments = 2,
		walls = "doors",
		lite = true,
	})
	local set = rng:pick(Palette.signSets)
	local names = {
		"전통찻집",
		"한옥카페",
		"한복대여",
		"공방",
		"떡집",
		"기념품",
		"게스트하우스",
		"갤러리",
		"한과",
		"전통주",
	}
	Text.sign(m, lot.cf * CFrame.new(0, 7.2, -7 - 1.6 - 0.8), V3(math.min(14, bays * 8 - 2), 2.2, 0.4), rng:pick(names), {
		bg = Palette.woodDark,
		color = Palette.hanji,
		ppu = 18,
	})
	if rng:chance(0.5) then
		Builder.box(m, V3(4, 3, 0.3), lot.cf * CFrame.new(bays * 4 - 2, 1.5, -10.5), set.bg, Mat.SmoothPlastic)
	end
	return m, top
end

function North.bukchon(root, rng)
	local B = Layout.bukchon
	local model = Builder.model(root, "Bukchon")
	local H = Layout.heunginjimun.cell
	local cells = Streets.district(model, {
		x0 = B.x0,
		x1 = B.x1,
		z0 = B.z0,
		z1 = B.z1,
		xBlocks = B.xBlocks,
		zBlocks = B.zBlocks,
		base = "stone",
		blockColor = Palette.stonePave,
		blockMaterial = Mat.Cobblestone,
		skipCells = function(cell)
			return cell.x0 == H.x0 and cell.z0 == H.z0
		end,
	})
	for _, cell in cells do
		if cell.x0 == H.x0 and cell.z0 == H.z0 then
			continue
		end
		if cell.x0 == North.JEJU_CELL_X0 and cell.j == 1 then
			continue -- 제주 돌담 귤밭 (Districts/Busan)
		end
		if cell.j <= 2 then
			-- 산 쪽: 한옥 살림집이 빽빽한 골목
			Fill.hanokBlock(model, cell, rng, { W = 52, D = 47, density = 0.75 })
		else
			-- 큰길 쪽: 한옥 찻집·공방 거리 + 가운데 마당
			local _, inner = Fill.buildings(model, cell, rng, { depth = 22, minW = 24, maxW = 34, gap = 2 }, function(lot)
				if rng:chance(0.62) then
					hanokCafe(model, lot, rng)
				else
					Modern.shop(model, lot.cf, { W = lot.w - 2, D = 20, floors = 2, floorH = 9 }, rng)
				end
			end)
			Fill.courtyard(model, inner, rng, "persimmon")
			Streets.clutter(model, cell, rng, { spacing = 36, stone = true })
		end
	end
	-- 골목 가로등 (전통 등 모양 대신 낮은 가로등)
	for _, x in { 487, 617, 747, 877 } do
		for z = -930, -440, 70 do
			if not (x == 617 and z > -575) and not (x == 747 and z > -575) then
				Props.streetLamp(model, V3(x, Y.road, z), V3(1, 0, 0), false)
			end
		end
	end
	Text.infoBoard(model, CFrame.new(372, Y.walk, -428) * CFrame.Angles(0, math.pi, 0), Credits.byId.bukchon)
	return model
end

------------------------------------------------------------------------
-- 한빛대로: 서쪽 화성 성문에서 동쪽 해안도로까지 이어지는 넓은 동서 대로
------------------------------------------------------------------------
function North.boulevard(root, rng)
	local Bv = Layout.boulevard
	local model = Builder.model(root, "Boulevard")
	Builder.bigSlab(model, Bv.x0, Bv.x1, Bv.z0, Bv.z1, Y.road, 1.4, Palette.asphalt, Mat.Asphalt, { Name = "Road" })
	local marks = Builder.folder(model, "Markings")
	-- 남북 도로와 만나는 교차로 (북쪽 구역 + 도심 구역의 x 틈)
	local crossings = {}
	local function addGaps(blocks, x0, x1)
		for _, g in Streets.gaps(blocks, x0, x1) do
			table.insert(crossings, g)
		end
	end
	addGaps(Layout.seochon.xBlocks, Layout.seochon.x0, Layout.seochon.x1)
	addGaps(Layout.bukchon.xBlocks, Layout.bukchon.x0, Layout.bukchon.x1)
	addGaps(Layout.downtown.xBlocks, Layout.downtown.x0, Layout.downtown.x1)
	table.insert(crossings, { -40, 40 })
	table.insert(crossings, { 346, 380 })
	table.sort(crossings, function(a, b)
		return a[1] < b[1]
	end)
	local merged = {}
	for _, g in crossings do
		local last = merged[#merged]
		if last and g[1] <= last[2] + 2 then
			last[2] = math.max(last[2], g[2])
		else
			table.insert(merged, { g[1], g[2] })
		end
	end
	local prev = Bv.x0
	for _, g in merged do
		Streets.markSegment(marks, "x", Bv.z0, Bv.z1, prev + 8, g[1] - 8, Bv.z1 - Bv.z0)
		if g[2] - g[1] >= 20 then
			Streets.crosswalk(marks, "x", Bv.z0, Bv.z1, g[1] - 4.5)
			Streets.crosswalk(marks, "x", Bv.z0, Bv.z1, g[2] + 4.5)
		end
		prev = g[2]
	end
	Streets.markSegment(marks, "x", Bv.z0, Bv.z1, prev + 8, Bv.x1 - 8, Bv.z1 - Bv.z0)
	-- 광화문 앞 횡단보도 (광장 ↔ 궁궐)
	for _, x in { -30, -18, -6, 6, 18, 30 } do
		Builder.box(
			marks,
			V3(5, 0.1, Bv.z1 - Bv.z0 - 6),
			CFrame.new(x, Y.road + 0.06, (Bv.z0 + Bv.z1) / 2),
			Palette.laneWhite,
			Mat.SmoothPlastic,
			{ CastShadow = false, CanCollide = false }
		)
	end
	-- 버스·택시·승용차 (정지 차량 = 엄폐물)
	local laneZ = { Bv.z0 + 8, Bv.z0 + 20, Bv.z1 - 20, Bv.z1 - 8 }
	for x = Bv.x0 + 60, Bv.x1 - 60, 44 do
		if math.abs(x) > 60 and rng:chance(0.45) then
			local li = rng:int(1, 4)
			local yaw = li <= 2 and -math.pi / 2 or math.pi / 2
			local cf = CFrame.new(x + rng:range(-8, 8), Y.road, laneZ[li]) * CFrame.Angles(0, yaw, 0)
			local r = rng:next()
			if r < 0.18 then
				Props.bus(model, cf, rng:pick({ Palette.busBlue, Palette.busGreen, Palette.busRed }), tostring(rng:int(100, 799)))
			elseif r < 0.4 then
				Props.taxi(model, cf, rng)
			else
				Props.car(model, cf, rng)
			end
		end
	end
	-- 버스 정류장 + 가로수
	for i, x in { -1100, -700, -480, 160, 300 } do
		Props.busStop(model, CFrame.new(x, Y.walk, Bv.z1 + 4), Names.busStops[i])
	end
	return model
end

return North
