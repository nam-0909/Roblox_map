--[[
	강변과 연결부: 강변도로, 한빛대교(아치교), 아리랑교, 수로 홍예교, 한강공원 느낌의 강변 공원,
	남산 공원(숲·옆길), 해안도로
]]

local Root = script.Parent.Parent
local Builder = require(Root.Core.Builder)
local Palette = require(Root.Core.Palette)
local Text = require(Root.Core.Text)
local Modern = require(Root.Kit.Modern)
local Nature = require(Root.Kit.Nature)
local Props = require(Root.Kit.Props)
local Fortress = require(Root.Kit.Fortress)
local Layout = require(Root.World.Layout)
local Streets = require(Root.World.Streets)
local Terrain = require(Root.World.Terrain)
local Fill = require(Root.World.Fill)

local Riverside = {}
local V3 = Vector3.new
local Mat = Enum.Material
local Y = Layout.Y

local function road(parent, x0, x1, z0, z1, along)
	Builder.bigSlab(parent, x0, x1, z0, z1, Y.road, 1.4, Palette.asphalt, Mat.Asphalt, { Name = "Road" })
	local w = along == "x" and (z1 - z0) or (x1 - x0)
	if along == "x" then
		Streets.markSegment(parent, "x", z0, z1, x0 + 8, x1 - 8, w)
	else
		Streets.markSegment(parent, "z", x0, x1, z0 + 8, z1 - 8, w)
	end
end

------------------------------------------------------------------------
-- 다리: 경사로 + 상판 + 난간 (+ 아치)
------------------------------------------------------------------------
local function bridge(parent, name, x0, x1, deckY, o)
	o = o or {}
	local model = Builder.model(parent, name)
	local R = Layout.river
	local rn0, rn1 = Layout.riversideNorth.z0, R.z0
	local rs0, rs1 = R.z1, Layout.riversideSouth.z1
	local W = x1 - x0
	local cx = (x0 + x1) / 2
	local top = deckY
	-- 경사로
	Builder.wedge(
		model,
		V3(W, top - Y.road, rn1 - rn0),
		CFrame.new(cx, Y.road + (top - Y.road) / 2, (rn0 + rn1) / 2),
		Palette.asphalt,
		Mat.Asphalt
	)
	Builder.wedge(
		model,
		V3(W, top - Y.road, rs1 - rs0),
		CFrame.new(cx, Y.road + (top - Y.road) / 2, (rs0 + rs1) / 2) * CFrame.Angles(0, math.pi, 0),
		Palette.asphalt,
		Mat.Asphalt
	)
	-- 상판과 거더
	Builder.slab(model, x0, x1, R.z0, R.z1, top, 1.8, Palette.asphalt, Mat.Asphalt, { Name = "Deck" })
	Builder.slab(model, x0 + 3, x1 - 3, R.z0, R.z1, top - 1.8, 3, o.girder or Palette.concrete, Mat.Concrete)
	-- 교각
	local span = R.z1 - R.z0
	local n = o.piers or 3
	for k = 1, n do
		local z = R.z0 + span * k / (n + 1)
		Builder.box(
			model,
			V3(W * 0.6, top - 4.8 - Y.riverBed, 6),
			CFrame.new(cx, (top - 4.8 + Y.riverBed) / 2, z),
			Palette.concrete,
			Mat.Concrete
		)
	end
	-- 난간 (경사로 포함)
	for _, sx in { -1, 1 } do
		local x = cx + sx * (W / 2 - 0.6)
		Builder.box(model, V3(1.2, 2.6, span), CFrame.new(x, top + 1.3, (R.z0 + R.z1) / 2), Palette.concrete, Mat.Concrete)
		Builder.beam(model, V3(x, Y.road + 1.3, rn0), V3(x, top + 1.3, rn1), 1.2, 2.6, Palette.concrete, Mat.Concrete)
		Builder.beam(model, V3(x, top + 1.3, rs0), V3(x, Y.road + 1.3, rs1), 1.2, 2.6, Palette.concrete, Mat.Concrete)
		for z = R.z0 + 15, R.z1 - 10, 40 do
			Props.streetLamp(model, V3(x - sx * 0.6, top, z), V3(-sx, 0, 0), false)
		end
	end
	-- 차선
	local marks = Builder.folder(model, "Markings")
	if W >= 40 then
		for _, dx in { -0.75, 0.75 } do
			Builder.box(
				marks,
				V3(0.6, 0.1, span),
				CFrame.new(cx + dx, top + 0.05, (R.z0 + R.z1) / 2),
				Palette.laneYellow,
				Mat.SmoothPlastic,
				{ CastShadow = false, CanCollide = false }
			)
		end
		for _, dx in { -W / 4, W / 4 } do
			for z = R.z0 + 4, R.z1 - 10, 14 do
				Builder.box(
					marks,
					V3(0.6, 0.1, 6),
					CFrame.new(cx + dx, top + 0.05, z + 3),
					Palette.laneWhite,
					Mat.SmoothPlastic,
					{ CastShadow = false, CanCollide = false }
				)
			end
		end
	end
	-- 아치 (가운데 경간)
	if o.arch then
		local za, zb = R.z0 + span * 0.2, R.z1 - span * 0.2
		local rise = o.arch
		local seg = 14
		for _, sx in { -1, 1 } do
			local x = cx + sx * (W / 2 + 1.5)
			local prev
			for k = 0, seg do
				local t = k / seg
				local z = za + (zb - za) * t
				local y = top + rise * 4 * t * (1 - t)
				local p = V3(x, y, z)
				if prev then
					Builder.beam(model, prev, p, 2.4, 2.4, o.archColor or Palette.busBlue, Mat.Metal)
				end
				if k > 0 and k < seg then
					Builder.beam(model, V3(x, top, z), p, 0.35, 0.35, Palette.white, Mat.Metal, { CanCollide = false })
				end
				prev = p
			end
			Builder.box(model, V3(3, 3, 3), CFrame.new(x, top + 1, za), Palette.concrete, Mat.Concrete)
			Builder.box(model, V3(3, 3, 3), CFrame.new(x, top + 1, zb), Palette.concrete, Mat.Concrete)
		end
		-- 아치를 잇는 가로보
		for _, t in { 0.35, 0.5, 0.65 } do
			local z = za + (zb - za) * t
			local y = top + rise * 4 * t * (1 - t)
			Builder.beam(model, V3(cx - W / 2 - 1.5, y, z), V3(cx + W / 2 + 1.5, y, z), 1.2, 1.2, o.archColor or Palette.busBlue, Mat.Metal)
		end
	end
	if o.sign then
		-- 난간 바깥쪽 이름판
		for _, sx in { -1, 1 } do
			local plaque = Builder.box(
				model,
				V3(0.6, 2.4, 14),
				CFrame.new(cx + sx * (W / 2 + 0.3), top + 1.3, R.z0 + 10),
				Palette.granite,
				Mat.Granite
			)
			Text.surface(
				plaque,
				o.sign,
				{ face = sx < 0 and Enum.NormalId.Left or Enum.NormalId.Right, color = Palette.boardBlack, ppu = 16 }
			)
		end
	end
	return model
end

------------------------------------------------------------------------
-- 강변 공원 띠 (자전거길 + 벚나무 + 벤치)
------------------------------------------------------------------------
local function parkStrip(parent, x0, x1, z0, z1, rng, gaps, riverSouth)
	local model = Builder.model(parent, "RiversidePark")
	local mid = (z0 + z1) / 2
	local function blocked(x)
		for _, g in gaps do
			if x > g[1] - 4 and x < g[2] + 4 then
				return true
			end
		end
		return false
	end
	local segs = {}
	local prev = x0
	for _, g in gaps do
		if g[1] > prev then
			table.insert(segs, { prev, g[1] })
		end
		prev = math.max(prev, g[2])
	end
	table.insert(segs, { prev, x1 })
	for _, sgm in segs do
		Builder.bigSlab(
			model,
			sgm[1],
			sgm[2],
			mid - 3.5,
			mid + 3.5,
			Y.ground + 0.25,
			0.5,
			Color3.fromRGB(150, 86, 70),
			Mat.Asphalt,
			{ CastShadow = false }
		)
	end
	-- riverSouth = 강이 공원 띠의 남쪽에 있음 (북쪽 강변)
	local landZ = riverSouth and z0 + 5 or z1 - 5
	local waterZ = riverSouth and z1 - 4 or z0 + 4
	local benchYaw = riverSouth and math.pi or 0
	local k = 0
	for x = x0 + 12, x1 - 12, 26 do
		if not blocked(x) then
			k += 1
			Nature.tree(model, V3(x, Y.ground, landZ), k % 3 == 0 and "zelkova" or "cherry", rng, 0.95)
			if k % 4 == 0 then
				Props.bench(model, CFrame.new(x + 10, Y.ground, waterZ) * CFrame.Angles(0, benchYaw, 0))
			end
			if k % 3 == 1 then
				Props.streetLamp(model, V3(x + 13, Y.ground, waterZ + (riverSouth and 2 or -2)), V3(0, 0, riverSouth and -1 or 1), false)
			end
		end
	end
	return model
end

------------------------------------------------------------------------
function Riverside.build(root, rng)
	local model = Builder.model(root, "Riverside")
	local R = Layout.river
	local N = Layout.namsan
	local roads = Builder.folder(model, "Roads")

	-- 남산 옆길 + 강변북로 동쪽 구간 + 해안도로 + 강변남로 서쪽·동쪽 구간
	road(roads, 346, 380, Layout.boulevard.z1, Layout.northRiverRoad.z0, "z")
	road(roads, 346, Layout.coastRoad.x0, Layout.northRiverRoad.z0, Layout.northRiverRoad.z1, "x")
	road(roads, Layout.coastRoad.x0, Layout.coastRoad.x1, Layout.coastRoad.z0, Layout.northRiverRoad.z1, "z")
	road(roads, Layout.gyeongju.x0, Layout.south.x0, Layout.southRiverRoad.z0, Layout.southRiverRoad.z1, "x")
	road(roads, Layout.south.x1, Layout.coastSouth.x0, Layout.southRiverRoad.z0, Layout.southRiverRoad.z1, "x")

	-- 다리
	local Bm, Ba = Layout.bridges.main, Layout.bridges.arirang
	bridge(model, "HanbitBridge", Bm.x0, Bm.x1, 8, { arch = 46, piers = 3, sign = "한빛대교" })
	bridge(model, "ArirangBridge", Ba.x0, Ba.x1, 7, { piers = 4, girder = Palette.concreteDark })

	-- 수로 위 돌 홍예교 (서쪽 강변 ↔ 경주 쪽)
	local C = Layout.channel
	local hx = -1120
	local hz = (C.z0 + C.z1) / 2
	local span = C.z1 - C.z0 + 16
	local hcf = CFrame.new(hx, Y.riverBed, hz) * CFrame.Angles(0, math.pi / 2, 0)
	local stoneBridge = Builder.model(model, "StoneArchBridge")
	Fortress.archWall(stoneBridge, hcf, {
		width = span,
		height = 1.4 - Y.riverBed,
		depth = 12,
		arches = { { x = -36, w = 15, spring = 1.5 }, { x = 0, w = 17, spring = 1.5 }, { x = 36, w = 15, spring = 1.5 } },
		color = Palette.graniteWarm,
		material = Mat.Granite,
	})
	for _, sx in { -1, 1 } do
		Builder.box(stoneBridge, V3(1, 2.2, span), CFrame.new(hx + sx * 5.5, 1.4 + 1.1, hz), Palette.granite, Mat.Granite)
	end

	-- 강변 공원 (남북 양쪽)
	local rn, rs = Layout.riversideNorth, Layout.riversideSouth
	local gaps = { { Bm.x0, Bm.x1 }, { Ba.x0, Ba.x1 }, { -790, -760 }, { 1050, 1100 } }
	parkStrip(model, R.x0, 1060, rn.z0, rn.z1, rng, gaps, true)
	parkStrip(model, R.x0, 1060, rs.z0, rs.z1, rng, gaps, false)
	-- 서쪽 강변 공원의 편의점 (한강 라면 편의점 느낌)
	Modern.kiosk(model, CFrame.new(-1060, Y.ground, 150) * CFrame.Angles(0, -math.pi / 2, 0), "라면 편의점")
	Modern.kiosk(model, CFrame.new(-1060, Y.ground, 360) * CFrame.Angles(0, -math.pi / 2, 0), "편의점 24시")

	-- 서쪽 강변 숲 (수로 양쪽)
	local westAvoid = {
		{ x0 = -1250, x1 = -1150, z0 = 120, z1 = 200 },
		{ x0 = -1135, x1 = -1105, z0 = 190, z1 = 330 },
		{ x0 = -1250, x1 = -1225, z0 = 190, z1 = 330 },
		{ x0 = -1075, x1 = -1045, z0 = 132, z1 = 168 },
		{ x0 = -1075, x1 = -1045, z0 = 342, z1 = 378 },
	}
	Fill.trees(model, { x0 = -1225, x1 = -1006, z0 = 126, z1 = 204 }, 22, { "zelkova", "pine", "cherry" }, rng, westAvoid)
	Fill.trees(model, { x0 = -1225, x1 = -1006, z0 = 316, z1 = 396 }, 22, { "zelkova", "pine", "cherry" }, rng, westAvoid)

	-- 남산 숲
	local namsan = Builder.model(model, "NamsanForest")
	local avoid = {
		{ x0 = N.peakX - 66, x1 = N.peakX + 66, z0 = N.peakZ - 46, z1 = N.peakZ + 46 },
		{ x0 = 420, x1 = 460, z0 = 25, z1 = 55 },
	}
	local function wallNear(x, z)
		-- 한양도성 남산 구간과 겹치지 않게
		local pts = { { 400, 80 }, { 500, 40 }, { 600, 5 }, { 700, -25 }, { 800, -75 }, { 900, -190 }, { 990, -315 } }
		for i = 1, #pts - 1 do
			local ax, az, bx, bz = pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2]
			local dx, dz = bx - ax, bz - az
			local t = math.clamp(((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz), 0, 1)
			local px, pz = ax + dx * t, az + dz * t
			if (x - px) ^ 2 + (z - pz) ^ 2 < 12 * 12 then
				return true
			end
		end
		return false
	end
	local placed = 0
	for _ = 1, 400 do
		if placed >= 130 then
			break
		end
		local x, z = rng:range(N.x0 + 12, N.x1 - 12), rng:range(N.z0 + 30, N.z1 - 6)
		local ok = not wallNear(x, z)
		for _, r in avoid do
			if Layout.inside(x, z, r) then
				ok = false
			end
		end
		local h = Terrain.surface(x, z)
		if ok and h > 3 then
			Nature.tree(
				namsan,
				V3(x, h - 0.4, z),
				rng:chance(0.55) and "pine" or (rng:chance(0.5) and "maple" or "zelkova"),
				rng,
				rng:range(1.0, 1.35)
			)
			placed += 1
		end
	end
	-- 남산 아래 둘레길 벤치
	for i = 0, 5 do
		Props.bench(namsan, CFrame.new(395, Y.ground, -300 + i * 60) * CFrame.Angles(0, -math.pi / 2, 0))
	end
	-- 한강 유람선 (다리·섬을 피한 자리)
	local boats = Builder.folder(model, "Boats")
	for k, b in { { -520, 300, -1 }, { 240, 205, 1 }, { 640, 290, -1 } } do
		Props.cruiseBoat(
			boats,
			CFrame.new(b[1], Y.water, b[2]) * CFrame.Angles(0, b[3] * math.pi / 2, 0),
			"한빛 유람선 " .. k .. "호"
		)
	end
	return model
end

return Riverside
