--[[
	Modern: 현대 건물 키트
	  shop       간판이 층층이 붙은 한국식 상가 건물
	  office     유리 오피스 타워 (층 띠, 셋백)
	  apartment  판상형 아파트 (동 번호)
	  villa      필로티 빌라 (붉은 벽돌, 옥상 녹색 방수 + 물탱크)
	  smallHouse 감천문화마을식 파스텔 집
	  warehouse  항만 창고
	모든 함수: cf = 건물 바닥 중심, LookVector = 정면(도로 쪽)
]]

local Core = script.Parent.Parent.Core
local Builder = require(Core.Builder)
local Palette = require(Core.Palette)
local Text = require(Core.Text)
local Names = require(script.Parent.Parent.Data.Names)
local Interior = require(script.Parent.Interior)
local Props = require(script.Parent.Props)

local Modern = {}
local V3 = Vector3.new
local Mat = Enum.Material

local SHOP_WALLS = {
	{ Color3.fromRGB(214, 206, 190), Mat.Concrete },
	{ Color3.fromRGB(190, 120, 90), Mat.Brick },
	{ Color3.fromRGB(230, 226, 214), Mat.Plaster },
	{ Color3.fromRGB(160, 160, 158), Mat.Concrete },
	{ Color3.fromRGB(205, 180, 140), Mat.Brick },
	{ Color3.fromRGB(120, 124, 130), Mat.Slate },
	{ Color3.fromRGB(236, 232, 220), Mat.Concrete },
}

local function rooftop(m, cf, W, D, H, rng, green)
	Builder.lbox(
		m,
		cf,
		V3(0, H + 0.1, 0),
		V3(W - 1.2, 0.2, D - 1.2),
		green and Palette.roofGreen or Palette.concreteDark,
		Mat.SmoothPlastic,
		{ CastShadow = false }
	)
	-- 난간벽
	Builder.lbox(m, cf, V3(0, H + 0.8, -D / 2 + 0.3), V3(W, 1.6, 0.6), Palette.concrete, Mat.Concrete)
	Builder.lbox(m, cf, V3(0, H + 0.8, D / 2 - 0.3), V3(W, 1.6, 0.6), Palette.concrete, Mat.Concrete)
	Builder.lbox(m, cf, V3(-W / 2 + 0.3, H + 0.8, 0), V3(0.6, 1.6, D - 1.2), Palette.concrete, Mat.Concrete)
	Builder.lbox(m, cf, V3(W / 2 - 0.3, H + 0.8, 0), V3(0.6, 1.6, D - 1.2), Palette.concrete, Mat.Concrete)
	if rng:chance(0.7) then
		local tc = rng:chance(0.6) and Palette.tankBlue or Palette.tankYellow
		Builder.cylY(m, 4.2, 4.4, cf * CFrame.new(rng:range(-W / 4, W / 4), H + 2.3, rng:range(-D / 4, D / 4)), tc, Mat.SmoothPlastic)
	end
	if rng:chance(0.5) then
		Builder.lbox(m, cf, V3(W / 2 - 5, H + 3.8, D / 2 - 5), V3(7, 7.6, 7), Palette.plaster, Mat.Plaster)
	end
	if rng:chance(0.6) then
		Builder.lbox(m, cf, V3(-W / 2 + 3, H + 1.2, -D / 2 + 3), V3(2.6, 2.4, 2.2), Palette.metal, Mat.Metal)
	end
end

-- 옥상 사다리 (TrussPart 는 플레이어가 기어오를 수 있다)
local function ladder(m, cf, x, z, H)
	local h = 2 * math.ceil((H + 2.4) / 2)
	Builder.make("TrussPart", m, V3(2, h, 2), cf * CFrame.new(x, h / 2, z), Palette.metalDark, Mat.Metal)
end

------------------------------------------------------------------------
function Modern.shop(parent, cf, o, rng)
	local m = Builder.model(parent, "Shop")
	local W, D, F = o.W, o.D, o.floors
	local fh = o.floorH or 10
	local H = F * fh
	local wallSet = o.wall or rng:pick(SHOP_WALLS)
	local wc, wm = wallSet[1], wallSet[2]
	local front = -D / 2
	local groundName = rng:pick(o.groundNames or Names.ground)
	local enter = o.enterable
	if enter == nil then
		enter = W >= 16 and D >= 18 and rng:chance(o.enterChance or 0.45)
	end
	-- 위층 몸체 + 1층 처마 띠
	if F > 1 then
		Builder.lbox(m, cf, V3(0, fh + (H - fh) / 2, 0), V3(W, H - fh, D), wc, wm)
	end
	Builder.lbox(m, cf, V3(0, fh + 0.3, front - 0.4), V3(W + 0.3, 0.6, 1.0), Palette.concreteDark, Mat.Concrete)
	local doorX
	if enter then
		doorX = Interior.storefront(m, cf, W, D, fh, wc, wm, groundName, rng)
		if F == 1 then
			Builder.lbox(m, cf, V3(0, fh - 0.4, 0), V3(W, 0.8, D), wc, wm)
		end
		m:SetAttribute("Enterable", true)
	else
		-- 닫힌 1층: 진열창 + 창틀 + 문
		Builder.lbox(m, cf, V3(0, fh / 2, 0), V3(W, fh, D), wc, wm)
		Builder.lbox(m, cf, V3(0, 3.8, front - 0.1), V3(W - 2.4, 6.4, 0.3), Palette.glassDark, Mat.Glass, { Reflectance = 0.1 })
		for _, x in { -W / 6, W / 6 } do
			Builder.lbox(m, cf, V3(x, 3.8, front - 0.2), V3(0.35, 6.4, 0.3), Palette.metalDark, Mat.Metal)
		end
		doorX = W * 0.28
		Builder.lbox(m, cf, V3(doorX, 3.4, front - 0.2), V3(3.6, 6.8, 0.3), Palette.metalDark, Mat.Metal)
	end
	-- 1층 간판 (+ 차양)
	local set = rng:pick(Palette.signSets)
	Text.sign(m, cf * CFrame.new(0, fh - 1.6, front - 0.4), V3(W - 1, 2.6, 0.6), groundName, {
		bg = set.bg,
		color = set.fg,
		ppu = 18,
		glow = o.neon and 1.4 or nil,
	})
	if rng:chance(0.35) then
		Builder.box(m, V3(W - 1.6, 0.25, 3.4), cf * CFrame.new(0, fh - 3.0, front - 1.7) * CFrame.Angles(-0.28, 0, 0), set.bg, Mat.Fabric)
	end
	-- 위층: 창 + 창턱 + 층별 간판 + 실외기
	local signY = {}
	for f = 2, F do
		local y0 = (f - 1) * fh
		local wy = y0 + fh * 0.55
		Builder.lbox(m, cf, V3(0, wy, front - 0.06), V3(W - 3, fh * 0.42, 0.2), Palette.glassWindow, Mat.Glass, { Reflectance = 0.12 })
		Builder.lbox(
			m,
			cf,
			V3(0, wy - fh * 0.21 - 0.2, front - 0.3),
			V3(W - 2.4, 0.35, 0.7),
			Palette.concrete,
			Mat.Concrete,
			{ CastShadow = false }
		)
		if o.sides then
			for _, sx in { -1, 1 } do
				Builder.lbox(m, cf, V3(sx * (W / 2 + 0.06), wy, 0), V3(0.2, fh * 0.42, D - 3), Palette.glassWindow, Mat.Glass)
			end
		end
		if rng:chance(0.5) then
			Builder.lbox(m, cf, V3(0, wy, -front + 0.06), V3(W - 4, fh * 0.36, 0.2), Palette.glassWindow, Mat.Glass)
		end
		if rng:chance(o.signChance or 0.6) then
			local s2 = rng:pick(Palette.signSets)
			local sw = W * rng:range(0.45, 0.85)
			Text.sign(
				m,
				cf * CFrame.new(rng:range(-(W - sw) / 2, (W - sw) / 2), y0 + 1.6, front - 0.35),
				V3(sw, 2.2, 0.5),
				rng:pick(o.upperNames or Names.upper),
				{
					bg = s2.bg,
					color = s2.fg,
					ppu = 16,
					glow = o.neon and 1.2 or nil,
				}
			)
			signY[f] = true
		end
		if rng:chance(0.3) then
			local ax = rng:sign() * (W / 2 - 2.6)
			Props.acUnit(m, cf * CFrame.new(ax, y0 + (signY[f] and 4.4 or 1.6), front - 0.8))
		end
	end
	-- 창 세로 문설주 (위층 전체 높이)
	if F > 1 then
		local nb = math.max(1, math.floor((W - 3) / 7))
		for k = 1, nb - 1 do
			local x = -(W - 3) / 2 + k * (W - 3) / nb
			Builder.lbox(m, cf, V3(x, fh + (H - fh) / 2, front - 0.16), V3(0.45, H - fh - 1, 0.32), wc, wm, { CastShadow = false })
		end
	end
	-- 세로 간판
	if F >= 3 and rng:chance(0.65) then
		local s3 = rng:pick(Palette.signSets)
		local vh = (F - 1) * fh * 0.75
		local sx = rng:sign() * (W / 2 - 1.6)
		Text.sign(
			m,
			cf * CFrame.new(sx, fh + vh / 2 + 1, front - 2.0) * CFrame.Angles(0, -math.pi / 2, 0),
			V3(3.6, vh, 0.6),
			Text.vertical(rng:pick(Names.upper)),
			{
				bg = s3.bg,
				color = s3.fg,
				both = true,
				ppu = 14,
				scaleX = 0.7,
				glow = o.neon and 1.4 or nil,
			}
		)
	end
	-- 노란 가스 배관 (옆벽)
	if F >= 2 and rng:chance(0.4) then
		Builder.lbox(m, cf, V3((W / 2 + 0.25) * rng:sign(), H / 2, -front - 2), V3(0.35, H - 1, 0.35), Palette.tankYellow, Mat.Metal)
	end
	rooftop(m, cf, W, D, H, rng, rng:chance(0.7))
	if o.ladder ~= false and rng:chance(0.45) then
		ladder(m, cf, W / 2 - 2.5, -front + 1.05, H)
	end
	return m, doorX
end

------------------------------------------------------------------------
local GLASS = {
	{ Palette.glassBlue, Palette.white },
	{ Palette.glassTeal, Palette.concrete },
	{ Palette.glassDark, Palette.metal },
	{ Palette.glassSilver, Palette.metalDark },
	{ Color3.fromRGB(120, 150, 170), Palette.white },
	{ Color3.fromRGB(60, 90, 110), Color3.fromRGB(200, 196, 186) },
}

function Modern.office(parent, cf, o, rng)
	local m = Builder.model(parent, "Office")
	local W, D, F = o.W, o.D, o.floors
	local fh = o.floorH or 12
	local glass = o.glass or rng:pick(GLASS)
	local tiers = o.tiers or (F > 18 and rng:int(1, 3) or 1)
	local y = 0
	local w, d = W, D
	-- 로비 (들어갈 수 있음) + 정면 캐노피
	Interior.lobby(m, cf, w - 3, d - 3, 14, glass[2], rng)
	Builder.lbox(m, cf, V3(0, 14.5, -d / 2 - 2), V3(w * 0.6, 0.8, 5), glass[2], Mat.Metal)
	for _, sx in { -1, 1 } do
		Builder.lbox(m, cf, V3(sx * (w / 2 - 0.7), 7, -d / 2 + 0.7), V3(1.4, 14, 1.4), glass[2], Mat.SmoothPlastic)
		Builder.lbox(m, cf, V3(sx * (w / 2 - 0.7), 7, d / 2 - 0.7), V3(1.4, 14, 1.4), glass[2], Mat.SmoothPlastic)
	end
	m:SetAttribute("Enterable", true)
	y = 14
	local floorsLeft = F - 1
	for t = 1, tiers do
		local tf = (t == tiers) and floorsLeft or math.floor(floorsLeft * rng:range(0.45, 0.65))
		floorsLeft -= tf
		local h = tf * fh
		Builder.lbox(m, cf, V3(0, y + h / 2, 0), V3(w - 0.6, h, d - 0.6), glass[1], Mat.Glass, { Reflectance = 0.1 })
		-- 층 띠 (사방을 한 번에 두르는 판)
		local stepF = (o.bandEvery or 2)
		for f = 0, tf - 1, stepF do
			Builder.lbox(m, cf, V3(0, y + f * fh + 0.4, 0), V3(w + 0.3, 0.9, d + 0.3), glass[2], Mat.SmoothPlastic, { CastShadow = false })
		end
		-- 세로 멀리언 (외벽에서 튀어나온 핀)
		local fin = { CastShadow = false }
		local nw, nd = math.max(1, math.floor(w / 8)), math.max(1, math.floor(d / 8))
		for k = 1, nw - 1 do
			local x = -w / 2 + k * w / nw
			Builder.lbox(m, cf, V3(x, y + h / 2, -d / 2 + 0.1), V3(0.5, h, 0.8), glass[2], Mat.SmoothPlastic, fin)
			Builder.lbox(m, cf, V3(x, y + h / 2, d / 2 - 0.1), V3(0.5, h, 0.8), glass[2], Mat.SmoothPlastic, fin)
		end
		for k = 1, nd - 1 do
			local z = -d / 2 + k * d / nd
			Builder.lbox(m, cf, V3(-w / 2 + 0.1, y + h / 2, z), V3(0.8, h, 0.5), glass[2], Mat.SmoothPlastic, fin)
			Builder.lbox(m, cf, V3(w / 2 - 0.1, y + h / 2, z), V3(0.8, h, 0.5), glass[2], Mat.SmoothPlastic, fin)
		end
		-- 모서리 기둥
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				Builder.lbox(m, cf, V3(sx * (w / 2 - 0.3), y + h / 2, sz * (d / 2 - 0.3)), V3(1.4, h, 1.4), glass[2], Mat.SmoothPlastic)
			end
		end
		y += h
		if t < tiers then
			Builder.lbox(m, cf, V3(0, y + 0.4, 0), V3(w + 1, 0.8, d + 1), glass[2], Mat.Concrete)
			w = math.max(16, w * rng:range(0.7, 0.85))
			d = math.max(14, d * rng:range(0.7, 0.85))
		end
	end
	-- 옥상: 지붕판 + 난간 + 기계실 + 냉각탑 (+ 헬리패드)
	Builder.lbox(m, cf, V3(0, y + 0.3, 0), V3(w, 0.6, d), Palette.concreteDark, Mat.Concrete)
	Builder.lbox(m, cf, V3(0, y + 3, d * 0.15), V3(w * 0.45, 6, d * 0.4), glass[2], Mat.Concrete)
	for _, sx in { -1, 1 } do
		Builder.cylY(m, 4, 5, cf * CFrame.new(sx * w * 0.3, y + 2.6, d * 0.25), Palette.metal, Mat.Metal)
	end
	for _, sz in { -1, 1 } do
		Builder.lbox(m, cf, V3(0, y + 1.6, sz * (d / 2 - 0.2)), V3(w, 2.6, 0.4), glass[2], Mat.Metal, { CastShadow = false })
	end
	if F >= 24 and w >= 30 then
		Builder.cylY(m, 0.3, math.min(w, d) * 0.55, cf * CFrame.new(0, y + 0.75, -d * 0.18), Palette.metalDark, Mat.Concrete)
		local hp =
			Builder.lbox(m, cf, V3(0, y + 0.95, -d * 0.18), V3(6, 0.1, 6), Palette.metalDark, Mat.SmoothPlastic, { CanCollide = false })
		Text.surface(hp, "H", { face = Enum.NormalId.Top, color = Palette.white, ppu = 12 })
	end
	if o.antenna or rng:chance(0.4) then
		Builder.cylY(m, 26, 1, cf * CFrame.new(w * 0.15, y + 19, d * 0.15), Palette.metal, Mat.Metal)
		Builder.box(m, V3(0.8, 0.8, 0.8), cf * CFrame.new(w * 0.15, y + 32.4, d * 0.15), Palette.busRed, Mat.Neon)
	end
	-- 회사 간판 (꼭대기 정면)
	if o.company ~= false then
		local name = o.company or rng:pick(Names.offices)
		local sign = Builder.lbox(m, cf, V3(0, y + 4.6, -d / 2 - 0.3), V3(w * 0.6, 4, 0.3), glass[2], Mat.SmoothPlastic)
		Text.surface(sign, name, { color = Palette.dancheongBlue, ppu = 10, maxDistance = 1500 })
	end
	return m, y
end

------------------------------------------------------------------------
function Modern.apartment(parent, cf, o, _rng)
	local m = Builder.model(parent, "Apartment_" .. (o.number or ""))
	local W, D, F = o.W or 96, o.D or 20, o.floors or 20
	local fh = o.floorH or 9
	local H = F * fh + 4
	local accent = o.accent or Palette.aptAccent
	local core = Builder.lbox(m, cf, V3(0, H / 2, 0), V3(W, H, D), Palette.aptWhite, Mat.Concrete)
	-- 동 번호 (양쪽 옆벽 위쪽)
	local label = tostring(o.number or 101)
	for _, face in { Enum.NormalId.Left, Enum.NormalId.Right } do
		Text.surface(core, label, {
			face = face,
			ppu = 8,
			color = accent,
			labelPos = UDim2.fromScale(0.5, 0.08),
			labelSize = UDim2.fromScale(0.75, 0.07),
			maxDistance = 1800,
		})
	end
	-- 정면(남향) 브랜드
	Text.surface(core, o.brand or Names.apartments[1], {
		face = Enum.NormalId.Front,
		ppu = 8,
		color = accent,
		labelPos = UDim2.fromScale(0.5, 0.035),
		labelSize = UDim2.fromScale(0.4, 0.035),
		maxDistance = 1800,
	})
	-- 층마다 발코니 슬래브 + 유리 난간 + 창 (앞), 작은 창 띠 (뒤)
	local rail = { Transparency = 0.45, CastShadow = false, Reflectance = 0.1 }
	for f = 1, F do
		local y0 = 4 + (f - 1) * fh
		Builder.lbox(m, cf, V3(0, y0, -1.0), V3(W + 0.8, 0.8, D + 2.8), Palette.white, Mat.SmoothPlastic, { CastShadow = false })
		Builder.lbox(
			m,
			cf,
			V3(0, y0 + fh * 0.5, -D / 2 - 0.15),
			V3(W - 4, fh - 3, 0.3),
			Palette.glassWindow,
			Mat.Glass,
			{ Reflectance = 0.1 }
		)
		Builder.lbox(m, cf, V3(0, y0 + 1.9, -D / 2 - 2.2), V3(W - 1, 3, 0.25), Color3.fromRGB(200, 220, 230), Mat.Glass, rail)
		Builder.lbox(m, cf, V3(0, y0 + fh * 0.55, D / 2 + 0.1), V3(W - 8, fh * 0.35, 0.25), Palette.glassWindow, Mat.Glass)
	end
	-- 세대 사이 칸막이벽 (발코니를 세대별로 나눔)
	local units = math.max(2, math.floor(W / 12))
	for k = 0, units do
		local x = -W / 2 + 0.3 + k * (W - 0.6) / units
		Builder.lbox(m, cf, V3(x, H / 2 + 1, -D / 2 - 1.2), V3(0.6, H - 2, 2.4), Palette.aptWhite, Mat.Concrete, { CastShadow = false })
	end
	-- 측면 색띠 & 계단실
	for _, sx in { -1, 1 } do
		Builder.lbox(m, cf, V3(sx * (W / 2 + 0.15), H / 2, 0), V3(0.3, H - 6, D * 0.25), accent, Mat.SmoothPlastic)
	end
	for _, x in { -W / 4, W / 4 } do
		Builder.lbox(m, cf, V3(x, H / 2 + 2, D / 2 + 3), V3(9, H + 4, 6), Palette.aptWhite, Mat.Concrete)
		Builder.lbox(m, cf, V3(x, 4, D / 2 + 8), V3(10, 0.6, 5), accent, Mat.SmoothPlastic)
	end
	Builder.lbox(m, cf, V3(0, H + 3, D * 0.1), V3(W * 0.25, 6, D * 0.6), Palette.aptWhite, Mat.Concrete)
	Builder.lbox(m, cf, V3(0, H + 0.6, 0), V3(W, 1.2, D), Palette.concreteDark, Mat.Concrete)
	return m
end

------------------------------------------------------------------------
function Modern.villa(parent, cf, o, rng)
	local m = Builder.model(parent, "Villa")
	local W, D, F = o.W or 34, o.D or 30, o.floors or 4
	local fh = 9.5
	local pil = 8.5
	local brick = rng:pick({ Palette.brickRed, Palette.brickBrown, Palette.brickBeige, Color3.fromRGB(170, 96, 70) })
	-- 필로티 기둥 + 천장
	for _, sx in { -1, 0, 1 } do
		for _, sz in { -1, 1 } do
			Builder.lbox(m, cf, V3(sx * (W / 2 - 1), pil / 2, sz * (D / 2 - 1)), V3(1.8, pil, 1.8), Palette.concrete, Mat.Concrete)
		end
	end
	Builder.lbox(m, cf, V3(W / 4, pil / 2, D / 4), V3(W / 2, pil, D / 2), Palette.concrete, Mat.Concrete)
	local H = pil + F * fh
	Builder.lbox(m, cf, V3(0, pil + F * fh / 2, 0), V3(W, F * fh, D), brick, Mat.Brick)
	for f = 1, F do
		local y0 = pil + (f - 1) * fh
		for _, x in { -W / 4, W / 4 } do
			Builder.lbox(m, cf, V3(x, y0 + fh * 0.55, -D / 2 - 0.1), V3(W * 0.36, fh * 0.45, 0.25), Palette.glassWindow, Mat.Glass)
			Builder.lbox(m, cf, V3(x, y0 + fh * 0.3, -D / 2 - 0.3), V3(W * 0.38, 0.4, 0.6), Palette.white, Mat.SmoothPlastic)
		end
		Builder.lbox(m, cf, V3(W / 2 + 0.1, y0 + fh * 0.55, D * 0.2), V3(0.25, fh * 0.4, D * 0.3), Palette.glassWindow, Mat.Glass)
	end
	-- 옥상
	Builder.lbox(m, cf, V3(0, H + 0.1, 0), V3(W - 1, 0.2, D - 1), Palette.roofGreen, Mat.SmoothPlastic, { CastShadow = false })
	Builder.cylY(
		m,
		4,
		4.6,
		cf * CFrame.new(-W / 4, H + 2.1, D / 4),
		rng:chance(0.5) and Palette.tankBlue or Palette.tankYellow,
		Mat.SmoothPlastic
	)
	Builder.lbox(m, cf, V3(W / 4, H + 3.6, D / 4), V3(9, 7.2, 8), brick, Mat.Brick)
	-- 옥상 난간 (사방)
	Builder.lbox(m, cf, V3(0, H + 1.3, -D / 2 + 0.2), V3(W, 2.6, 0.4), Palette.metal, Mat.Metal)
	Builder.lbox(m, cf, V3(0, H + 1.3, D / 2 - 0.2), V3(W, 2.6, 0.4), Palette.metal, Mat.Metal)
	for _, sx in { -1, 1 } do
		Builder.lbox(m, cf, V3(sx * (W / 2 - 0.2), H + 1.3, 0), V3(0.4, 2.6, D - 0.8), Palette.metal, Mat.Metal)
	end
	-- 빌라 이름판, 노란 가스 배관, 실외기
	local plate = Builder.lbox(m, cf, V3(W / 4, pil + 1.2, -D / 2 - 0.15), V3(8, 1.6, 0.2), Palette.white, Mat.SmoothPlastic)
	Text.surface(plate, rng:pick(Names.villas), { color = Palette.black, ppu = 16 })
	Builder.lbox(m, cf, V3(-W / 2 - 0.25, pil + F * fh / 2, -D / 2 + 3), V3(0.35, F * fh, 0.35), Palette.tankYellow, Mat.Metal)
	for f = 1, F do
		if rng:chance(0.45) then
			Props.acUnit(m, cf * CFrame.new(W / 2 + 0.7, pil + (f - 1) * fh + 1.6, -D / 4) * CFrame.Angles(0, -math.pi / 2, 0))
		end
	end
	-- 필로티 주차장 바닥선 + 차
	Builder.lbox(m, cf, V3(0.2, 0.03, -D / 4), V3(0.3, 0.06, D / 2 - 2), Palette.laneWhite, Mat.SmoothPlastic, { CanCollide = false })
	if o.car ~= false and rng:chance(0.7) then
		Props.car(m, cf * CFrame.new(-W / 4, 0, -D / 4 + 2) * CFrame.Angles(0, rng:chance(0.5) and 0 or math.pi, 0), rng)
	end
	if o.car ~= false and rng:chance(0.3) then
		Props.scooter(m, cf * CFrame.new(W / 8, 0, -D / 2 + 3) * CFrame.Angles(0, math.pi / 2, 0), rng)
	end
	return m
end

------------------------------------------------------------------------
function Modern.smallHouse(parent, cf, o, rng)
	local W, D, Hh = o.W or 13, o.D or 11, o.H or 9
	local wall = rng:pick(Palette.pastels)
	local roof = rng:pick(Palette.pastels)
	Builder.lbox(parent, cf, V3(0, Hh / 2, 0), V3(W, Hh, D), wall, Mat.Plaster)
	Builder.lbox(parent, cf, V3(0, Hh + 0.3, 0), V3(W + 0.6, 0.6, D + 0.6), roof, Mat.SmoothPlastic)
	Builder.lbox(parent, cf, V3(-W * 0.2, Hh * 0.55, -D / 2 - 0.1), V3(3, 3, 0.2), Palette.glassWindow, Mat.Glass)
	Builder.lbox(parent, cf, V3(W * 0.25, 3, -D / 2 - 0.1), V3(2.6, 6, 0.2), Palette.woodDark, Mat.Wood)
	if rng:chance(0.45) then
		Builder.cylY(
			parent,
			3,
			3.2,
			cf * CFrame.new(W * 0.2, Hh + 2.1, D * 0.15),
			rng:chance(0.5) and Palette.tankBlue or Palette.tankYellow,
			Mat.SmoothPlastic
		)
	end
end

function Modern.warehouse(parent, cf, o, _rng)
	local m = Builder.model(parent, "Warehouse")
	local W, D, H = o.W or 80, o.D or 50, o.H or 26
	Builder.lbox(m, cf, V3(0, H / 2, 0), V3(W, H, D), Color3.fromRGB(200, 204, 208), Mat.CorrodedMetal)
	Builder.lbox(m, cf, V3(0, H + 1, 0), V3(W + 1, 2, D + 1), Palette.busBlue, Mat.Metal)
	for i = -1, 1 do
		Builder.lbox(m, cf, V3(i * W / 3.4, 7, -D / 2 - 0.1), V3(W / 5, 14, 0.3), Palette.metalDark, Mat.Metal)
	end
	if o.label then
		local sign = Builder.lbox(m, cf, V3(0, H - 4, -D / 2 - 0.2), V3(W * 0.7, 5, 0.3), Palette.white)
		Text.surface(sign, o.label, { color = Palette.busBlue, ppu = 10, maxDistance = 900 })
	end
	return m
end

-- 편의점 (공원·강변용 단층)
function Modern.kiosk(parent, cf, name)
	local m = Builder.model(parent, "Kiosk")
	Builder.lbox(m, cf, V3(0, 5, 0), V3(22, 10, 14), Palette.white, Mat.SmoothPlastic)
	Builder.lbox(m, cf, V3(0, 4, -7.1), V3(19, 7, 0.3), Palette.glassDark, Mat.Glass)
	Text.sign(m, cf * CFrame.new(0, 9.2, -7.4), V3(22, 2, 0.5), name or "편의점 24시", { bg = Palette.busGreen, ppu = 18 })
	Builder.lbox(m, cf, V3(0, 7.8, -11), V3(22, 0.4, 8), Palette.busGreen, Mat.Fabric)
	return m
end

return Modern
