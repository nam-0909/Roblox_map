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

------------------------------------------------------------------------
function Modern.shop(parent, cf, o, rng)
	local m = Builder.model(parent, "Shop")
	local W, D, F = o.W, o.D, o.floors
	local fh = o.floorH or 10
	local H = F * fh
	local wallSet = o.wall or rng:pick(SHOP_WALLS)
	Builder.lbox(m, cf, V3(0, H / 2, 0), V3(W, H, D), wallSet[1], wallSet[2])
	-- 1층 상점 유리 + 문
	Builder.lbox(m, cf, V3(0, 3.8, -D / 2 - 0.1), V3(W - 2.4, 6.4, 0.3), Palette.glassDark, Mat.Glass)
	Builder.lbox(m, cf, V3(W * 0.28, 3.4, -D / 2 - 0.2), V3(3.6, 6.8, 0.3), Palette.metalDark, Mat.Metal)
	-- 1층 간판
	local set = rng:pick(Palette.signSets)
	local nameList = o.groundNames or Names.ground
	Text.sign(m, cf * CFrame.new(0, fh - 1.6, -D / 2 - 0.4), V3(W - 1, 2.6, 0.6), rng:pick(nameList), {
		bg = set.bg,
		color = set.fg,
		ppu = 18,
		glow = o.neon and 1.4 or nil,
	})
	-- 위층: 창 띠 + 층별 간판
	for f = 2, F do
		local y0 = (f - 1) * fh
		Builder.lbox(m, cf, V3(0, y0 + fh * 0.55, -D / 2 - 0.08), V3(W - 3, fh * 0.42, 0.2), Palette.glassWindow, Mat.Glass)
		if o.sides then
			for _, sx in { -1, 1 } do
				Builder.lbox(m, cf, V3(sx * (W / 2 + 0.08), y0 + fh * 0.55, 0), V3(0.2, fh * 0.42, D - 3), Palette.glassWindow, Mat.Glass)
			end
		end
		if rng:chance(o.signChance or 0.6) then
			local s2 = rng:pick(Palette.signSets)
			local sw = W * rng:range(0.45, 0.85)
			Text.sign(
				m,
				cf * CFrame.new(rng:range(-(W - sw) / 2, (W - sw) / 2), y0 + 1.6, -D / 2 - 0.35),
				V3(sw, 2.2, 0.5),
				rng:pick(o.upperNames or Names.upper),
				{
					bg = s2.bg,
					color = s2.fg,
					ppu = 16,
					glow = o.neon and 1.2 or nil,
				}
			)
		end
	end
	-- 세로 간판
	if F >= 3 and rng:chance(0.65) then
		local s3 = rng:pick(Palette.signSets)
		local vh = (F - 1) * fh * 0.75
		local sx = rng:sign() * (W / 2 - 1.6)
		Text.sign(
			m,
			cf * CFrame.new(sx, fh + vh / 2 + 1, -D / 2 - 2.0) * CFrame.Angles(0, -math.pi / 2, 0),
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
	rooftop(m, cf, W, D, H, rng, rng:chance(0.7))
	return m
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
	-- 로비
	Builder.lbox(m, cf, V3(0, 7, 0), V3(w - 3, 14, d - 3), Palette.glassDark, Mat.Glass)
	Builder.lbox(m, cf, V3(0, 14.5, -d / 2 - 2), V3(w * 0.6, 0.8, 5), glass[2], Mat.Metal)
	y = 14
	local floorsLeft = F - 1
	for t = 1, tiers do
		local tf = (t == tiers) and floorsLeft or math.floor(floorsLeft * rng:range(0.45, 0.65))
		floorsLeft -= tf
		local h = tf * fh
		Builder.lbox(m, cf, V3(0, y + h / 2, 0), V3(w, h, d), glass[1], Mat.Glass, { Reflectance = 0.06 })
		-- 층 띠 (사방을 한 번에 두르는 판)
		local stepF = (o.bandEvery or 2)
		for f = 0, tf - 1, stepF do
			Builder.lbox(m, cf, V3(0, y + f * fh + 0.4, 0), V3(w + 0.5, 0.9, d + 0.5), glass[2], Mat.SmoothPlastic, { CastShadow = false })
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
	-- 옥상 크라운
	Builder.lbox(m, cf, V3(0, y + 3, 0), V3(w * 0.7, 6, d * 0.7), glass[2], Mat.Concrete)
	if o.antenna or rng:chance(0.4) then
		Builder.cylY(m, 26, 1, cf * CFrame.new(w * 0.15, y + 19, 0), Palette.metal, Mat.Metal)
		Builder.box(m, V3(0.8, 0.8, 0.8), cf * CFrame.new(w * 0.15, y + 32.4, 0), Palette.busRed, Mat.Neon)
	end
	-- 회사 간판 (꼭대기)
	if o.company ~= false then
		local name = o.company or rng:pick(Names.offices)
		local sign = Builder.lbox(m, cf, V3(0, y + 3, -d * 0.35 - 0.2), V3(w * 0.6, 4, 0.3), glass[2], Mat.SmoothPlastic)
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
	-- 층마다 발코니 띠 + 창
	for f = 1, F do
		local y0 = 4 + (f - 1) * fh
		Builder.lbox(m, cf, V3(0, y0, 0), V3(W + 0.8, 0.8, D + 0.8), Palette.white, Mat.SmoothPlastic, { CastShadow = false })
		Builder.lbox(m, cf, V3(0, y0 + fh * 0.5, -D / 2 - 0.15), V3(W - 4, fh - 3, 0.3), Palette.glassWindow, Mat.Glass)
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
	Builder.lbox(m, cf, V3(0, H + 1.3, -D / 2 + 0.2), V3(W, 2.6, 0.4), Palette.metal, Mat.Metal)
	if o.car ~= false and rng:chance(0.7) then
		local Props = require(script.Parent.Props)
		Props.car(m, cf * CFrame.new(-W / 4, 0, -D / 4 + 2) * CFrame.Angles(0, rng:chance(0.5) and 0 or math.pi, 0), rng)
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
