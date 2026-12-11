--[[
	고층 랜드마크 (오마주 모델): 남산서울타워, 롯데월드타워 + 석촌호수, 63빌딩
	세 건물 모두 현대 건축물이라 외형을 크게 단순화했고, 게임 플레이를 위해 높이를 줄였다.
	안내판에 "오마주 모델" 문구와 출처가 함께 표시된다.
]]

local Root = script.Parent.Parent
local Builder = require(Root.Core.Builder)
local Palette = require(Root.Core.Palette)
local Text = require(Root.Core.Text)
local Hanok = require(Root.Kit.Hanok)
local Nature = require(Root.Kit.Nature)
local Props = require(Root.Kit.Props)
local Layout = require(Root.World.Layout)
local Terrain = require(Root.World.Terrain)
local Credits = require(Root.Data.Credits)

local Towers = {}
local V3 = Vector3.new
local Mat = Enum.Material
local Y = Layout.Y

-- 세로로 쌓은 원기둥 (profile = {{y, 지름}, ...})
local function lathe(parent, cf, profile, color, material, props)
	for i = 1, #profile - 1 do
		local a, b = profile[i], profile[i + 1]
		local h = b[1] - a[1]
		if h > 0.05 then
			Builder.cylY(parent, h, (a[2] + b[2]) / 2, cf * CFrame.new(0, (a[1] + b[1]) / 2, 0), color, material, props)
		end
	end
end

------------------------------------------------------------------------
-- 남산서울타워 (정상 평탄지) + 팔각정 + 봉수대 + 사랑의 자물쇠 + 케이블카
------------------------------------------------------------------------
function Towers.namsan(root, rng)
	local N = Layout.namsan
	local model = Builder.model(root, "NamsanTower")
	Builder.farLOD(model)
	local px, pz = N.peakX, N.peakZ
	local G = Terrain.height(px, pz) + 1.5
	local cf = CFrame.new(px, G, pz)

	-- 정상 광장 (돌 축대로 지형을 덮음)
	local T = { x0 = px - 60, x1 = px + 60, z0 = pz - 40, z1 = pz + 40 }
	Builder.slab(model, T.x0, T.x1, T.z0, T.z1, G, 30, Palette.granite, Mat.Cobblestone)
	Builder.slab(model, T.x0 + 2, T.x1 - 2, T.z0 + 2, T.z1 - 2, G + 0.2, 0.4, Palette.stonePave, Mat.Slate, { CastShadow = false })

	-- 타워 플라자 (원통형 저층부)
	lathe(model, cf, { { 0, 36 }, { 9, 36 } }, Palette.concrete, Mat.Concrete)
	lathe(model, cf, { { 9, 34 }, { 15, 34 } }, Palette.glassDark, Mat.Glass)
	lathe(model, cf, { { 15, 37 }, { 16.5, 37 } }, Palette.white, Mat.SmoothPlastic)
	-- 몸통 (위로 갈수록 가늘어짐)
	local shaft = {}
	for k = 0, 8 do
		table.insert(shaft, { 16.5 + k * 12, 11 - k * 0.45 })
	end
	lathe(model, cf, shaft, Color3.fromRGB(226, 226, 222), Mat.Concrete)
	-- 전망대
	local o = 112
	lathe(model, cf, { { o, 9 }, { o + 4, 17 } }, Palette.white, Mat.Concrete)
	lathe(model, cf, { { o + 4, 23 }, { o + 6, 23 } }, Palette.white, Mat.SmoothPlastic)
	lathe(model, cf, { { o + 6, 22 }, { o + 12, 22 } }, Palette.glassDark, Mat.Glass)
	lathe(model, cf, { { o + 12, 24 }, { o + 14, 24 } }, Palette.white, Mat.SmoothPlastic)
	lathe(model, cf, { { o + 14, 21 }, { o + 19, 21 } }, Palette.glassDark, Mat.Glass)
	lathe(model, cf, { { o + 19, 19 }, { o + 21, 19 } }, Palette.white, Mat.SmoothPlastic)
	lathe(model, cf, { { o + 21, 10 }, { o + 24, 10 } }, Palette.concrete, Mat.Concrete)
	Builder.cylY(model, 0.5, 23.4, cf * CFrame.new(0, o + 5.4, 0), Color3.fromRGB(120, 200, 255), Mat.Neon, { CastShadow = false })
	-- 안테나 (흰색·주황 띠)
	local ant = {
		{ 24, 4.8, Palette.white },
		{ 38, 3.8, Palette.taxiOrange },
		{ 50, 3.0, Palette.white },
		{ 62, 2.2, Palette.taxiOrange },
		{ 72, 1.4, Palette.white },
		{ 84, 0 },
	}
	for i = 1, #ant - 1 do
		local a, b = ant[i], ant[i + 1]
		Builder.cylY(model, b[1] - a[1], a[2], cf * CFrame.new(0, o + (a[1] + b[1]) / 2, 0), a[3], Mat.Metal)
	end
	Builder.ball(model, 1.6, cf * V3(0, o + 84.5, 0), Color3.fromRGB(255, 60, 50), Mat.Neon)

	-- 팔각정 (남산 정상의 정자)
	Hanok.hall(model, CFrame.new(T.x0 + 18, G, T.z1 - 16), {
		name = "Palgakjeong",
		bays = 3,
		depthBays = 3,
		bay = 6,
		colH = 8,
		platformH = 1.6,
		platformMargin = 2.5,
		palace = true,
		walls = "open",
		roofStyle = "hip",
		overhang = 4,
	})
	-- 봉수대 (불을 피워 소식을 전하던 연기 구멍 다섯 개)
	for i = 0, 4 do
		local bx = T.x1 - 46 + i * 9
		local bcf = CFrame.new(bx, G, T.z0 + 8)
		Builder.box(model, V3(7, 2.4, 7), bcf * CFrame.new(0, 1.2, 0), Palette.fieldStone, Mat.Cobblestone)
		Builder.cylY(model, 6, 5, bcf * CFrame.new(0, 5.4, 0), Palette.granite, Mat.Cobblestone)
		Builder.cylY(model, 0.4, 3.4, bcf * CFrame.new(0, 8.5, 0), Palette.black, Mat.Slate)
	end
	-- 사랑의 자물쇠 울타리 (동쪽·남쪽 가장자리)
	local lockColors = {
		Palette.busRed,
		Palette.tankYellow,
		Palette.cherry,
		Palette.busBlue,
		Palette.busGreen,
		Palette.white,
		Palette.taxiOrange,
		Color3.fromRGB(170, 110, 220),
	}
	local fences = {
		{ V3(T.x1 - 3, G, T.z0 + 18), V3(T.x1 - 3, G, T.z1 - 4) },
		{ V3(T.x0 + 40, G, T.z1 - 3), V3(T.x1 - 4, G, T.z1 - 3) },
	}
	for _, f in fences do
		local a, b = f[1], f[2]
		local d = b - a
		local len = d.Magnitude
		local fcf = Builder.lookAlong((a + b) / 2, d)
		Builder.box(model, V3(0.3, 3.4, len), fcf * CFrame.new(0, 1.9, 0), Palette.metalDark, Mat.DiamondPlate, { Transparency = 0.35 })
		Builder.box(model, V3(0.5, 0.4, len), fcf * CFrame.new(0, 3.8, 0), Palette.metal, Mat.Metal)
		for k = 0, math.floor(len / 6) do
			Builder.box(model, V3(0.5, 4, 0.5), fcf * CFrame.new(0, 2, -len / 2 + k * 6), Palette.metal, Mat.Metal)
		end
		for _ = 1, math.floor(len * 2.2) do
			local z = rng:range(-len / 2 + 0.5, len / 2 - 0.5)
			local y = rng:range(1.2, 3.4)
			Builder.box(
				model,
				V3(0.7, 0.6, 0.4),
				fcf * CFrame.new(rng:sign() * 0.35, y, z),
				rng:pick(lockColors),
				Mat.SmoothPlastic,
				{ CanCollide = false }
			)
		end
	end
	-- 벤치와 소나무
	for i = 0, 3 do
		Props.bench(model, CFrame.new(T.x0 + 52 + i * 12, G, pz + 26) * CFrame.Angles(0, math.pi, 0))
	end
	for _, p in { V3(-54, 0, -8), V3(-30, 0, -32), V3(50, 0, 6), V3(40, 0, 28) } do
		Nature.tree(model, V3(px + p.X, G, pz + p.Z), "pine", rng, 0.9)
	end
	Text.infoBoard(model, CFrame.new(px - 26, G, pz + 30) * CFrame.Angles(0, math.pi, 0), Credits.byId.namsantower)

	-- 케이블카 (도심 쪽 아래 정류장 → 정상 광장)
	local low = V3(440, Terrain.surface(440, 40) + Y.walk, 40)
	local high = V3(T.x0 + 8, G, pz - 26)
	local cable = Builder.model(model, "CableCar")
	for _, st in { { low, 14 }, { high, 12 } } do
		local p, h = st[1], st[2]
		Builder.box(cable, V3(16, h, 12), CFrame.new(p + V3(0, h / 2, 0)), Palette.concrete, Mat.Concrete)
		Builder.box(cable, V3(17, 0.8, 13), CFrame.new(p + V3(0, h + 0.4, 0)), Palette.busRed, Mat.SmoothPlastic)
	end
	Text.sign(cable, CFrame.new(low + V3(0, 10, -6.3)), V3(12, 2.4, 0.4), "케이블카", { bg = Palette.busRed })
	local a0, b0 = low + V3(0, 13, 0), high + V3(0, 11, 0)
	local dir = (b0 - a0)
	local side = V3(-dir.Z, 0, dir.X).Unit * 2.5
	for _, s in { -1, 1 } do
		Builder.beam(cable, a0 + side * s, b0 + side * s, 0.3, 0.3, Palette.black, Mat.Metal, { CanCollide = false })
	end
	-- 중간 철탑
	local mid = a0 + dir * 0.5
	local midGround = Terrain.surface(mid.X, mid.Z)
	Builder.box(cable, V3(3, mid.Y - midGround, 3), CFrame.new(mid.X, (mid.Y + midGround) / 2, mid.Z), Palette.metal, Mat.Metal)
	Builder.box(cable, V3(8, 1, 1.4), CFrame.new(mid + V3(0, 0.5, 0)), Palette.metal, Mat.Metal)
	-- 곤돌라 두 대
	for _, t in { 0.3, 0.72 } do
		local p = a0 + dir * t + side * (t < 0.5 and 1 or -1)
		Builder.beam(cable, p, p - V3(0, 4, 0), 0.3, 0.3, Palette.metalDark, Mat.Metal)
		Builder.box(cable, V3(6, 5, 7), CFrame.new(p - V3(0, 6.5, 0)), t < 0.5 and Palette.busRed or Palette.tankYellow, Mat.SmoothPlastic)
		Builder.box(cable, V3(6.2, 2, 7.2), CFrame.new(p - V3(0, 5.6, 0)), Palette.glassDark, Mat.Glass)
	end
	return model
end

------------------------------------------------------------------------
-- 롯데월드타워 오마주: 둥근 사각 단면이 위로 갈수록 좁아지는 유리 타워 + 석촌호수
------------------------------------------------------------------------
local function ringPoints(s, n, power)
	local pts = {}
	for i = 0, n - 1 do
		local a = (i / n) * math.pi * 2
		local c, sn = math.cos(a), math.sin(a)
		local r = s / ((math.abs(c) ^ power + math.abs(sn) ^ power) ^ (1 / power))
		table.insert(pts, { c * r, sn * r })
	end
	return pts
end

function Towers.lotte(root, rng)
	local L = Layout.lotte
	local model = Builder.model(root, "LotteWorldTower")
	local cell = { x0 = 590, x1 = 806, z0 = 660, z1 = 870 }
	local base = Y.walk + 0.1
	Builder.slab(model, cell.x0 + 6, cell.x1 - 6, cell.z0 + 6, cell.z1 - 6, base, 0.4, Palette.graniteWarm, Mat.Slate)

	local tower = Builder.model(model, "Tower")
	Builder.farLOD(tower)
	local cx, cz = L.x, L.z
	local Hb, Htop = 520, 600
	local s0 = 44
	local levels = 12
	local sides = 16
	local glass = Color3.fromRGB(200, 212, 220)
	local gp = { Reflectance = 0.12 }
	local function sAt(t)
		return s0 * (1 - 0.56 * t ^ 1.5)
	end
	local rings = {}
	for i = 0, levels do
		local t = i / levels
		local y = base + Hb * t
		local pts = ringPoints(sAt(t), sides, 4)
		local ring = {}
		for _, p in pts do
			table.insert(ring, V3(cx + p[1], y, cz + p[2]))
		end
		rings[i] = ring
	end
	for i = 0, levels - 1 do
		local r0, r1 = rings[i], rings[i + 1]
		for j = 1, sides do
			local k = j % sides + 1
			Builder.quad(tower, r0[j], r0[k], r1[k], r1[j], glass, Mat.Glass, 1, false, gp)
		end
		-- 속이 보이지 않도록 내부 코어
		local y0, y1 = base + Hb * i / levels, base + Hb * (i + 1) / levels
		local core = math.min(sAt(i / levels), sAt((i + 1) / levels)) * 1.6
		Builder.box(tower, V3(core, y1 - y0, core), CFrame.new(cx, (y0 + y1) / 2, cz), Palette.glassDark, Mat.SmoothPlastic)
		-- 층 띠 (두 칸마다)
		if i % 2 == 1 then
			for j = 1, sides do
				local k = j % sides + 1
				local a, b = r1[j], r1[k]
				local outA = V3(a.X - cx, 0, a.Z - cz).Unit * 0.5
				local outB = V3(b.X - cx, 0, b.Z - cz).Unit * 0.5
				Builder.beam(tower, a + outA, b + outB, 0.8, 0.8, Palette.glassSilver, Mat.Metal)
			end
		end
	end
	-- 남북 면의 세로 이음매 (seam)
	for _, sz in { -1, 1 } do
		for i = 0, levels - 1 do
			local a = V3(cx, base + Hb * i / levels, cz + sz * (sAt(i / levels) + 0.6))
			local b = V3(cx, base + Hb * (i + 1) / levels, cz + sz * (sAt((i + 1) / levels) + 0.6))
			Builder.beam(tower, a, b, 3, 0.6, Color3.fromRGB(236, 232, 220), Mat.SmoothPlastic)
		end
	end
	-- 꼭대기 랜턴 (격자 구조)
	local topRing = rings[levels]
	local apex = V3(cx, base + Htop, cz)
	for j = 1, sides, 2 do
		local p = topRing[j]
		local q = apex + V3(p.X - cx, 0, p.Z - cz) * 0.12
		Builder.beam(tower, p, q, 1.2, 1.2, Palette.white, Mat.Metal)
	end
	for _, f in { 0.3, 0.6, 0.85 } do
		local ys = base + Hb + (Htop - Hb) * f
		local scale = 1 - 0.88 * f
		for j = 1, sides, 2 do
			local k = (j + 1) % sides + 1
			local p, q = topRing[j], topRing[k]
			local pa = V3(cx + (p.X - cx) * scale, ys, cz + (p.Z - cz) * scale)
			local qa = V3(cx + (q.X - cx) * scale, ys, cz + (q.Z - cz) * scale)
			Builder.beam(tower, pa, qa, 0.8, 0.8, Palette.white, Mat.Metal)
		end
	end
	lathe(
		tower,
		CFrame.new(cx, base + Hb, cz),
		{ { 0, sAt(1) * 1.5 }, { 46, sAt(1) * 0.6 } },
		Palette.glassSilver,
		Mat.Glass,
		{ Transparency = 0.35 }
	)
	Builder.ball(tower, 3, apex + V3(0, 1.5, 0), Color3.fromRGB(255, 70, 60), Mat.Neon)
	-- 로비 캐노피
	Builder.box(tower, V3(30, 1.2, 12), CFrame.new(cx, base + 14, cz - s0 - 5), Palette.glassSilver, Mat.Metal)

	-- 쇼핑몰 저층부 (남쪽·서쪽)
	local mall = Builder.model(model, "Mall")
	Builder.box(mall, V3(180, 40, 36), CFrame.new(698, base + 20, 842), Color3.fromRGB(214, 210, 200), Mat.Concrete)
	Builder.box(mall, V3(176, 26, 0.4), CFrame.new(698, base + 17, 823.8), Palette.glassBlue, Mat.Glass)
	Builder.box(mall, V3(36, 30, 120), CFrame.new(620, base + 15, 750), Color3.fromRGB(214, 210, 200), Mat.Concrete)
	Builder.box(mall, V3(0.4, 22, 116), CFrame.new(638.2, base + 13, 750), Palette.glassBlue, Mat.Glass)
	Text.sign(
		mall,
		CFrame.new(698, base + 34, 823.6),
		V3(60, 7, 0.5),
		"한빛 월드몰",
		{ bg = Palette.white, color = Color3.fromRGB(200, 40, 60), ppu = 12, maxDistance = 1200 }
	)
	Builder.box(mall, V3(180, 1, 36), CFrame.new(698, base + 40.5, 842), Palette.roofGreen, Mat.Grass)
	-- 광장 나무
	for i = 0, 5 do
		Nature.tree(model, V3(660 + i * 26, base, 700), "zelkova", rng, 0.9)
	end
	Text.infoBoard(model, CFrame.new(cx + 52, base, 674), Credits.byId.lotteworldtower)

	-- 석촌호수 (파낸 호수 + 산책로 + 벚나무)
	local lake = Builder.model(model, "SeokchonLake")
	local K = L.lake
	local wTop = -1.6
	Builder.slab(
		lake,
		K.x0,
		K.x1,
		K.z0,
		K.z1,
		wTop,
		0.5,
		Palette.water,
		Mat.Glass,
		{ Transparency = 0.3, CanCollide = false, CanQuery = false, CastShadow = false, Name = "Water" }
	)
	local wallH = Y.walk + 0.4 - -7
	for _, r in
		{
			{ K.x0 - 1.2, K.x0, K.z0 - 1.2, K.z1 + 1.2 },
			{ K.x1, K.x1 + 1.2, K.z0 - 1.2, K.z1 + 1.2 },
			{ K.x0, K.x1, K.z0 - 1.2, K.z0 },
			{ K.x0, K.x1, K.z1, K.z1 + 1.2 },
		}
	do
		Builder.slab(lake, r[1], r[2], r[3], r[4], Y.walk + 0.4, wallH, Palette.granite, Mat.Granite)
	end
	-- 호수 둘레 나무 데크 + 벚나무
	local edges = {
		{ V3(K.x0 + 8, 0, K.z0 - 9), V3(K.x1 - 8, 0, K.z0 - 9) },
		{ V3(K.x0 + 8, 0, K.z1 + 9), V3(K.x1 - 8, 0, K.z1 + 9) },
		{ V3(K.x0 - 9, 0, K.z0 + 8), V3(K.x0 - 9, 0, K.z1 - 8) },
		{ V3(K.x1 + 9, 0, K.z0 + 8), V3(K.x1 + 9, 0, K.z1 - 8) },
	}
	for _, e in edges do
		local a, b = e[1], e[2]
		local len = (b - a).Magnitude
		local n = math.floor(len / 18)
		for k = 0, n do
			local p = a + (b - a) * (k / n)
			Nature.tree(lake, V3(p.X, Y.walk, p.Z), "cherry", rng, 1)
		end
	end
	for i = 0, 3 do
		Props.bench(lake, CFrame.new(K.x0 + 30 + i * 40, Y.walk, K.z0 - 4))
	end
	-- 호수 위 나무 데크 전망대
	Builder.slab(lake, K.x0 + 70, K.x0 + 110, K.z1 - 30, K.z1, Y.walk + 0.2, 0.6, Palette.woodLight, Mat.WoodPlanks)
	for _, x in { K.x0 + 72, K.x0 + 108 } do
		for _, z in { K.z1 - 28, K.z1 - 14 } do
			Builder.box(lake, V3(1, 9, 1), CFrame.new(x, Y.walk - 4, z), Palette.wood, Mat.Wood)
		end
	end
	return model
end

------------------------------------------------------------------------
-- 63빌딩 오마주: 한강 섬 위 사다리꼴 금빛 유리 타워
------------------------------------------------------------------------
function Towers.building63(root, rng)
	local P = Layout.landmarks.building63
	local I = Layout.island
	local model = Builder.model(root, "Building63")
	local g = Y.ground
	-- 섬 산책로·잔디
	Builder.slab(model, I.x0 + 4, I.x1 - 4, I.z0 + 4, I.z1 - 4, g + 0.3, 0.3, Palette.grassLight, Mat.Grass)
	Builder.slab(model, I.x0 + 2, I.x1 - 2, I.z0 + 2, I.z0 + 8, g + 0.45, 0.4, Palette.sidewalk, Mat.Brick)
	Builder.slab(model, I.x0 + 2, I.x1 - 2, I.z1 - 8, I.z1 - 2, g + 0.45, 0.4, Palette.sidewalk, Mat.Brick)
	-- 저층부
	local x, z = P.x, P.z
	Builder.box(model, V3(110, 14, 66), CFrame.new(x, g + 7, z), Palette.glassDark, Mat.Glass)
	Builder.box(model, V3(112, 1.4, 68), CFrame.new(x, g + 14.7, z), Palette.goldGlass, Mat.Metal)
	-- 타워 본체 (아래 넓고 위로 좁아지는 사다리꼴)
	local b0, H = g + 15.4, 250
	local hx0, hz0, hx1, hz1 = 32, 17, 15, 12
	local function v(sx, sz, top)
		if top then
			return V3(x + sx * hx1, b0 + H, z + sz * hz1)
		end
		return V3(x + sx * hx0, b0, z + sz * hz0)
	end
	local gold = Palette.goldGlass
	local gp = { Reflectance = 0.18 }
	local tw = Builder.model(model, "Tower")
	Builder.farLOD(tw)
	Builder.quad(tw, v(-1, -1), v(1, -1), v(1, -1, true), v(-1, -1, true), gold, Mat.Glass, 1, false, gp)
	Builder.quad(tw, v(1, 1), v(-1, 1), v(-1, 1, true), v(1, 1, true), gold, Mat.Glass, 1, false, gp)
	Builder.quad(tw, v(1, -1), v(1, 1), v(1, 1, true), v(1, -1, true), gold, Mat.Glass, 1, false, gp)
	Builder.quad(tw, v(-1, 1), v(-1, -1), v(-1, -1, true), v(-1, 1, true), gold, Mat.Glass, 1, false, gp)
	-- 내부 코어와 층 띠
	local steps = 10
	for i = 0, steps - 1 do
		local t0, t1 = i / steps, (i + 1) / steps
		local hx = hx0 + (hx1 - hx0) * t1
		local hz = hz0 + (hz1 - hz0) * t1
		Builder.box(
			tw,
			V3(hx * 2 - 2, H / steps, hz * 2 - 2),
			CFrame.new(x, b0 + H * (t0 + t1) / 2, z),
			Palette.glassDark,
			Mat.SmoothPlastic
		)
		if i > 0 then
			local hxa = hx0 + (hx1 - hx0) * t0
			local hza = hz0 + (hz1 - hz0) * t0
			local yy = b0 + H * t0
			local c = {
				V3(x - hxa - 0.4, yy, z - hza - 0.4),
				V3(x + hxa + 0.4, yy, z - hza - 0.4),
				V3(x + hxa + 0.4, yy, z + hza + 0.4),
				V3(x - hxa - 0.4, yy, z + hza + 0.4),
			}
			for k = 1, 4 do
				Builder.beam(tw, c[k], c[k % 4 + 1], 0.7, 0.7, Color3.fromRGB(150, 116, 40), Mat.Metal)
			end
		end
	end
	Builder.box(tw, V3(hx1 * 2 + 1, 3, hz1 * 2 + 1), CFrame.new(x, b0 + H + 1.5, z), Color3.fromRGB(150, 116, 40), Mat.Metal)
	Builder.box(tw, V3(hx1 * 1.2, 8, hz1 * 1.2), CFrame.new(x, b0 + H + 7, z), gold, Mat.Glass, gp)
	Builder.cylY(tw, 16, 1, CFrame.new(x, b0 + H + 19, z), Palette.metal, Mat.Metal)
	-- 섬과 양쪽 강변을 잇는 보행교
	local R = Layout.river
	for _, span in { { R.z0 - 1, I.z0 + 1 }, { I.z1 - 1, R.z1 + 1 } } do
		local z0, z1 = span[1], span[2]
		Builder.slab(model, x - 6, x + 6, z0, z1, 1.6, 1, Palette.woodLight, Mat.WoodPlanks)
		for _, sx in { -1, 1 } do
			Builder.box(
				model,
				V3(0.4, 3, z1 - z0),
				CFrame.new(x + sx * 5.8, 3.1, (z0 + z1) / 2),
				Palette.metal,
				Mat.Metal,
				{ Transparency = 0.2 }
			)
		end
		Builder.box(model, V3(10, 10, 2), CFrame.new(x, -3.4, (z0 + z1) / 2), Palette.concrete, Mat.Concrete)
	end
	-- 벚꽃길 (여의도 윤중로 느낌)
	for k = 0, 9 do
		Nature.tree(model, V3(I.x0 + 12 + k * 25, g + 0.5, I.z0 + 14), "cherry", rng, 0.95)
		Nature.tree(model, V3(I.x0 + 12 + k * 25, g + 0.5, I.z1 - 14), "cherry", rng, 0.95)
	end
	Text.infoBoard(model, CFrame.new(x - 70, g + 0.5, I.z0 + 22), Credits.byId.building63)
	return model
end

return Towers
