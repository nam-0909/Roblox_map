--[[
	경주 역사공원: 첨성대, 대릉원 고분군, 불국사(석단·청운교·백운교·다보탑·석가탑), 교촌 한옥
]]

local Root = script.Parent.Parent
local Builder = require(Root.Core.Builder)
local Palette = require(Root.Core.Palette)
local Text = require(Root.Core.Text)
local Hanok = require(Root.Kit.Hanok)
local Nature = require(Root.Kit.Nature)
local Props = require(Root.Kit.Props)
local Layout = require(Root.World.Layout)
local Credits = require(Root.Data.Credits)

local Gyeongju = {}
local V3 = Vector3.new
local Mat = Enum.Material
local Y = Layout.Y

local STONE = Palette.graniteWarm

------------------------------------------------------------------------
-- 첨성대: 2단 기단 + 27단 원통 석축 + 남쪽 창 + 정자석
------------------------------------------------------------------------
function Gyeongju.cheomseongdae(parent, pos, rng)
	local m = Builder.model(parent, "Cheomseongdae")
	local mat = Mat.Granite
	Builder.box(m, V3(19, 1.0, 19), CFrame.new(pos + V3(0, 0.5, 0)), STONE, mat)
	Builder.box(m, V3(17.2, 1.0, 17.2), CFrame.new(pos + V3(0, 1.5, 0)), STONE, mat)
	local y = 2
	local courseH = 0.95
	local dBase, dTop = 16.4, 9.6
	local topD
	for k = 0, 26 do
		local t = k / 26
		local d = dTop + (dBase - dTop) * (1 - t) ^ 1.8
		local shade = rng:range(0.93, 1.05)
		local c = Color3.new(math.min(1, STONE.R * shade), math.min(1, STONE.G * shade), math.min(1, STONE.B * shade))
		Builder.cylY(m, courseH, d, CFrame.new(pos + V3(0, y + courseH / 2, 0)), c, mat)
		-- 남쪽 창 (13~15단)
		if k == 13 then
			Builder.box(m, V3(3.2, courseH * 3, 0.6), CFrame.new(pos + V3(0, y + courseH * 1.5, d / 2 - 0.2)), Palette.black, Mat.Slate)
			Builder.box(m, V3(3.8, 0.4, 1.2), CFrame.new(pos + V3(0, y - 0.1, d / 2)), STONE, mat)
		end
		y += courseH
		topD = d
	end
	-- 정자석 (井 모양 두 겹)
	local a = topD * 0.28
	for layer = 0, 1 do
		for _, s in { -1, 1 } do
			if layer == 0 then
				Builder.box(m, V3(topD + 1.2, 1.05, 1.1), CFrame.new(pos + V3(0, y + 0.52, s * a)), STONE, mat)
			else
				Builder.box(m, V3(1.1, 1.05, topD + 1.2), CFrame.new(pos + V3(s * a, y + 1.57, 0)), STONE, mat)
			end
		end
	end
	return m
end

------------------------------------------------------------------------
-- 고분 (잔디로 덮인 둥근 무덤). 큰 공을 땅속에 묻어 윗부분만 보이게 한다
------------------------------------------------------------------------
local function mound(parent, x, z, r, h)
	local D = (r * r + h * h) / h
	Builder.ball(parent, D, V3(x, Y.ground + h - D / 2, z), Palette.grass:Lerp(Palette.grassLight, 0.35), Mat.Grass, { Name = "Tumulus" })
end

------------------------------------------------------------------------
-- 석탑
------------------------------------------------------------------------
local function seokgatap(parent, cf, s)
	local m = Builder.model(parent, "Seokgatap")
	local mat = Mat.Granite
	local function blk(w, h, y)
		Builder.box(m, V3(w * s, h * s, w * s), cf * CFrame.new(0, (y + h / 2) * s, 0), STONE, mat)
	end
	blk(15, 0.6, 0)
	blk(13.5, 3.4, 0.6)
	blk(14, 0.7, 4.0)
	blk(10.5, 3.6, 4.7)
	blk(11, 0.7, 8.3)
	local y = 9
	for _, b in { { 5.6, 4.6, 10.2 }, { 4.6, 2.6, 9.2 }, { 4.0, 2.3, 8.4 } } do
		blk(b[1], b[2], y)
		y += b[2]
		blk(b[3] * 0.72, 0.5, y)
		y += 0.5
		blk(b[3], 0.7, y)
		y += 0.7
		blk(b[3] * 0.5, 0.35, y)
		y += 0.35
	end
	-- 상륜부
	blk(2.4, 0.9, y)
	Builder.cylY(m, 0.8 * s, 2.6 * s, cf * CFrame.new(0, (y + 1.3) * s, 0), STONE, mat)
	Builder.cylY(m, 4.2 * s, 0.6 * s, cf * CFrame.new(0, (y + 3.6) * s, 0), STONE, mat)
	for i, d in { 1.8, 1.5, 1.2 } do
		Builder.ball(m, d * s, cf * V3(0, (y + 2 + i * 1.3) * s, 0), STONE, mat)
	end
	return m
end

local function dabotap(parent, cf, s)
	local m = Builder.model(parent, "Dabotap")
	local mat = Mat.Granite
	local function box(w, h, d, x, y, z)
		Builder.box(m, V3(w * s, h * s, d * s), cf * CFrame.new(x * s, (y + h / 2) * s, z * s), STONE, mat)
	end
	local function cyl(h, d, y, x, z)
		Builder.cylY(m, h * s, d * s, cf * CFrame.new((x or 0) * s, (y + h / 2) * s, (z or 0) * s), STONE, mat)
	end
	box(16, 0.6, 16, 0, 0, 0)
	box(14, 3.2, 14, 0, 0.6, 0)
	-- 사방 계단
	for k = 1, 3 do
		local h = 3.8 * k / 4
		for r = 0, 3 do
			local rot = CFrame.Angles(0, r * math.pi / 2, 0)
			Builder.box(m, V3(3.2 * s, h * s, 1 * s), cf * rot * CFrame.new(0, h / 2 * s, (7 + (4 - k) * 1 - 0.5) * s), STONE, mat)
		end
	end
	-- 1층 기둥 (네 모서리 + 가운데)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			box(1.5, 5.4, 1.5, sx * 5, 3.8, sz * 5)
		end
	end
	box(2.6, 5.4, 2.6, 0, 3.8, 0)
	box(14.2, 0.9, 14.2, 0, 9.2, 0)
	box(12, 0.5, 12, 0, 10.1, 0)
	-- 2층 사각 난간 + 팔각 몸돌
	box(8.6, 0.5, 8.6, 0, 10.6, 0)
	for r = 0, 3 do
		local rot = CFrame.Angles(0, r * math.pi / 2, 0)
		Builder.box(m, V3(8.6 * s, 0.4 * s, 0.4 * s), cf * rot * CFrame.new(0, 12.6 * s, 4.1 * s), STONE, mat)
		for _, px in { -4.1, 0, 4.1 } do
			Builder.box(m, V3(0.5 * s, 1.9 * s, 0.5 * s), cf * rot * CFrame.new(px * s, 12 * s, 4.1 * s), STONE, mat)
		end
	end
	cyl(3.2, 4.8, 11.1)
	-- 3층 팔각 난간 + 연꽃 받침 + 대나무 마디 기둥
	cyl(0.5, 7.2, 14.3)
	for i = 0, 7 do
		local a = i * math.pi / 4
		local b = (i + 1) * math.pi / 4
		local pa = cf * V3(math.cos(a) * 3.3 * s, 16.2 * s, math.sin(a) * 3.3 * s)
		local pb = cf * V3(math.cos(b) * 3.3 * s, 16.2 * s, math.sin(b) * 3.3 * s)
		Builder.beam(m, pa, pb, 0.35 * s, 0.35 * s, STONE, mat)
		cyl(1.6, 0.4, 14.8, math.cos(a) * 3.3, math.sin(a) * 3.3)
	end
	cyl(1.2, 4.4, 14.8)
	for i = 0, 7 do
		local a = i * math.pi / 4 + math.pi / 8
		cyl(3, 0.5, 16, math.cos(a) * 1.8, math.sin(a) * 1.8)
	end
	cyl(3, 1.6, 16)
	-- 팔각 지붕돌 + 상륜
	cyl(0.8, 7.6, 19)
	cyl(0.5, 5, 19.8)
	cyl(1.2, 1.8, 20.3)
	cyl(3.2, 0.55, 21.5)
	for i, d in { 1.6, 1.3, 1.0 } do
		Builder.ball(m, d * s, cf * V3(0, (21.6 + i * 0.9) * s, 0), STONE, mat)
	end
	return m
end

------------------------------------------------------------------------
-- 돌계단 (계단 칸마다 바닥부터 쌓은 상자) + 양옆 난간
------------------------------------------------------------------------
local function stair(parent, cf, x, zStart, y0, y1, steps, tread, width)
	for k = 1, steps do
		local h = y0 + (y1 - y0) * k / steps
		local z = zStart + (k - 0.5) * tread
		Builder.box(parent, V3(width, h, tread + 0.05), cf * CFrame.new(x, h / 2, z), Palette.granite, Mat.Granite)
	end
	local run = steps * tread
	for _, sx in { -1, 1 } do
		local a = cf * V3(x + sx * (width / 2 + 0.5), y0 + 2.4, zStart)
		local b = cf * V3(x + sx * (width / 2 + 0.5), y1 + 2.4, zStart + run)
		Builder.beam(parent, a, b, 0.7, 0.7, STONE, Mat.Granite)
		for k = 0, 2 do
			local t = k / 2
			local p = cf * V3(x + sx * (width / 2 + 0.5), y0 + (y1 - y0) * t, zStart + run * t)
			Builder.box(parent, V3(1, 3, 1), CFrame.new(p + V3(0, 1.5 + (y1 - y0) / steps, 0)), STONE, Mat.Granite)
		end
	end
	return zStart + run
end

------------------------------------------------------------------------
-- 불국사: 북쪽(도시 쪽)을 바라보게 배치. 로컬 -Z = 정면
------------------------------------------------------------------------
function Gyeongju.bulguksa(parent, rng)
	local P = Layout.landmarks.bulguksa
	local model = Builder.model(parent, "Bulguksa")
	local cf = CFrame.new(P.x, Y.ground, P.z)
	local function L(x, y, z)
		return cf * CFrame.new(x, y, z)
	end
	local TH = 18
	local fz, x0, x1, z1 = -40, -110, 106, 108

	-- 큰 석단: 아랫부분 자연석, 윗부분 다듬은 돌 기둥과 판석
	Builder.lbox(model, cf, V3((x0 + x1) / 2, TH / 2, (fz + z1) / 2), V3(x1 - x0, TH, z1 - fz), Palette.fieldStone, Mat.Cobblestone)
	Builder.lbox(
		model,
		cf,
		V3((x0 + x1) / 2, TH + 0.15, (fz + z1) / 2 + 0.5),
		V3(x1 - x0 - 1, 0.3, z1 - fz - 1),
		Color3.fromRGB(212, 198, 170),
		Mat.Sand
	)
	Builder.lbox(model, cf, V3((x0 + x1) / 2, 8.6, fz - 0.3), V3(x1 - x0 + 0.6, 1.2, 0.8), STONE, Mat.Granite)
	Builder.lbox(model, cf, V3((x0 + x1) / 2, TH - 0.5, fz - 0.3), V3(x1 - x0 + 0.6, 1, 0.8), STONE, Mat.Granite)
	local stairsX = { { -50, 8 }, { 53, 6 } }
	local function onStair(x)
		for _, sx in stairsX do
			if math.abs(x - sx[1]) < sx[2] + 1 then
				return true
			end
		end
		return false
	end
	local px = x0 + 3
	while px < x1 - 3 do
		if not onStair(px) then
			Builder.lbox(model, cf, V3(px, (9.2 + TH - 1) / 2, fz - 0.35), V3(0.9, TH - 1 - 9.2, 0.7), STONE, Mat.Granite)
			Builder.lbox(model, cf, V3(px + 3, (9.2 + TH - 1) / 2, fz - 0.15), V3(5.1, TH - 1 - 9.2, 0.3), Palette.granite, Mat.Granite)
		end
		px += 6
	end
	-- 석단 앞쪽 낮은 난간 (계단 자리 비움)
	local rail = {}
	local last = x0 + 1
	for _, sx in stairsX do
		table.insert(rail, { last, sx[1] - sx[2] - 1 })
		last = sx[1] + sx[2] + 1
	end
	table.insert(rail, { last, x1 - 1 })
	for _, r in rail do
		Builder.lbox(model, cf, V3((r[1] + r[2]) / 2, TH + 0.9, fz + 0.8), V3(r[2] - r[1], 1.8, 0.9), STONE, Mat.Granite)
	end
	-- 앞마당 돌길
	Builder.lbox(model, cf, V3((x0 + x1) / 2, 0.15, fz - 30), V3(x1 - x0, 0.3, 60), Palette.stonePave, Mat.Cobblestone)

	-- 청운교(아래 17단) · 백운교(위 16단) → 자하문
	local land = stair(model, cf, -50, fz - 37, 0, 9, 17, 1, 14)
	Builder.lbox(model, cf, V3(-50, 4.5, land + 2), V3(16, 9, 4), Palette.granite, Mat.Granite)
	stair(model, cf, -50, land + 4, 9, TH, 16, 1, 14)
	-- 연화교(아래 10단) · 칠보교(위 8단) → 안양문
	local land2 = stair(model, cf, 53, fz - 25.6, 0, 9, 10, 1.2, 10)
	Builder.lbox(model, cf, V3(53, 4.5, land2 + 1.5), V3(12, 9, 3), Palette.granite, Mat.Granite)
	stair(model, cf, 53, land2 + 3, 9, TH, 8, 1.2, 10)

	-- 문루와 누각
	local hallBase = {
		palace = true,
		platformH = 1,
		platformMargin = 2,
		roofStyle = "hipgable",
	}
	local function hall(name, x, z, o)
		local opts = table.clone(hallBase)
		for k, v in o do
			opts[k] = v
		end
		opts.name = name
		return Hanok.hall(model, L(x, TH, z), opts)
	end
	hall("Jahamun", -50, fz + 12, { bays = 3, depthBays = 2, bay = 10, depthBay = 7, colH = 10, walls = "open", sign = "紫霞門" })
	hall("Anyangmun", 53, fz + 11, { bays = 3, depthBays = 2, bay = 8, depthBay = 6, colH = 9, walls = "open", sign = "安養門" })
	hall("Beomyeongnu", -18, fz + 8, { bays = 1, depthBays = 1, bay = 9, colH = 9, walls = "open", platformH = 2.2, raisedFloor = 3 })
	hall("Jwagyeongnu", -82, fz + 8, { bays = 1, depthBays = 1, bay = 9, colH = 9, walls = "open", platformH = 2.2, raisedFloor = 3 })

	-- 대웅전 영역 회랑
	local function corridor(ax, az, bx, bz, outward)
		Hanok.corridor(model, L(ax, TH, az).Position, L(bx, TH, bz).Position, { width = 10, colH = 9, outward = outward })
	end
	corridor(-100, fz + 18, -100, 92, 1)
	corridor(-2, fz + 18, -2, 92, -1)
	corridor(-100, 92, -2, 92, 1)
	corridor(96, fz + 18, 96, 82, -1)
	corridor(8, 82, 96, 82, 1)

	hall("Daeungjeon", -50, 56, {
		bays = 5,
		depthBays = 3,
		bay = 10,
		depthBay = 8,
		colH = 12,
		platformH = 3,
		platformMargin = 4,
		walls = "doors",
		sign = "大雄殿",
	})
	hall("Geungnakjeon", 50, 48, {
		bays = 3,
		depthBays = 3,
		bay = 9,
		depthBay = 7.5,
		colH = 11,
		platformH = 2.5,
		platformMargin = 3.5,
		walls = "doors",
		sign = "極樂殿",
	})
	-- 다보탑(동) · 석가탑(서) : 실제 배치를 180° 돌렸으므로 다보탑이 로컬 -X 쪽
	dabotap(model, L(-74, TH, 14), 1.3)
	seokgatap(model, L(-26, TH, 14), 1.15)
	Props.stoneLantern(model, L(-50, TH, 22))
	Props.stoneLantern(model, L(50, TH, 18))

	-- 일주문
	hall("Iljumun", -50, fz - 70, {
		bays = 1,
		depthBays = 1,
		bay = 13,
		depthBay = 3,
		colH = 11,
		platformH = 0.4,
		platformMargin = 1,
		walls = "open",
		sign = "佛國寺",
		palace = true,
	})
	-- 석단 주변 단풍·소나무
	local treeSpots = {
		{ -100, fz - 10, "maple" },
		{ -72, fz - 14, "maple" },
		{ -28, fz - 14, "maple" },
		{ 10, fz - 12, "pine" },
		{ 30, fz - 18, "maple" },
		{ 80, fz - 12, "maple" },
		{ 100, fz - 24, "pine" },
		{ -110, fz - 40, "pine" },
		{ -88, fz - 50, "maple" },
		{ -12, fz - 48, "maple" },
		{ 20, fz - 52, "pine" },
		{ 70, fz - 46, "maple" },
	}
	for _, t in treeSpots do
		Nature.tree(model, L(t[1], 0, t[2]).Position, t[3], rng, 1.1)
	end
	for i = 0, 10 do
		Nature.tree(model, L(x0 + 10 + i * 20, 0, z1 + 9).Position, "pine", rng, 1.2)
	end
	Text.infoBoard(model, L(-72, 0, fz - 26) * CFrame.Angles(0, 0, 0), Credits.byId.bulguksa)
	return model
end

------------------------------------------------------------------------
-- 경주 구역 전체
------------------------------------------------------------------------
function Gyeongju.build(root, rng)
	local model = Builder.model(root, "Gyeongju")
	local G = Layout.gyeongju
	local paths = Builder.folder(model, "Paths")
	local pathColor = Color3.fromRGB(196, 176, 140)
	local function path(x0, x1, z0, z1)
		Builder.slab(paths, x0, x1, z0, z1, Y.ground + 0.3, 0.6, pathColor, Mat.Sand)
	end
	path(G.x0 + 12, G.x1, 600, 612)
	path(-1036, -1024, G.z0, 984)

	-- 첨성대 + 꽃밭
	local C = Layout.landmarks.cheomseongdae
	Builder.cylY(model, 0.3, 64, CFrame.new(C.x, Y.ground + 0.15, C.z), Palette.grassLight, Mat.Grass)
	Gyeongju.cheomseongdae(model, V3(C.x, Y.ground + 0.3, C.z), rng)
	for i = 0, 15 do
		local a = i / 16 * math.pi * 2
		Builder.box(model, V3(0.5, 1.6, 0.5), CFrame.new(C.x + math.cos(a) * 20, 0.8, C.z + math.sin(a) * 20), Palette.wood, Mat.Wood)
	end
	local flowers = {
		{ Color3.fromRGB(250, 216, 50), Color3.fromRGB(240, 200, 40), Color3.fromRGB(120, 170, 70) }, -- 유채꽃
		{ Color3.fromRGB(245, 160, 200), Color3.fromRGB(250, 250, 245), Color3.fromRGB(220, 80, 140) }, -- 코스모스
	}
	-- 줄지어 심은 꽃밭 (줄마다 세 토막)
	for i, f in { { -1185, 470, 70, 50 }, { -1185, 540, 70, 50 }, { -985, 470, 70, 50 }, { -985, 540, 70, 50 } } do
		local colors = flowers[(i % 2) + 1]
		Builder.box(model, V3(f[3], 0.4, f[4]), CFrame.new(f[1], Y.ground + 0.2, f[2]), Palette.dirt, Mat.Ground)
		local rows = math.floor(f[4] / 3.5)
		for r = 0, rows - 1 do
			local z = f[2] - f[4] / 2 + 1.75 + r * 3.5
			local seg = (f[3] - 2) / 3
			for k = 0, 2 do
				local x = f[1] - f[3] / 2 + 1 + seg * (k + 0.5)
				Builder.box(
					model,
					V3(seg - 0.4, 1.1, 2.2),
					CFrame.new(x, Y.ground + 0.9, z),
					rng:pick(colors),
					Mat.LeafyGrass,
					{ CastShadow = false }
				)
			end
		end
	end
	Text.infoBoard(model, CFrame.new(C.x + 26, Y.ground, C.z - 26) * CFrame.Angles(0, math.rad(-45), 0), Credits.byId.cheomseongdae)

	-- 대릉원 고분군
	local D = Layout.landmarks.daereungwon
	local tumuli = Builder.model(model, "Daereungwon")
	Builder.slab(tumuli, D.x0, D.x1, D.z0, D.z0 + 6, Y.ground + 0.3, 0.6, pathColor, Mat.Sand)
	Builder.slab(tumuli, D.x0, D.x1, D.z1 - 6, D.z1, Y.ground + 0.3, 0.6, pathColor, Mat.Sand)
	Builder.slab(tumuli, D.x0, D.x0 + 6, D.z0, D.z1, Y.ground + 0.3, 0.6, pathColor, Mat.Sand)
	Builder.slab(tumuli, D.x1 - 6, D.x1, D.z0, D.z1, Y.ground + 0.3, 0.6, pathColor, Mat.Sand)
	local mounds = {
		{ -905, 705, 38, 20 },
		{ -868, 748, 40, 22 }, -- 황남대총처럼 두 봉분이 붙은 쌍분
		{ -800, 662, 26, 13 },
		{ -958, 652, 22, 10 },
		{ -948, 820, 30, 15 },
		{ -818, 850, 28, 14 },
		{ -790, 762, 18, 8 },
		{ -965, 872, 14, 7 },
		{ -870, 868, 18, 8 },
	}
	for _, md in mounds do
		mound(tumuli, md[1], md[2], md[3], md[4])
	end
	-- 천마총 입구
	local ex, ez = -826.5, 662
	Builder.box(tumuli, V3(3, 9, 12), CFrame.new(ex, 4.5, ez), Palette.granite, Mat.Granite)
	Builder.box(tumuli, V3(0.4, 6.5, 5), CFrame.new(ex - 1.6, 3.25, ez), Palette.boardBlack, Mat.Wood)
	Text.sign(
		tumuli,
		CFrame.new(ex - 1.8, 7.6, ez) * CFrame.Angles(0, math.pi / 2, 0),
		V3(6, 1.4, 0.3),
		"天馬塚",
		{ bg = Palette.boardBlack, color = Palette.gold }
	)
	-- 고분 사이 소나무
	local function clear(x, z)
		for _, md in mounds do
			if (V3(x, 0, z) - V3(md[1], 0, md[2])).Magnitude < md[3] + 5 then
				return false
			end
		end
		return true
	end
	for _ = 1, 70 do
		local x, z = rng:range(D.x0 + 10, D.x1 - 10), rng:range(D.z0 + 10, D.z1 - 10)
		if clear(x, z) then
			Nature.tree(tumuli, V3(x, Y.ground, z), "pine", rng, rng:range(0.9, 1.25))
		end
	end
	Text.infoBoard(tumuli, CFrame.new(D.x0 - 8, Y.ground, D.z0 + 20) * CFrame.Angles(0, math.pi / 2, 0), Credits.byId.daereungwon)

	-- 교촌 한옥마을 (서쪽)
	local village = Builder.model(model, "HanokVillage")
	Builder.slab(village, -1173, -1163, 640, 962, Y.ground + 0.3, 0.6, Palette.stonePave, Mat.Cobblestone)
	for i = 0, 5 do
		local z = 665 + i * 54
		Hanok.house(
			village,
			CFrame.new(-1195, Y.ground + 0.3, z) * CFrame.Angles(0, -math.pi / 2, 0),
			{ width = 50, depth = 44, mirror = i % 2 == 0 },
			rng
		)
		Hanok.house(
			village,
			CFrame.new(-1141, Y.ground + 0.3, z) * CFrame.Angles(0, math.pi / 2, 0),
			{ width = 50, depth = 44, mirror = i % 2 == 1 },
			rng
		)
	end

	-- 관광버스 주차장
	Builder.slab(model, -900, -760, 440, 570, Y.road, 1, Palette.asphalt, Mat.Asphalt)
	for i = 0, 6 do
		Builder.box(
			model,
			V3(0.5, 0.1, 30),
			CFrame.new(-890 + i * 20, Y.road + 0.05, 470),
			Palette.laneWhite,
			Mat.SmoothPlastic,
			{ CastShadow = false }
		)
	end
	Props.bus(model, CFrame.new(-880, Y.road, 470), Palette.white, "관광")
	Props.bus(model, CFrame.new(-840, Y.road, 470), Palette.busBlue, "관광")
	for i = 0, 3 do
		Props.car(model, CFrame.new(-850 + i * 20, Y.road, 530), rng)
	end

	-- 빈 땅에 나무
	local blocked = {
		{ x0 = G.x0, x1 = -1100, z0 = 630, z1 = 970 },
		{ x0 = D.x0 - 8, x1 = D.x1 + 8, z0 = D.z0 - 8, z1 = D.z1 + 8 },
		{ x0 = -1100, x1 = -860, z0 = 940, z1 = G.z1 },
		{ x0 = -905, x1 = -755, z0 = 435, z1 = 575 },
		{ x0 = C.x - 34, x1 = C.x + 34, z0 = C.z - 34, z1 = C.z + 34 },
		{ x0 = -1225, x1 = -945, z0 = 440, z1 = 570 },
		{ x0 = -1042, x1 = -1018, z0 = G.z0, z1 = 990 },
		{ x0 = G.x0, x1 = G.x1, z0 = 594, z1 = 618 },
	}
	for _ = 1, 90 do
		local x, z = rng:range(G.x0 + 14, G.x1 - 8), rng:range(G.z0 + 8, G.z1 - 6)
		local ok = true
		for _, b in blocked do
			if Layout.inside(x, z, b) then
				ok = false
				break
			end
		end
		if ok then
			Nature.tree(model, V3(x, Y.ground, z), rng:chance(0.6) and "pine" or "maple", rng, rng:range(0.9, 1.2))
		end
	end

	Gyeongju.bulguksa(model, rng)
	return model
end

return Gyeongju
