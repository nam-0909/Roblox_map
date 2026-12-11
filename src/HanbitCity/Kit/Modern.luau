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
		Builder.lbox(m, cf, V3(0, fh / 2, 0), V3(W, fh, D), wc, wm)
		doorX = W * 0.28
		if rng:chance(0.35) then
			-- 닫힌 1층 ①: 내려진 셔터 (셔터 박스 + 골판 줄 + 아래 손잡이 바)
			local sw = W - 2.4
			Builder.lbox(m, cf, V3(0, 3.6, front - 0.15), V3(sw, 7.2, 0.3), Color3.fromRGB(176, 178, 180), Mat.Metal)
			Builder.detail(m, cf, V3(0, 7.6, front - 0.45), V3(sw + 0.4, 0.9, 0.9), Palette.metalDark, Mat.Metal)
			for k = 1, 5 do
				Builder.detail(m, cf, V3(0, k * 1.2, front - 0.32), V3(sw, 0.12, 0.06), Color3.fromRGB(140, 142, 146), Mat.Metal)
			end
			Builder.detail(m, cf, V3(0, 0.35, front - 0.36), V3(sw, 0.3, 0.14), Palette.metalDark, Mat.Metal)
		else
			-- 닫힌 1층 ②: 진열창 (창틀 + 가로살 + 아래 굽도리) + 유리문 (손잡이)
			Builder.lbox(m, cf, V3(0, 3.8, front - 0.1), V3(W - 2.4, 6.4, 0.3), Palette.glassDark, Mat.Glass, { Reflectance = 0.1 })
			for _, x in { -W / 6, W / 6 } do
				Builder.lbox(m, cf, V3(x, 3.8, front - 0.2), V3(0.35, 6.4, 0.3), Palette.metalDark, Mat.Metal)
			end
			Builder.detail(m, cf, V3(0, 5.6, front - 0.28), V3(W - 2.4, 0.25, 0.2), Palette.metalDark, Mat.Metal)
			Builder.detail(m, cf, V3(0, 0.5, front - 0.3), V3(W - 2.4, 1.0, 0.25), Palette.graniteDark, Mat.Granite)
			Builder.lbox(m, cf, V3(doorX, 3.4, front - 0.2), V3(3.6, 6.8, 0.3), Palette.metalDark, Mat.Metal)
			Builder.detail(m, cf, V3(doorX - 1.3, 3.4, front - 0.45), V3(0.18, 2.2, 0.18), Palette.metal, Mat.Metal)
		end
	end
	-- 정면 양옆 기둥 (벽면보다 튀어나와 그림자와 깊이를 만든다)
	for _, sx in { -1, 1 } do
		Builder.lbox(m, cf, V3(sx * (W / 2 - 0.6), H / 2, front - 0.25), V3(1.2, H, 0.5), wc, wm, { CastShadow = false })
	end
	-- 빗물 홈통 (옆 모서리 위에서 바닥까지)
	Builder.detail(m, cf, V3(rng:sign() * (W / 2 + 0.2), H / 2, front + 0.5), V3(0.35, H, 0.35), Palette.metal, Mat.Metal)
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
	local frame = rng:pick({ Palette.white, Palette.metalDark, Palette.metal })
	for f = 2, F do
		local y0 = (f - 1) * fh
		local wy = y0 + fh * 0.55
		local win =
			Builder.lbox(m, cf, V3(0, wy, front - 0.06), V3(W - 3, fh * 0.42, 0.2), Palette.glassWindow, Mat.Glass, { Reflectance = 0.12 })
		-- 창틀: 위 틀 + 가로살 (위 고정창 / 아래 미닫이 경계)
		Builder.detail(m, cf, V3(0, wy + fh * 0.21 + 0.12, front - 0.2), V3(W - 2.8, 0.3, 0.3), frame, Mat.Metal)
		Builder.detail(m, cf, V3(0, wy + fh * 0.08, front - 0.19), V3(W - 3, 0.2, 0.22), frame, Mat.Metal)
		-- 층 띠 (슬래브 선)
		if f >= 3 then
			Builder.detail(m, cf, V3(0, y0 + 0.25, front - 0.12), V3(W - 1, 0.5, 0.25), Palette.concrete, Mat.Concrete)
		end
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
		elseif rng:chance(0.45) then
			-- 간판 대신 유리창에 붙인 글씨 (학원·사무실 시트지)
			local tc = rng:pick({ Palette.white, Palette.tankYellow, Color3.fromRGB(255, 120, 120) })
			Text.surface(win, rng:pick(o.upperNames or Names.upper), { color = tc, ppu = 10, maxDistance = 350 })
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
	-- 위층 계단 입구 옆 층별 안내판
	if F >= 3 and not enter then
		local lines = {}
		for f = F, 2, -1 do
			table.insert(lines, f .. "F " .. rng:pick(o.upperNames or Names.upper))
		end
		Text.sign(m, cf * CFrame.new(doorX + 2.6, 4.4, front - 0.45), V3(1.6, 3.2, 0.2), table.concat(lines, "\n"), {
			bg = Palette.metalDark,
			color = Palette.white,
			ppu = 24,
			scaleX = 0.9,
		})
	end
	rooftop(m, cf, W, D, H, rng, rng:chance(0.7))
	-- 옥상 철골 광고판 (기둥 2 + 가새 2 + 판)
	if F >= 3 and W >= 18 and rng:chance(0.14) then
		local bw, bh = W * 0.7, 6
		local bz = front + 5.5
		for _, sx in { -1, 1 } do
			Builder.lbox(m, cf, V3(sx * bw * 0.4, H + 4, bz), V3(0.5, 8, 0.5), Palette.metalDark, Mat.Metal)
			Builder.beam(
				m,
				cf * V3(sx * bw * 0.4, H + 6, bz),
				cf * V3(sx * bw * 0.4, H + 0.2, bz + 4),
				0.35,
				0.35,
				Palette.metalDark,
				Mat.Metal
			)
		end
		local s4 = rng:pick(Palette.signSets)
		Text.sign(m, cf * CFrame.new(0, H + 8 + bh / 2 - 1, bz), V3(bw, bh, 0.5), rng:pick(Names.offices), {
			bg = s4.bg,
			color = s4.fg,
			ppu = 8,
			glow = o.neon and 1.2 or nil,
		})
	end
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
	Builder.farLOD(m)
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
		local stepF = (o.bandEvery or 1)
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
	Builder.farLOD(m)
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
	-- 세대마다: 창 세로살 두 줄 (전 층을 한 부재로) + 실외기실 루버
	local uw = (W - 0.6) / units
	for k = 0, units - 1 do
		local xc = -W / 2 + 0.3 + (k + 0.5) * uw
		for _, t in { -1 / 6, 1 / 6 } do
			Builder.detail(m, cf, V3(xc + t * uw, H / 2 + 1, -D / 2 - 0.4), V3(0.35, H - 6, 0.2), Palette.white, Mat.SmoothPlastic)
		end
		Builder.detail(m, cf, V3(xc + uw / 2 - 2.2, H / 2 + 1, -D / 2 - 0.45), V3(2.4, H - 6, 0.25), Palette.metal, Mat.Metal)
	end
	-- 옥상 장식 틀 (단지 상징 크라운)
	for _, sx in { -1, 1 } do
		Builder.lbox(m, cf, V3(sx * W * 0.3, H + 5, -D / 2 + 1), V3(1.2, 10, 1.2), accent, Mat.SmoothPlastic)
	end
	Builder.lbox(m, cf, V3(0, H + 9.4, -D / 2 + 1), V3(W * 0.6 + 1.2, 1.2, 1.2), accent, Mat.SmoothPlastic)
	-- 측면 색띠 & 계단실
	for _, sx in { -1, 1 } do
		Builder.lbox(m, cf, V3(sx * (W / 2 + 0.15), H / 2, 0), V3(0.3, H - 6, D * 0.25), accent, Mat.SmoothPlastic)
	end
	for _, x in { -W / 4, W / 4 } do
		Builder.lbox(m, cf, V3(x, H / 2 + 2, D / 2 + 3), V3(9, H + 4, 6), Palette.aptWhite, Mat.Concrete)
		Builder.lbox(m, cf, V3(x, 8.2, D / 2 + 8), V3(10, 0.6, 5), accent, Mat.SmoothPlastic)
		-- 공동현관: 유리문 + 문틀 + 현관등 + 라인 번호
		Builder.detail(m, cf, V3(x, 3.6, D / 2 + 6.06), V3(4.4, 7.2, 0.12), Palette.glassDark, Mat.Glass)
		Builder.detail(m, cf, V3(x, 7.4, D / 2 + 6.15), V3(5, 0.4, 0.3), Palette.metal, Mat.Metal)
		Builder.detail(m, cf, V3(x + 3.4, 6.2, D / 2 + 6.2), V3(0.7, 0.7, 0.4), Color3.fromRGB(255, 240, 200), Mat.Neon)
		Text.sign(
			m,
			cf * CFrame.new(x, 9.3, D / 2 + 10.2) * CFrame.Angles(0, math.pi, 0),
			V3(4, 1.2, 0.2),
			label .. "동 " .. (x < 0 and "1" or "2") .. "라인",
			{
				bg = accent,
				color = Palette.white,
				ppu = 20,
			}
		)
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
	local band = rng:pick({ Palette.concrete, Palette.graniteWarm, Palette.white })
	local frame = rng:pick({ Palette.white, Palette.white, Palette.metal })
	-- 필로티 기둥
	for _, sx in { -1, 0, 1 } do
		for _, sz in { -1, 1 } do
			Builder.lbox(m, cf, V3(sx * (W / 2 - 1), pil / 2, sz * (D / 2 - 1)), V3(1.8, pil, 1.8), Palette.concrete, Mat.Concrete)
		end
	end
	-- 1층 공동현관 (뒤 오른쪽 상자) + 유리문 + 문틀 + 캐노피 + 계단 + 우편함 + 현관등
	Builder.lbox(m, cf, V3(W / 4, pil / 2, D / 4), V3(W / 2, pil, D / 2), Palette.concrete, Mat.Concrete)
	local ex = W / 4
	Builder.detail(m, cf, V3(ex, 3.6, -0.06), V3(3.8, 7.2, 0.12), Palette.glassDark, Mat.Glass)
	Builder.detail(m, cf, V3(ex, 7.3, -0.15), V3(4.4, 0.4, 0.3), frame, Mat.Metal)
	for _, sx in { -1, 1 } do
		Builder.detail(m, cf, V3(ex + sx * 2.05, 3.6, -0.15), V3(0.3, 7.2, 0.3), frame, Mat.Metal)
	end
	Builder.lbox(m, cf, V3(ex, 7.9, -1.3), V3(6, 0.35, 2.6), Palette.metalDark, Mat.Metal)
	Builder.lbox(m, cf, V3(ex, 0.2, -1.0), V3(6, 0.4, 2), Palette.granite, Mat.Granite)
	Builder.detail(m, cf, V3(ex + 4.4, 3.8, -0.2), V3(3.2, 2.4, 0.4), Palette.metal, Mat.Metal)
	Builder.detail(m, cf, V3(ex - 2.9, 6.6, -0.25), V3(0.6, 0.6, 0.5), Color3.fromRGB(255, 240, 200), Mat.Neon)
	-- 필로티 천장 조명 + 주차선 + 카스토퍼
	for _, x in { -W / 4, W / 8 } do
		Builder.detail(m, cf, V3(x, pil - 0.06, -D / 4), V3(3, 0.12, 1.0), Color3.fromRGB(250, 248, 236), Mat.Neon)
	end
	Builder.lbox(m, cf, V3(0.2, 0.03, -D / 4), V3(0.3, 0.06, D / 2 - 2), Palette.laneWhite, Mat.SmoothPlastic, { CanCollide = false })
	for _, sx in { -1, 1 } do
		Builder.detail(m, cf, V3(-W / 4 + sx * 1.7, 0.2, 1.2), V3(1.8, 0.4, 0.5), Palette.tankYellow, Mat.Concrete)
	end
	-- 몸체 (붉은 벽돌)
	local H = pil + F * fh
	Builder.lbox(m, cf, V3(0, pil + F * fh / 2, 0), V3(W, F * fh, D), brick, Mat.Brick)
	local ww, wh = W * 0.36, fh * 0.45
	for f = 1, F do
		local y0 = pil + (f - 1) * fh
		local wy = y0 + fh * 0.55
		-- 층 띠 (사방을 한 판으로 두른다)
		Builder.detail(m, cf, V3(0, y0 + 0.3, 0), V3(W + 0.4, 0.6, D + 0.4), band, Mat.Concrete)
		for _, x in { -W / 4, W / 4 } do
			-- 창: 바깥 틀 + 유리 + 가운데 미닫이 살 + 창턱
			Builder.detail(m, cf, V3(x, wy, -D / 2 - 0.06), V3(ww + 0.6, wh + 0.6, 0.12), frame, Mat.Metal)
			Builder.lbox(m, cf, V3(x, wy, -D / 2 - 0.1), V3(ww, wh, 0.25), Palette.glassWindow, Mat.Glass)
			Builder.detail(m, cf, V3(x, wy, -D / 2 - 0.28), V3(0.3, wh, 0.12), frame, Mat.Metal)
			Builder.lbox(m, cf, V3(x, y0 + fh * 0.3, -D / 2 - 0.3), V3(ww + 0.8, 0.4, 0.6), band, Mat.Concrete)
			-- 2층(필로티 바로 위)은 방범창
			if f == 1 then
				for k = -1, 1 do
					Builder.detail(m, cf, V3(x + k * ww / 4, wy, -D / 2 - 0.55), V3(0.16, wh + 0.4, 0.16), Palette.metalDark, Mat.Metal)
				end
				Builder.detail(m, cf, V3(x, wy, -D / 2 - 0.55), V3(ww + 0.4, 0.16, 0.16), Palette.metalDark, Mat.Metal)
			end
		end
		Builder.detail(m, cf, V3(W / 2 + 0.05, wy, D * 0.2), V3(0.12, fh * 0.4 + 0.5, D * 0.3 + 0.5), frame, Mat.Metal)
		Builder.lbox(m, cf, V3(W / 2 + 0.1, wy, D * 0.2), V3(0.25, fh * 0.4, D * 0.3), Palette.glassWindow, Mat.Glass)
		-- 가스 계량기 (가스관 옆)
		Builder.detail(m, cf, V3(-W / 2 - 0.4, y0 + 3.2, -D / 2 + 4.4), V3(0.6, 1.4, 1.1), Palette.metal, Mat.Metal)
		if rng:chance(0.45) then
			local acf = cf * CFrame.new(W / 2 + 0.7, y0 + 1.6, -D / 4) * CFrame.Angles(0, -math.pi / 2, 0)
			Props.acUnit(m, acf)
			Builder.make("Part", m, V3(3.2, 0.2, 1.4), acf * CFrame.new(0, -1.2, 0), Palette.metalDark, Mat.Metal, Builder.DETAIL)
		end
	end
	-- 옥상: 녹색 방수 + 물탱크(받침대) + 계단실(문) + 낮은 벽돌 난간 + 쇠 난간대
	Builder.lbox(m, cf, V3(0, H + 0.1, 0), V3(W - 1, 0.2, D - 1), Palette.roofGreen, Mat.SmoothPlastic, { CastShadow = false })
	Builder.lbox(m, cf, V3(-W / 4, H + 0.5, D / 4), V3(4, 0.8, 4), Palette.metalDark, Mat.Metal)
	Builder.cylY(
		m,
		4,
		4.6,
		cf * CFrame.new(-W / 4, H + 2.9, D / 4),
		rng:chance(0.5) and Palette.tankBlue or Palette.tankYellow,
		Mat.SmoothPlastic
	)
	Builder.lbox(m, cf, V3(W / 4, H + 3.6, D / 4), V3(9, 7.2, 8), brick, Mat.Brick)
	Builder.detail(m, cf, V3(W / 4 - 1.5, H + 3.3, D / 4 - 4.06), V3(3, 6.4, 0.12), Palette.metalDark, Mat.Metal)
	local rails = {
		{ V3(0, 0, -D / 2 + 0.3), V3(W, 0, 0.6) },
		{ V3(0, 0, D / 2 - 0.3), V3(W, 0, 0.6) },
		{ V3(-W / 2 + 0.3, 0, 0), V3(0.6, 0, D - 1.2) },
		{ V3(W / 2 - 0.3, 0, 0), V3(0.6, 0, D - 1.2) },
	}
	for _, r in rails do
		Builder.lbox(m, cf, r[1] + V3(0, H + 0.6, 0), r[2] + V3(0, 1.2, 0), brick, Mat.Brick)
		Builder.lbox(m, cf, r[1] + V3(0, H + 2.6, 0), V3(math.max(r[2].X, 0.3), 0.25, math.max(r[2].Z, 0.3)), Palette.metal, Mat.Metal)
	end
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			Builder.detail(m, cf, V3(sx * (W / 2 - 0.3), H + 1.9, sz * (D / 2 - 0.3)), V3(0.25, 1.4, 0.25), Palette.metal, Mat.Metal)
		end
	end
	-- 옥상 텃밭 (스티로폼 상자) / 위성 안테나
	if rng:chance(0.45) then
		for k = 0, 2 do
			local p = V3(-W / 2 + 3.5 + k * 3, 0, -D / 2 + 3)
			Builder.lbox(m, cf, p + V3(0, H + 0.8, 0), V3(2.6, 1.2, 1.7), Palette.white, Mat.Foil)
			Builder.detail(m, cf, p + V3(0, H + 1.55, 0), V3(2.3, 0.4, 1.4), Palette.leaf, Mat.LeafyGrass)
		end
	end
	if rng:chance(0.3) then
		local dp = cf * CFrame.new(W / 2 - 3, H + 1.6, -D / 2 + 4)
		Builder.detail(m, CFrame.new(), dp.Position, V3(0.3, 2.4, 0.3), Palette.metal, Mat.Metal)
		Builder.cyl(m, 0.2, 2.6, dp * CFrame.new(0, 1.4, 0) * CFrame.Angles(0, 0.6, 0.6), Palette.white, Mat.SmoothPlastic, Builder.DETAIL)
	end
	-- 빌라 이름판, 노란 가스 배관, 빗물 홈통
	local plate = Builder.lbox(m, cf, V3(W / 4, pil + 1.2, -D / 2 - 0.15), V3(8, 1.6, 0.2), Palette.white, Mat.SmoothPlastic)
	Text.surface(plate, rng:pick(Names.villas), { color = Palette.black, ppu = 16 })
	Builder.lbox(m, cf, V3(-W / 2 - 0.25, pil + F * fh / 2, -D / 2 + 3), V3(0.35, F * fh, 0.35), Palette.tankYellow, Mat.Metal)
	Builder.detail(m, cf, V3(W / 2 + 0.2, H / 2, -D / 2 + 0.4), V3(0.35, H, 0.35), Palette.metal, Mat.Metal)
	-- 주차 차량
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
