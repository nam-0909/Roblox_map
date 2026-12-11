--[[
	Props: 거리 소품 (FPS 엄폐물 역할도 한다)
	가로등, 신호등, 버스정류장, 버스·승용차·택시, 전봇대·전선, 자판기, 벤치, 화분,
	포장마차, 컨테이너, 크레인, 파라솔, 돌하르방, 해치상, 석등, 놀이터, 지하철 입구, 도로표지판
]]

local Core = script.Parent.Parent.Core
local Builder = require(Core.Builder)
local Palette = require(Core.Palette)
local Text = require(Core.Text)

local Props = {}
local V3 = Vector3.new
local Mat = Enum.Material

local function addLight(part, range, brightness, color)
	local light = Instance.new("PointLight")
	light.Range = range or 20
	light.Brightness = brightness or 0.9
	light.Color = color or Color3.fromRGB(255, 236, 200)
	light.Shadows = false
	light.Parent = part
	return light
end

-- 가로등: pos = 밑동, dir = 차도 쪽 수평 방향
-- 받침 + 굵은 아랫기둥 + 가는 윗기둥 + 팔 + 등기구(갓 + 아래 발광면)
function Props.streetLamp(parent, pos, dir, light)
	local h = 17
	Builder.box(parent, V3(1.5, 1.2, 1.5), CFrame.new(pos + V3(0, 0.6, 0)), Palette.concreteDark, Mat.Concrete)
	Builder.cylY(parent, 6, 0.9, CFrame.new(pos + V3(0, 4.2, 0)), Palette.metal, Mat.Metal)
	Builder.cylY(parent, h - 7, 0.6, CFrame.new(pos + V3(0, 7 + (h - 7) / 2, 0)), Palette.metal, Mat.Metal)
	local top = pos + V3(0, h, 0)
	local tip = top + dir.Unit * 4.5 + V3(0, 0.8, 0)
	Builder.beam(parent, top, tip, 0.4, 0.4, Palette.metal, Mat.Metal)
	local hcf = Builder.facing(tip - V3(0, 0.3, 0), dir)
	local head = Builder.box(parent, V3(1.4, 0.5, 2.8), hcf, Palette.metalDark, Mat.Metal)
	Builder.make("Part", parent, V3(1.1, 0.1, 2.3), hcf * CFrame.new(0, -0.3, 0), Color3.fromRGB(255, 246, 220), Mat.Neon, Builder.DETAIL)
	if light ~= false then
		addLight(head, 24, 0.8)
	end
end

-- 한국식 가로형 신호등: pos = 기둥 밑동, dir = 차도 가로지르는 방향
-- 받침 + 기둥 + 팔 + 가새, 등기구(배면판 + 렌즈 4 + 차양 4), 보행 신호등(빨강·초록·잔여시간), 보행 버튼
function Props.trafficLight(parent, pos, dir, armLen)
	armLen = armLen or 14
	local d = V3(dir.X, 0, dir.Z).Unit
	local h = 15
	Builder.box(parent, V3(1.8, 1.0, 1.8), CFrame.new(pos + V3(0, 0.5, 0)), Palette.concreteDark, Mat.Concrete)
	Builder.cylY(parent, h, 0.9, CFrame.new(pos + V3(0, h / 2, 0)), Palette.metalDark, Mat.Metal)
	local armY = pos + V3(0, h - 0.6, 0)
	local armEnd = armY + d * armLen
	Builder.beam(parent, armY, armEnd, 0.6, 0.6, Palette.metalDark, Mat.Metal)
	Builder.beam(parent, pos + V3(0, h - 4, 0), armY + d * (armLen * 0.35), 0.3, 0.3, Palette.metalDark, Mat.Metal, Builder.DETAIL)
	-- 차량 등기구 (차 쪽을 바라봄)
	local side = V3(-d.Z, 0, d.X)
	local hcf = Builder.lookAlong(armEnd - d * 2.5 - V3(0, 1.2, 0), side)
	Builder.box(parent, V3(5.6, 1.5, 0.9), hcf, Palette.black, Mat.SmoothPlastic)
	Builder.make("Part", parent, V3(6.4, 2.2, 0.1), hcf * CFrame.new(0, 0, 0.5), Palette.black, Mat.SmoothPlastic, Builder.DETAIL)
	local colors = { Color3.fromRGB(80, 20, 20), Color3.fromRGB(80, 64, 10), Color3.fromRGB(20, 70, 30), Color3.fromRGB(30, 200, 90) }
	for i, c in colors do
		local lit = i == 4
		local x = -2.1 + (i - 1) * 1.4
		Builder.cylY(
			parent,
			0.3,
			1.05,
			hcf * CFrame.new(x, 0, -0.5) * CFrame.Angles(math.pi / 2, 0, 0),
			c,
			lit and Mat.Neon or Mat.SmoothPlastic
		)
		Builder.make("Part", parent, V3(1.2, 0.1, 0.7), hcf * CFrame.new(x, 0.62, -0.8), Palette.black, Mat.SmoothPlastic, Builder.DETAIL)
	end
	-- 보행 신호등 (빨간 사람 / 초록 사람 / 잔여 시간)
	local pcf = CFrame.new(pos + V3(0, 9, 0)) * CFrame.Angles(0, math.atan2(-d.X, -d.Z), 0)
	Builder.box(parent, V3(1.4, 3.2, 1.0), pcf, Palette.black)
	Builder.make(
		"Part",
		parent,
		V3(0.9, 0.9, 0.1),
		pcf * CFrame.new(0, 0.8, -0.52),
		Color3.fromRGB(90, 24, 20),
		Mat.SmoothPlastic,
		Builder.DETAIL
	)
	Builder.make(
		"Part",
		parent,
		V3(0.9, 0.9, 0.1),
		pcf * CFrame.new(0, -0.3, -0.52),
		Color3.fromRGB(40, 220, 110),
		Mat.Neon,
		Builder.DETAIL
	)
	Builder.make("Part", parent, V3(0.9, 0.5, 0.1), pcf * CFrame.new(0, -1.2, -0.52), Color3.fromRGB(230, 60, 40), Mat.Neon, Builder.DETAIL)
	-- 보행자 버튼 (노란 상자)
	Builder.make("Part", parent, V3(0.7, 1.0, 0.5), pcf * CFrame.new(0, -5.2, -0.7), Palette.tankYellow, Mat.SmoothPlastic, Builder.DETAIL)
end

-- 버스정류장: cf 정면 = 차도 쪽
function Props.busStop(parent, cf, name)
	local m = Builder.model(parent, "BusStop")
	Builder.box(m, V3(14, 0.4, 5.5), cf * CFrame.new(0, 9.2, 0.4), Palette.metal, Mat.Metal)
	for _, x in { -6.4, 6.4 } do
		Builder.box(m, V3(0.5, 9, 0.5), cf * CFrame.new(x, 4.6, 2.6), Palette.metal, Mat.Metal)
	end
	Builder.box(m, V3(13, 7, 0.3), cf * CFrame.new(0, 4.8, 2.7), Color3.fromRGB(190, 220, 230), Mat.Glass, { Transparency = 0.45 })
	Builder.box(m, V3(9, 0.5, 1.6), cf * CFrame.new(0, 1.9, 1.7), Palette.woodLight, Mat.Wood)
	Builder.box(m, V3(9, 1.6, 0.3), cf * CFrame.new(0, 1, 1.7), Palette.metalDark)
	-- 정류장 이름판 + 도착 안내
	Text.sign(m, cf * CFrame.new(0, 9.9, 0.4), V3(10, 1.2, 0.3), name, {
		bg = Palette.busBlue,
		both = true,
		ppu = 20,
	})
	Builder.cylY(m, 11, 0.4, cf * CFrame.new(8.5, 5.5, -0.5), Palette.metal, Mat.Metal)
	Text.sign(m, cf * CFrame.new(8.5, 10.2, -0.5), V3(3, 2.2, 0.3), "BUS\n" .. name, { bg = Palette.busGreen, both = true, ppu = 20 })
	return m
end

-- 차량 공통: 바퀴 4개 + 앞뒤 등 + 범퍼 + 번호판
local RIM = Color3.fromRGB(196, 198, 202)
local function wheels(m, cf, x, z, d)
	for _, sx in { -x, x } do
		for _, sz in { -z, z } do
			Builder.cyl(m, 1.0, d, cf * CFrame.new(sx, d / 2, sz), Palette.black, Mat.Rubber)
			-- 휠 (바깥쪽 은색 원판)
			local o = sx > 0 and 0.52 or -0.52
			Builder.cyl(m, 0.08, d * 0.58, cf * CFrame.new(sx + o, d / 2, sz), RIM, Mat.Metal, Builder.DETAIL)
		end
	end
end

local function carEnds(m, cf, W, L, y)
	local half = L / 2
	for _, sx in { -1, 1 } do
		Builder.box(m, V3(1.3, 0.55, 0.2), cf * CFrame.new(sx * (W / 2 - 1.0), y, -half - 0.05), Color3.fromRGB(250, 248, 230), Mat.Neon)
		Builder.box(m, V3(1.3, 0.55, 0.2), cf * CFrame.new(sx * (W / 2 - 1.0), y + 0.1, half + 0.05), Color3.fromRGB(200, 24, 24), Mat.Neon)
	end
	Builder.box(m, V3(2.2, 0.55, 0.15), cf * CFrame.new(0, y - 0.15, -half - 0.05), Palette.black, Mat.SmoothPlastic)
	for _, sz in { -1, 1 } do
		Builder.box(m, V3(W + 0.1, 0.7, 0.6), cf * CFrame.new(0, 1.2, sz * (half - 0.1)), Palette.metalDark, Mat.SmoothPlastic)
		Builder.box(m, V3(1.7, 0.5, 0.08), cf * CFrame.new(0, 1.25, sz * (half + 0.24)), Palette.white, Mat.SmoothPlastic)
	end
end

-- 승용차 (세단·해치백·SUV) 또는 1톤 트럭. cf = 바닥 중심, LookVector = 앞
function Props.car(parent, cf, rng, color, kind)
	kind = kind or rng:weighted({ { "sedan", 5 }, { "hatch", 2 }, { "suv", 3 }, { "truck", 1.2 } })
	color = color
		or (kind == "truck" and rng:pick({ Palette.white, Palette.busBlue, Color3.fromRGB(40, 70, 140) }) or rng:pick(Palette.carColors))
	local m = Builder.model(parent, "Car")
	local glass, gm = Palette.glassDark, Mat.Glass
	if kind == "truck" then
		-- 1톤 트럭: 앞 캡 + 짐칸
		local L = 15
		Builder.box(m, V3(6.2, 4.6, 4.4), cf * CFrame.new(0, 3.4, -L / 2 + 2.2), color, Mat.SmoothPlastic)
		Builder.box(m, V3(5.4, 2.0, 0.2), cf * CFrame.new(0, 4.4, -L / 2 - 0.02), glass, gm)
		for _, sx in { -1, 1 } do
			Builder.box(m, V3(0.2, 1.8, 2.6), cf * CFrame.new(sx * 3.11, 4.3, -L / 2 + 2.0), glass, gm)
		end
		Builder.box(m, V3(6.4, 0.5, 10), cf * CFrame.new(0, 2.3, 2.4), Palette.metalDark, Mat.Metal)
		Builder.box(m, V3(6.4, 1.6, 0.3), cf * CFrame.new(0, 3.35, 7.25), Palette.metal, Mat.Metal)
		for _, sx in { -1, 1 } do
			Builder.box(m, V3(0.3, 1.6, 10), cf * CFrame.new(sx * 3.05, 3.35, 2.4), Palette.metal, Mat.Metal)
		end
		if rng:chance(0.5) then
			Builder.box(m, V3(5.6, 2.4, 6), cf * CFrame.new(0, 3.75, 3), rng:pick(Palette.pastels), Mat.SmoothPlastic)
		end
		wheels(m, cf, 2.8, 4.8, 2.2)
		carEnds(m, cf, 6.2, L, 2.2)
		return m
	end
	local W = kind == "suv" and 6.4 or 6.1
	local L = kind == "hatch" and 12 or (kind == "suv" and 14.6 or 14)
	local bodyH = kind == "suv" and 2.4 or 1.9
	local y0 = kind == "suv" and 1.0 or 0.9
	local top = y0 + bodyH
	Builder.box(m, V3(W, bodyH, L), cf * CFrame.new(0, y0 + bodyH / 2, 0), color, Mat.SmoothPlastic, { Reflectance = 0.05 })
	-- 실내(유리) + 앞유리 쐐기 + 지붕 (+ 세단은 뒷유리 쐐기)
	local cabH = kind == "suv" and 2.3 or 1.9
	local zf = kind == "hatch" and -2.0 or -2.6
	local zr = kind == "sedan" and 2.4 or L / 2 - 0.6
	local ws = kind == "suv" and 1.4 or 2.0
	Builder.wedge(m, V3(W - 0.5, cabH, ws), cf * CFrame.new(0, top + cabH / 2, zf + ws / 2), glass, gm)
	Builder.box(m, V3(W - 0.6, cabH - 0.3, zr - zf - ws), cf * CFrame.new(0, top + (cabH - 0.3) / 2, (zf + ws + zr) / 2), glass, gm)
	Builder.box(
		m,
		V3(W - 0.4, 0.3, zr - zf - ws + 0.2),
		cf * CFrame.new(0, top + cabH - 0.15, (zf + ws + zr) / 2),
		color,
		Mat.SmoothPlastic
	)
	if kind == "sedan" then
		Builder.wedge(m, V3(W - 0.5, cabH, 1.4), cf * CFrame.new(0, top + cabH / 2, zr + 0.7) * CFrame.Angles(0, math.pi, 0), glass, gm)
	end
	local seam = Color3.new(color.R * 0.55, color.G * 0.55, color.B * 0.55)
	local bz = (zf + ws + zr) / 2 - (kind == "hatch" and 0.6 or 0)
	for _, sx in { -1, 1 } do
		Builder.box(m, V3(0.5, 0.45, 0.7), cf * CFrame.new(sx * (W / 2 + 0.2), top + 0.6, zf + 0.6), color, Mat.SmoothPlastic)
		-- B필러 (앞·뒷유리 나눔) + 문 틈 + 손잡이
		Builder.box(
			m,
			V3(0.12, cabH - 0.3, 0.5),
			cf * CFrame.new(sx * (W / 2 - 0.27), top + (cabH - 0.3) / 2, bz),
			color,
			Mat.SmoothPlastic,
			Builder.DETAIL
		)
		Builder.box(
			m,
			V3(0.06, bodyH - 0.4, 0.1),
			cf * CFrame.new(sx * (W / 2 + 0.02), y0 + bodyH / 2 + 0.1, bz),
			seam,
			Mat.SmoothPlastic,
			Builder.DETAIL
		)
		Builder.box(m, V3(0.1, 0.18, 0.7), cf * CFrame.new(sx * (W / 2 + 0.04), top - 0.45, bz - 1.4), seam, Mat.Metal, Builder.DETAIL)
	end
	wheels(m, cf, W / 2 - 0.35, L / 2 - 2.6, kind == "suv" and 2.8 or 2.5)
	carEnds(m, cf, W, L, top - 0.5)
	return m
end

-- 배달 오토바이 (스쿠터 + 배달통). cf 정면 = 앞바퀴 쪽
function Props.scooter(parent, cf, rng)
	local m = Builder.model(parent, "Scooter")
	local c = rng:pick({ Palette.white, Palette.busRed, Palette.black, Palette.busBlue })
	Builder.box(m, V3(1.3, 1.3, 4.2), cf * CFrame.new(0, 1.7, 0.2), c, Mat.SmoothPlastic)
	Builder.box(m, V3(1.2, 0.4, 1.9), cf * CFrame.new(0, 2.55, 0.8), Palette.black, Mat.Fabric)
	Builder.beam(m, cf * V3(0, 1.4, -1.9), cf * V3(0, 3.8, -1.6), 0.5, 0.5, c, Mat.SmoothPlastic)
	Builder.box(m, V3(2.4, 0.25, 0.25), cf * CFrame.new(0, 3.85, -1.6), Palette.metalDark, Mat.Metal)
	for _, z in { -1.9, 1.7 } do
		Builder.cyl(m, 0.6, 1.8, cf * CFrame.new(0, 0.9, z), Palette.black, Mat.Rubber)
	end
	Builder.box(
		m,
		V3(2.2, 2.0, 2.2),
		cf * CFrame.new(0, 3.75, 2.1),
		rng:pick({ Palette.busRed, Palette.white, Palette.tankYellow }),
		Mat.SmoothPlastic
	)
	return m
end

function Props.taxi(parent, cf, rng)
	local m = Props.car(parent, cf, rng, Palette.taxiOrange, "sedan")
	Text.sign(m, cf * CFrame.new(0, 5.2, 0.3) * CFrame.Angles(0, math.pi / 2, 0), V3(3, 1, 0.8), "TAXI", {
		bg = Palette.white,
		color = Palette.black,
		both = true,
		ppu = 20,
	})
	return m
end

function Props.bus(parent, cf, color, number)
	local m = Builder.model(parent, "Bus")
	Builder.box(m, V3(8.4, 8.2, 36), cf * CFrame.new(0, 5.4, 0), color, Mat.SmoothPlastic)
	Builder.box(m, V3(8.6, 3.2, 34), cf * CFrame.new(0, 6.6, 0.4), Palette.glassDark, Mat.Glass)
	Builder.box(m, V3(8.5, 1.4, 36.1), cf * CFrame.new(0, 2.0, 0), Palette.white, Mat.SmoothPlastic)
	for _, x in { -3.8, 3.8 } do
		for _, z in { -11, 11 } do
			Builder.cyl(m, 1.4, 3.6, cf * CFrame.new(x, 1.8, z), Palette.black, Mat.Rubber)
		end
	end
	-- 창 기둥 + 앞·가운데 문 + 사이드미러 + 휠
	for k = -5, 5, 2 do
		for _, sx in { -1, 1 } do
			Builder.box(m, V3(0.12, 3.2, 0.5), cf * CFrame.new(sx * 4.32, 6.6, k * 3.2), color, Mat.SmoothPlastic, Builder.DETAIL)
		end
	end
	for _, z in { -15.2, 1.5 } do
		Builder.box(m, V3(0.12, 6.4, 3.4), cf * CFrame.new(-4.28, 4.4, z), Palette.glassDark, Mat.Glass, Builder.DETAIL)
		Builder.box(m, V3(0.14, 6.4, 0.18), cf * CFrame.new(-4.3, 4.4, z), Palette.black, Mat.SmoothPlastic, Builder.DETAIL)
	end
	for _, sx in { -1, 1 } do
		Builder.box(m, V3(0.3, 1.6, 0.8), cf * CFrame.new(sx * 4.9, 7.6, -17.4), Palette.black, Mat.SmoothPlastic, Builder.DETAIL)
		for _, z in { -11, 11 } do
			Builder.cyl(m, 0.08, 2.1, cf * CFrame.new(sx * 4.52, 1.8, z), RIM, Mat.Metal, Builder.DETAIL)
		end
	end
	Text.sign(m, cf * CFrame.new(0, 8.6, -18.1), V3(6, 1.4, 0.2), tostring(number), {
		bg = Palette.black,
		color = Color3.fromRGB(255, 160, 30),
		ppu = 20,
		glow = 1,
	})
	return m
end

-- 전봇대: 꼭대기 전선 고정점 3개를 돌려준다
-- 콘크리트 기둥 + 완철 + 애자 3 + 발판 볼트 + 번호판 + 통신선 단자함 (+ 변압기와 받침)
function Props.pole(parent, pos, dir, rng)
	local h = 26
	Builder.cylY(parent, h, 1.2, CFrame.new(pos + V3(0, h / 2, 0)), Palette.concrete, Mat.Concrete)
	local side = V3(-dir.Z, 0, dir.X)
	local top = pos + V3(0, h - 1.2, 0)
	Builder.box(parent, V3(0.6, 0.6, 7), Builder.facing(top, side), Palette.metalDark, Mat.Metal)
	for _, k in { -3, 0, 3 } do
		Builder.cylY(parent, 0.8, 0.5, CFrame.new(top + side * k + V3(0, 0.7, 0)), Palette.white, Mat.Glass, Builder.DETAIL)
	end
	for _, y in { 8, 10.5, 13 } do
		Builder.box(parent, V3(0.15, 0.15, 1.6), Builder.facing(pos + V3(0, y, 0), side), Palette.metalDark, Mat.Metal, Builder.DETAIL)
	end
	Builder.box(
		parent,
		V3(0.9, 1.4, 0.1),
		Builder.facing(pos + V3(0, 6, 0) - dir * 0.62, -dir),
		Palette.white,
		Mat.SmoothPlastic,
		Builder.DETAIL
	)
	Builder.box(
		parent,
		V3(1.0, 1.6, 0.8),
		Builder.facing(pos + V3(0, 15.5, 0) + dir * 0.9, dir),
		Palette.black,
		Mat.SmoothPlastic,
		Builder.DETAIL
	)
	if rng and rng:chance(0.4) then
		local tp = pos + V3(0, h - 6, 0) + dir * 1.4
		Builder.cylY(parent, 3, 2, CFrame.new(tp), Palette.metal, Mat.Metal)
		Builder.box(
			parent,
			V3(0.3, 0.3, 1.6),
			Builder.facing(tp - V3(0, 1.4, 0) - dir * 0.6, dir),
			Palette.metalDark,
			Mat.Metal,
			Builder.DETAIL
		)
	end
	return { top - side * 3, top, top + side * 3 }
end

-- 처진 전선 (두 토막)
function Props.wire(parent, a, b, sag, thick)
	local mid = (a + b) / 2 - V3(0, sag or 1.6, 0)
	local t = thick or 0.14
	Builder.beam(parent, a, mid, t, t, Palette.black, Mat.SmoothPlastic, { CanCollide = false, CastShadow = false, CanTouch = false })
	Builder.beam(parent, mid, b, t, t, Palette.black, Mat.SmoothPlastic, { CanCollide = false, CastShadow = false, CanTouch = false })
end

function Props.vending(parent, cf, rng)
	local color = rng:pick({ Palette.busRed, Palette.busBlue, Palette.white })
	Builder.box(parent, V3(3.6, 6.4, 2.6), cf * CFrame.new(0, 3.2, 0), color, Mat.SmoothPlastic)
	Builder.box(parent, V3(2.8, 3.2, 0.2), cf * CFrame.new(-0.2, 4.2, -1.35), Color3.fromRGB(220, 240, 255), Mat.Neon)
end

function Props.bench(parent, cf)
	Builder.box(parent, V3(6, 0.4, 1.8), cf * CFrame.new(0, 1.8, 0), Palette.woodLight, Mat.Wood)
	Builder.box(parent, V3(6, 1.6, 0.3), cf * CFrame.new(0, 2.8, 0.8), Palette.woodLight, Mat.Wood)
	for _, x in { -2.5, 2.5 } do
		Builder.box(parent, V3(0.4, 1.8, 1.6), cf * CFrame.new(x, 0.9, 0), Palette.metalDark, Mat.Metal)
	end
end

function Props.planter(parent, cf, len, rng)
	Builder.box(parent, V3(len, 2.6, 3.6), cf * CFrame.new(0, 1.3, 0), Palette.concrete, Mat.Concrete)
	Builder.box(parent, V3(len - 0.6, 1.4, 3.0), cf * CFrame.new(0, 2.9, 0), Palette.leafDark, Mat.LeafyGrass)
	if rng and rng:chance(0.5) then
		for i = 1, math.floor(len / 3) do
			Builder.box(
				parent,
				V3(0.9, 0.7, 0.9),
				cf * CFrame.new(-len / 2 + i * 3 - 1, 3.8, rng:range(-1, 1)),
				rng:pick({ Palette.cherry, Palette.ginkgo, Palette.dancheongRed }),
				Mat.SmoothPlastic,
				{ CastShadow = false }
			)
		end
	end
end

-- 콘크리트 방호벽 (FPS 엄폐물)
function Props.barrier(parent, cf, len)
	Builder.box(parent, V3(len, 1.2, 2.8), cf * CFrame.new(0, 0.6, 0), Palette.concrete, Mat.Concrete)
	Builder.box(parent, V3(len, 2.4, 1.4), cf * CFrame.new(0, 2.4, 0), Palette.concrete, Mat.Concrete)
	Builder.box(parent, V3(len, 0.5, 1.45), cf * CFrame.new(0, 2.0, 0), Color3.fromRGB(240, 200, 40), Mat.SmoothPlastic)
end

function Props.trashBin(parent, cf)
	Builder.box(parent, V3(2.4, 3.6, 2), cf * CFrame.new(0, 1.8, 0), Palette.metalDark, Mat.Metal)
	Builder.box(parent, V3(2.5, 0.3, 2.1), cf * CFrame.new(0, 3.7, 0), Palette.busGreen, Mat.SmoothPlastic)
end

-- 포장마차: cf 정면 = 손님 들어오는 쪽
function Props.pojangmacha(parent, cf, _rng, name)
	local m = Builder.model(parent, "Pojangmacha")
	local W, D, H = 14, 12, 8.5
	local tarp = { Transparency = 0.22, CastShadow = false }
	Builder.box(m, V3(W, 0.4, D), cf * CFrame.new(0, 0.2, 0), Palette.concreteDark, Mat.Concrete)
	Builder.box(m, V3(W + 1, 0.4, D + 1), cf * CFrame.new(0, H + 0.6, 0) * CFrame.Angles(0.08, 0, 0), Palette.tarpOrange, Mat.Fabric)
	Builder.box(m, V3(0.3, H, D), cf * CFrame.new(-W / 2, H / 2, 0), Palette.tarpOrange, Mat.Fabric, tarp)
	Builder.box(m, V3(0.3, H, D), cf * CFrame.new(W / 2, H / 2, 0), Palette.tarpOrange, Mat.Fabric, tarp)
	Builder.box(m, V3(W, H, 0.3), cf * CFrame.new(0, H / 2, D / 2), Palette.tarpOrange, Mat.Fabric, tarp)
	Builder.box(m, V3(W, 2.2, 0.3), cf * CFrame.new(0, H - 1, -D / 2), Palette.tarpOrange, Mat.Fabric, tarp)
	Builder.box(m, V3(W - 2, 3.4, 3), cf * CFrame.new(0, 1.7, D / 2 - 2), Palette.metal, Mat.Metal)
	for _, x in { -3.2, 3.2 } do
		Builder.cylY(m, 2.8, 4.2, cf * CFrame.new(x, 1.4, -1.4), Color3.fromRGB(200, 40, 40), Mat.SmoothPlastic)
		for _, a in { 0, 2.1, 4.2 } do
			Builder.cylY(
				m,
				1.6,
				1.4,
				cf * CFrame.new(x + math.cos(a) * 3, 0.8, -1.4 + math.sin(a) * 3),
				Color3.fromRGB(60, 110, 200),
				Mat.SmoothPlastic
			)
		end
	end
	local sign = Builder.box(m, V3(W - 1, 1.8, 0.2), cf * CFrame.new(0, H - 1, -D / 2 - 0.3), Palette.tarpOrange, Mat.Fabric)
	Text.surface(sign, name or "포차", { color = Palette.white, ppu = 20, glow = 1 })
	return m
end

function Props.container(parent, cf, color, long)
	local len = long and 40 or 20
	Builder.box(parent, V3(8, 8.6, len), cf * CFrame.new(0, 4.3, 0), color, Mat.Metal)
	Builder.box(
		parent,
		V3(8.1, 8.2, 0.3),
		cf * CFrame.new(0, 4.3, len / 2),
		Color3.new(color.R * 0.8, color.G * 0.8, color.B * 0.8),
		Mat.DiamondPlate
	)
end

-- 컨테이너 크레인 (STS): cf 정면 = 바다 쪽
function Props.crane(parent, cf, color)
	local m = Builder.model(parent, "GantryCrane")
	color = color or Color3.fromRGB(200, 50, 40)
	local legH, span = 70, 46
	for _, x in { -12, 12 } do
		for _, z in { -span / 2, span / 2 } do
			Builder.box(m, V3(2.6, legH, 2.6), cf * CFrame.new(x, legH / 2, z), color, Mat.Metal)
		end
		Builder.box(m, V3(2.4, 2.4, span + 2.6), cf * CFrame.new(x, legH - 8, 0), color, Mat.Metal)
		Builder.box(m, V3(2.4, 2.4, span + 2.6), cf * CFrame.new(x, 14, 0), color, Mat.Metal)
		Builder.beam(m, cf * V3(x, 14, -span / 2), cf * V3(x, legH - 8, span / 2), 1.4, 1.4, color, Mat.Metal)
	end
	-- 붐 (바다 쪽으로 길게)
	Builder.box(m, V3(27, 3, 150), cf * CFrame.new(0, legH + 1.5, -30), Palette.white, Mat.Metal)
	Builder.box(m, V3(14, 9, 14), cf * CFrame.new(0, legH + 7.5, 20), color, Mat.Metal)
	Builder.box(m, V3(4, 4, 6), cf * CFrame.new(0, legH - 3, -60), Palette.metalDark, Mat.Metal)
	for _, x in { -12, 12 } do
		Builder.beam(m, cf * V3(x, legH + 3, 20), cf * V3(x * 0.4, legH + 22, 0), 1, 1, Palette.white, Mat.Metal)
		Builder.beam(m, cf * V3(x * 0.4, legH + 22, 0), cf * V3(x, legH + 3, -100), 0.8, 0.8, Palette.white, Mat.Metal)
	end
	return m
end

function Props.parasol(parent, pos, color)
	Builder.cylY(parent, 9, 0.35, CFrame.new(pos + V3(0, 4.5, 0)), Palette.white, Mat.Metal)
	Builder.cylY(parent, 0.6, 11, CFrame.new(pos + V3(0, 9, 0)), color, Mat.Fabric, { CastShadow = true })
	Builder.cylY(parent, 0.8, 7, CFrame.new(pos + V3(0, 9.5, 0)), color, Mat.Fabric)
end

-- 돌하르방 (현무암)
function Props.dolHareubang(parent, cf)
	local m = Builder.model(parent, "DolHareubang")
	local c = Palette.basalt
	local mat = Mat.Basalt
	Builder.box(m, V3(3.4, 1, 3.4), cf * CFrame.new(0, 0.5, 0), c, mat)
	Builder.cylY(m, 5.2, 3.2, cf * CFrame.new(0, 3.6, 0), c, mat)
	Builder.ball(m, 3.4, cf * V3(0, 7.4, 0), c, mat)
	Builder.cylY(m, 0.5, 3.8, cf * CFrame.new(0, 8.4, 0), c, mat)
	Builder.ball(m, 2.6, cf * V3(0, 9.0, 0), c, mat)
	for _, x in { -0.8, 0.8 } do
		Builder.ball(m, 0.9, cf * V3(x, 7.8, -1.4), c, mat)
	end
	Builder.box(m, V3(0.8, 1.2, 0.6), cf * CFrame.new(0, 7.2, -1.6), c, mat)
	Builder.box(m, V3(1.2, 2.6, 0.6), cf * CFrame.new(-0.7, 4.4, -1.6) * CFrame.Angles(0, 0, 0.3), c, mat)
	Builder.box(m, V3(1.2, 2.6, 0.6), cf * CFrame.new(0.8, 3.6, -1.6) * CFrame.Angles(0, 0, -0.3), c, mat)
	return m
end

-- 제주 돌담
function Props.basaltWall(parent, p1, p2, rng)
	local d = p2 - p1
	local len = d.Magnitude
	local n = math.max(1, math.floor(len / 3))
	for i = 0, n - 1 do
		local p = p1 + d * ((i + 0.5) / n)
		local h = rng:range(3, 4.6)
		Builder.box(
			parent,
			V3(3.2, h, 2.4),
			Builder.facing(p + V3(0, h / 2, 0), d) * CFrame.Angles(0, rng:range(-0.2, 0.2), 0),
			Palette.basalt,
			Mat.Basalt
		)
	end
end

-- 해치상
function Props.haechi(parent, cf)
	local m = Builder.model(parent, "Haechi")
	local c, mat = Palette.graniteWarm, Mat.Granite
	Builder.box(m, V3(5, 3, 8), cf * CFrame.new(0, 1.5, 0), Palette.granite, mat)
	Builder.box(m, V3(3.6, 3.2, 5.6), cf * CFrame.new(0, 4.6, 0.6), c, mat)
	Builder.box(m, V3(3, 3.4, 2.6), cf * CFrame.new(0, 7.2, -2.0), c, mat)
	Builder.box(m, V3(2.4, 1.4, 1.4), cf * CFrame.new(0, 6.6, -3.6), c, mat)
	Builder.box(m, V3(0.8, 1.6, 0.8), cf * CFrame.new(0, 9.4, -2.2), c, mat)
	for _, x in { -1.2, 1.2 } do
		Builder.box(m, V3(1, 3, 1), cf * CFrame.new(x, 4.4, -2.4), c, mat)
	end
	return m
end

-- 석등
function Props.stoneLantern(parent, cf)
	local c, mat = Palette.granite, Mat.Granite
	Builder.box(parent, V3(3.6, 1, 3.6), cf * CFrame.new(0, 0.5, 0), c, mat)
	Builder.cylY(parent, 4, 1.4, cf * CFrame.new(0, 3, 0), c, mat)
	Builder.cylY(parent, 0.8, 3.2, cf * CFrame.new(0, 5.4, 0), c, mat)
	Builder.box(parent, V3(2.4, 2.6, 2.4), cf * CFrame.new(0, 7.1, 0), c, mat)
	Builder.box(parent, V3(1, 1.2, 2.5), cf * CFrame.new(0, 7.1, 0), Palette.black)
	Builder.cylY(parent, 0.8, 4.2, cf * CFrame.new(0, 8.8, 0), c, mat)
	Builder.ball(parent, 1.2, cf * V3(0, 9.8, 0), c, mat)
end

-- 분수: cf = 바닥 중심
function Props.fountain(parent, cf, r)
	Builder.cylY(parent, 2.2, r * 2, cf * CFrame.new(0, 1.1, 0), Palette.granite, Mat.Granite)
	Builder.cylY(parent, 0.4, r * 2 - 2, cf * CFrame.new(0, 2.1, 0), Palette.water, Mat.Glass, { Transparency = 0.3, CanCollide = false })
	Builder.cylY(parent, 3, r * 0.5, cf * CFrame.new(0, 3.5, 0), Palette.granite, Mat.Granite)
	Builder.cylY(
		parent,
		6,
		1.2,
		cf * CFrame.new(0, 7, 0),
		Color3.fromRGB(200, 230, 245),
		Mat.Glass,
		{ Transparency = 0.4, CanCollide = false }
	)
end

function Props.playground(parent, cf)
	local m = Builder.model(parent, "Playground")
	Builder.box(m, V3(34, 0.4, 24), cf * CFrame.new(0, 0.2, 0), Color3.fromRGB(80, 150, 90), Mat.Rubber)
	-- 미끄럼틀
	Builder.box(m, V3(6, 0.6, 6), cf * CFrame.new(-8, 7, 0), Palette.tankYellow)
	for _, x in { -10.6, -5.4 } do
		for _, z in { -2.6, 2.6 } do
			Builder.box(m, V3(0.6, 7, 0.6), cf * CFrame.new(x, 3.5, z), Palette.busRed)
		end
	end
	Builder.wedge(m, V3(3.4, 7, 12), cf * CFrame.new(-8, 3.6, -9) * CFrame.Angles(0, math.pi, 0), Palette.busBlue)
	-- 그네
	for _, x in { 4, 14 } do
		Builder.beam(m, cf * V3(x, 0, -4), cf * V3(x, 10, 0), 0.6, 0.6, Palette.busRed, Mat.Metal)
		Builder.beam(m, cf * V3(x, 0, 4), cf * V3(x, 10, 0), 0.6, 0.6, Palette.busRed, Mat.Metal)
	end
	Builder.box(m, V3(11, 0.6, 0.6), cf * CFrame.new(9, 10, 0), Palette.busRed, Mat.Metal)
	for _, x in { 6.5, 11.5 } do
		Builder.box(m, V3(2.2, 0.3, 1), cf * CFrame.new(x, 2.4, 0), Palette.tankYellow)
	end
	return m
end

-- 지하철 출입구: cf 정면 = 계단 내려가는 쪽 반대 (사람이 들어오는 쪽)
function Props.subwayEntrance(parent, cf, line, station)
	local m = Builder.model(parent, "SubwayEntrance")
	Builder.box(m, V3(10, 0.5, 18), cf * CFrame.new(0, 9.5, 2), Color3.fromRGB(170, 210, 220), Mat.Glass, { Transparency = 0.4 })
	for _, x in { -4.8, 4.8 } do
		Builder.box(m, V3(0.4, 3.6, 18), cf * CFrame.new(x, 1.8, 2), Palette.metal, Mat.Metal)
		Builder.box(m, V3(0.4, 9.5, 0.4), cf * CFrame.new(x, 4.75, -6.8), Palette.metal, Mat.Metal)
		Builder.box(m, V3(0.4, 9.5, 0.4), cf * CFrame.new(x, 4.75, 10.8), Palette.metal, Mat.Metal)
	end
	Builder.box(m, V3(9, 0.3, 16), cf * CFrame.new(0, 0.95, 3), Palette.black)
	local sign = Builder.box(m, V3(9, 2, 0.4), cf * CFrame.new(0, 11, -6.8), Palette.white)
	Text.surface(sign, line .. "  " .. station, { color = Palette.busGreen, ppu = 20 })
	return m
end

-- 머리 위 파란 도로표지판
function Props.roadSign(parent, pos, dir, text, armLen)
	armLen = armLen or 16
	local d = V3(dir.X, 0, dir.Z).Unit
	local h = 18
	Builder.cylY(parent, h, 1.1, CFrame.new(pos + V3(0, h / 2, 0)), Palette.metal, Mat.Metal)
	local armEnd = pos + V3(0, h - 1, 0) + d * armLen
	Builder.beam(parent, pos + V3(0, h - 1, 0), armEnd, 0.8, 0.8, Palette.metal, Mat.Metal)
	local side = V3(-d.Z, 0, d.X)
	local sign = Builder.box(
		parent,
		V3(armLen * 0.9, 5, 0.3),
		Builder.lookAlong(pos + d * (armLen * 0.55) + V3(0, h - 3.4, 0), side),
		Palette.roadSignBlue
	)
	Text.surface(sign, text, { color = Palette.white, ppu = 18, scaleY = 0.8 })
	return sign
end

function Props.lifeguardTower(parent, cf)
	for _, x in { -2.5, 2.5 } do
		for _, z in { -2.5, 2.5 } do
			Builder.box(parent, V3(0.6, 9, 0.6), cf * CFrame.new(x, 4.5, z), Palette.white, Mat.Wood)
		end
	end
	Builder.box(parent, V3(6.5, 0.6, 6.5), cf * CFrame.new(0, 9, 0), Palette.white, Mat.WoodPlanks)
	Builder.box(parent, V3(6, 4.5, 6), cf * CFrame.new(0, 11.5, 0), Palette.busRed, Mat.SmoothPlastic)
	Builder.wedge(parent, V3(2, 9, 8), cf * CFrame.new(0, 4.5, -7), Palette.white, Mat.WoodPlanks)
end

------------------------------------------------------------------------
-- 거리 잡동사니 (한국 길거리 느낌)
------------------------------------------------------------------------

-- 지상식 소화전 (빨강)
function Props.hydrant(parent, cf)
	local red = Color3.fromRGB(200, 36, 32)
	Builder.cylY(parent, 2.4, 1.1, cf * CFrame.new(0, 1.2, 0), red, Mat.Metal)
	Builder.ball(parent, 1.15, cf * V3(0, 2.45, 0), red, Mat.Metal)
	Builder.cyl(parent, 2.0, 0.55, cf * CFrame.new(0, 1.7, 0), Palette.tankYellow, Mat.Metal)
end

-- 볼라드 (돌 또는 금속 말뚝)
function Props.bollard(parent, pos, stone)
	if stone then
		Builder.cylY(parent, 2.6, 1.1, CFrame.new(pos + V3(0, 1.3, 0)), Palette.granite, Mat.Granite)
	else
		Builder.cylY(parent, 2.8, 0.7, CFrame.new(pos + V3(0, 1.4, 0)), Palette.metalDark, Mat.Metal)
		Builder.cylY(parent, 0.3, 0.75, CFrame.new(pos + V3(0, 2.3, 0)), Palette.tankYellow, Mat.SmoothPlastic)
	end
end

-- 종량제 쓰레기봉투 더미
function Props.trashBags(parent, cf, rng)
	local n = rng:int(2, 4)
	for i = 1, n do
		local sz = V3(rng:range(1.4, 2.0), rng:range(1.3, 1.8), rng:range(1.4, 2.0))
		Builder.box(
			parent,
			sz,
			cf
				* CFrame.new(rng:range(-1.4, 1.4), sz.Y / 2 + (i > 3 and 1.2 or 0), rng:range(-0.8, 0.8))
				* CFrame.Angles(0, rng:range(-0.6, 0.6), rng:range(-0.15, 0.15)),
			rng:chance(0.7) and Color3.fromRGB(236, 238, 236) or Color3.fromRGB(150, 196, 230),
			Mat.Plastic,
			{ CastShadow = false }
		)
	end
end

-- 사각 교통표지판 (글자). cf 정면 = 운전자 쪽
function Props.trafficSign(parent, cf, text, bg, fg)
	Builder.cylY(parent, 8.6, 0.35, cf * CFrame.new(0, 4.3, 0.2), Palette.metal, Mat.Metal)
	Text.sign(parent, cf * CFrame.new(0, 8.2, 0), V3(2.8, 2.8, 0.2), text, {
		bg = bg or Palette.roadSignBlue,
		color = fg or Palette.white,
		ppu = 24,
	})
end

-- 에어컨 실외기. cf 정면 = 팬이 보이는 쪽
function Props.acUnit(parent, cf)
	Builder.box(parent, V3(3.0, 2.2, 1.2), cf, Color3.fromRGB(222, 222, 216), Mat.SmoothPlastic)
	Builder.cyl(parent, 0.1, 1.7, cf * CFrame.new(-0.4, 0, -0.62) * CFrame.Angles(0, math.pi / 2, 0), Palette.metalDark, Mat.Metal)
end

-- 빨간 우체통
function Props.mailbox(parent, cf)
	Builder.box(parent, V3(1.8, 3.2, 1.5), cf * CFrame.new(0, 1.6, 0), Color3.fromRGB(206, 40, 36), Mat.Metal)
	Builder.box(parent, V3(1.2, 0.2, 0.1), cf * CFrame.new(0, 2.6, -0.76), Palette.black, Mat.SmoothPlastic)
end

-- 전기 분전함 (회녹색 상자)
function Props.utilityBox(parent, cf)
	Builder.box(parent, V3(2.6, 3.4, 1.3), cf * CFrame.new(0, 1.7, 0), Color3.fromRGB(150, 160, 150), Mat.Metal)
end

-- 야외 테이블 + 의자 두 개 (+ 파라솔)
function Props.cafeSet(parent, cf, rng, parasolColor)
	Builder.cylY(parent, 2.6, 0.4, cf * CFrame.new(0, 1.3, 0), Palette.metal, Mat.Metal)
	Builder.cylY(parent, 0.2, 3.2, cf * CFrame.new(0, 2.7, 0), Palette.white, Mat.SmoothPlastic)
	local chair = rng:pick({ Palette.white, Color3.fromRGB(60, 110, 200), Palette.busGreen, Color3.fromRGB(200, 60, 50) })
	for _, sx in { -1, 1 } do
		Builder.box(parent, V3(1.6, 1.6, 1.6), cf * CFrame.new(sx * 2.4, 0.8, 0), chair, Mat.Plastic)
	end
	if parasolColor then
		Builder.cylY(parent, 6.4, 0.25, cf * CFrame.new(0, 5.8, 0), Palette.white, Mat.Metal)
		Builder.cylY(parent, 0.5, 8, cf * CFrame.new(0, 8.8, 0), parasolColor, Mat.Fabric)
	end
end

-- 강 유람선: cf = 수면 위 선체 중심, LookVector = 뱃머리
function Props.cruiseBoat(parent, cf, name)
	local m = Builder.model(parent, "CruiseBoat")
	local L, W = 50, 15
	Builder.box(m, V3(W, 5, L - 8), cf * CFrame.new(0, 0.5, 4), Palette.white, Mat.SmoothPlastic)
	-- 뾰족한 뱃머리 (쐐기 두 개를 눕혀 평면 삼각형으로)
	for _, sx in { -1, 1 } do
		Builder.wedge(
			m,
			V3(5, W / 2, 8),
			cf * CFrame.new(sx * W / 4, 0.5, -L / 2 + 4) * CFrame.Angles(0, 0, -sx * math.pi / 2),
			Palette.white
		)
	end
	Builder.box(m, V3(W + 0.1, 1.2, L - 8), cf * CFrame.new(0, -1.4, 4), Palette.busBlue, Mat.SmoothPlastic)
	-- 1층 객실 + 2층 객실 + 조타실
	Builder.box(m, V3(W - 2, 6, L - 18), cf * CFrame.new(0, 6, 6), Palette.white, Mat.SmoothPlastic)
	Builder.box(m, V3(W - 1.9, 3, L - 19), cf * CFrame.new(0, 6.4, 6), Palette.glassDark, Mat.Glass, { Reflectance = 0.15 })
	Builder.box(m, V3(W - 4, 5, L - 28), cf * CFrame.new(0, 11.5, 8), Palette.white, Mat.SmoothPlastic)
	Builder.box(m, V3(W - 3.9, 2.4, L - 29), cf * CFrame.new(0, 11.8, 8), Palette.glassDark, Mat.Glass, { Reflectance = 0.15 })
	Builder.box(m, V3(W, 0.4, L - 16), cf * CFrame.new(0, 14.2, 6), Palette.busBlue, Mat.SmoothPlastic)
	Builder.cylY(m, 6, 1.6, cf * CFrame.new(0, 17, 14), Palette.busRed, Mat.Metal)
	local sign = Builder.box(m, V3(0.2, 2, 18), cf * CFrame.new(W / 2 - 0.9, 10.8, 6), Palette.white, Mat.SmoothPlastic)
	Text.surface(sign, name, { face = Enum.NormalId.Right, color = Palette.busBlue, ppu = 12 })
	Text.surface(sign, name, { face = Enum.NormalId.Left, color = Palette.busBlue, ppu = 12 })
	return m
end

-- 노면 맨홀 뚜껑
function Props.manhole(parent, pos)
	Builder.cylY(parent, 0.08, 3, CFrame.new(pos + V3(0, 0.04, 0)), Palette.metalDark, Mat.DiamondPlate, {
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	})
end

return Props
