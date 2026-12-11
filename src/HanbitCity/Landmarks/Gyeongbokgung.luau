--[[
	경복궁 (광화문·근정전·경회루) 재현
	배치는 실제 경복궁의 남북 축(광화문 → 흥례문 → 근정문 → 근정전 → 사정전)을 따르고
	경회루는 서쪽 연못 위에 둔다. 크기는 게임 공간에 맞게 줄였다.
]]

local Root = script.Parent.Parent
local Builder = require(Root.Core.Builder)
local Palette = require(Root.Core.Palette)
local Text = require(Root.Core.Text)
local Hanok = require(Root.Kit.Hanok)
local Fortress = require(Root.Kit.Fortress)
local Props = require(Root.Kit.Props)
local Nature = require(Root.Kit.Nature)
local Layout = require(Root.World.Layout)
local Credits = require(Root.Data.Credits)

local Gyeongbokgung = {}
local V3 = Vector3.new
local Mat = Enum.Material
local Y = Layout.Y
local SOUTH = math.pi -- LookVector +Z

local function railing(parent, x0, x1, z0, z1, y, gapFront)
	-- 월대 돌난간 (기둥 + 난간대)
	local function run(a, b)
		local d = b - a
		local len = d.Magnitude
		if len < 1 then
			return
		end
		local n = math.max(1, math.floor(len / 10))
		for k = 0, n do
			local p = a + d * (k / n)
			Builder.box(parent, V3(1, 3, 1), CFrame.new(p + V3(0, y + 1.5, 0)), Palette.granite, Mat.Granite)
		end
		Builder.beam(parent, a + V3(0, y + 2.4, 0), b + V3(0, y + 2.4, 0), 0.6, 0.6, Palette.granite, Mat.Granite)
		Builder.beam(parent, a + V3(0, y + 1.0, 0), b + V3(0, y + 1.0, 0), 0.4, 0.8, Palette.granite, Mat.Granite)
	end
	local g = gapFront or 0
	run(V3(x0, 0, z1), V3(-g / 2, 0, z1))
	run(V3(g / 2, 0, z1), V3(x1, 0, z1))
	run(V3(x0, 0, z0), V3(x1, 0, z0))
	run(V3(x0, 0, z0), V3(x0, 0, z1))
	run(V3(x1, 0, z0), V3(x1, 0, z1))
end

local function terrace(parent, cx, cz, w, d, baseY, h, frontGap)
	Builder.box(parent, V3(w, h, d), CFrame.new(cx, baseY + h / 2, cz), Palette.granite, Mat.Granite)
	-- 정면 계단 (남쪽)
	local n = math.max(2, math.ceil(h / 0.9))
	local tread = 1.4
	for k = 1, n - 1 do
		local sh = h * k / n
		local z = cz + d / 2 + (n - 1 - k) * tread + tread / 2
		Builder.box(parent, V3(frontGap, sh, tread), CFrame.new(cx, baseY + sh / 2, z), Palette.graniteDark, Mat.Granite)
	end
	railing(parent, cx - w / 2 + 0.6, cx + w / 2 - 0.6, cz - d / 2 + 0.6, cz + d / 2 - 0.6, baseY + h, frontGap + 2)
	return baseY + h
end

local function palaceWall(parent, a, b)
	Hanok.damjang(parent, a, b, {
		height = 15,
		thickness = 4,
		stoneHeight = 7,
		stoneColor = Palette.granite,
		wallColor = Palette.plasterWarm,
	})
end

function Gyeongbokgung.build(root, rng)
	local model = Builder.model(root, "Gyeongbokgung")
	local P = Layout.palace
	local w = Y.walk

	-- 궁궐 마당 (마사토) + 광화문 앞 광장
	local yard = Color3.fromRGB(206, 190, 160)
	Builder.slabHoles(model, P, Layout.holes, w, 1.2, yard, Mat.Sand)
	Builder.slab(model, P.x0, P.x1, P.z1, Layout.boulevard.z0, w, 1.2, Palette.graniteWarm, Mat.Slate)

	-- 궁장 (광화문 자리 비움)
	local gateHalf = 60
	palaceWall(model, V3(P.x0, w, P.z1), V3(-gateHalf, w, P.z1))
	palaceWall(model, V3(gateHalf, w, P.z1), V3(P.x1 - 12, w, P.z1))
	palaceWall(model, V3(P.x0, w, P.z0), V3(P.x1, w, P.z0))
	palaceWall(model, V3(P.x0, w, P.z0), V3(P.x0, w, P.z1))
	palaceWall(model, V3(P.x1, w, P.z0), V3(P.x1, w, P.z1 - 12))

	-- 동십자각 (남동쪽 모서리 망루)
	local dsj = Builder.model(model, "Dongsipjagak")
	Builder.box(dsj, V3(26, 16, 26), CFrame.new(P.x1, w + 8, P.z1), Palette.granite, Mat.Cobblestone)
	Hanok.hall(dsj, CFrame.new(P.x1, w + 16, P.z1) * CFrame.Angles(0, SOUTH, 0), {
		bays = 1,
		depthBays = 1,
		bay = 14,
		colH = 9,
		palace = true,
		platformH = 0.6,
		platformMargin = 2,
		walls = "open",
		roofStyle = "hip",
		overhang = 4.5,
		japsang = 3,
	})

	-- 광화문 + 월대 + 해치
	local gz = P.z1
	Fortress.gate(model, CFrame.new(0, w, gz) * CFrame.Angles(0, SOUTH, 0), {
		name = "Gwanghwamun",
		width = gateHalf * 2,
		depth = 44,
		height = 24,
		arches = { { x = 0, w = 18, spring = 11 }, { x = -32, w = 13, spring = 9 }, { x = 32, w = 13, spring = 9 } },
		hall = { bays = 3, depthBays = 2, bay = 17, colH = 13, twoStory = true, roofStyle = "hip", japsang = 5 },
		sign = "光化門",
	})
	-- 월대 (2023년 복원된 광화문 앞 넓은 단)
	Builder.box(model, V3(70, 2.2, 26), CFrame.new(0, w + 1.1, gz + 22 + 13), Palette.granite, Mat.Granite)
	Builder.wedge(
		model,
		V3(18, 2.2, 8),
		CFrame.new(0, w + 1.1, gz + 22 + 26 + 4) * CFrame.Angles(0, SOUTH, 0),
		Palette.graniteDark,
		Mat.Granite
	)
	railing(model, -34, -10, gz + 23, gz + 47, w + 2.2, 0)
	railing(model, 10, 34, gz + 23, gz + 47, w + 2.2, 0)
	for _, x in { -46, 46 } do
		Props.haechi(model, CFrame.new(x, w, gz + 40) * CFrame.Angles(0, SOUTH, 0))
	end
	Text.infoBoard(model, CFrame.new(70, w, gz + 44) * CFrame.Angles(0, SOUTH, 0), Credits.byId.gwanghwamun)

	-- 영제교 (흥례문 앞 금천과 돌다리)
	local cz = gz - 85
	Builder.box(model, V3(220, 0.3, 12), CFrame.new(0, w + 0.15, cz), Palette.water, Mat.Glass, { Transparency = 0.15, CanCollide = false })
	for _, side in { -1, 1 } do
		Builder.box(model, V3(220, 1.6, 1.6), CFrame.new(0, w + 0.8, cz + side * 6.8), Palette.granite, Mat.Granite)
	end
	Builder.box(model, V3(22, 1.4, 20), CFrame.new(0, w + 1.2, cz), Palette.granite, Mat.Granite)
	for _, x in { -11, 11 } do
		Builder.box(model, V3(1, 2.4, 20), CFrame.new(x, w + 3.1, cz), Palette.granite, Mat.Granite)
	end

	-- 흥례문 (담장 속 문)
	local hz = gz - 130
	Hanok.hall(model, CFrame.new(0, w, hz) * CFrame.Angles(0, SOUTH, 0), {
		name = "Heungnyemun",
		bays = 3,
		depthBays = 2,
		bay = 14,
		colH = 12,
		palace = true,
		platformH = 2,
		twoStory = true,
		roofStyle = "hipgable",
		walls = "open",
		japsang = 5,
		sign = "興禮門",
	})
	palaceWall(model, V3(-170, w, hz), V3(-30, w, hz))
	palaceWall(model, V3(30, w, hz), V3(170, w, hz))

	-- 근정전 마당과 회랑
	local C = { x0 = -140, x1 = 140, z0 = -862, z1 = hz - 26 }
	Builder.slab(model, C.x0 + 6, C.x1 - 6, C.z0 + 6, C.z1 - 6, w + 0.15, 0.4, Color3.fromRGB(176, 170, 156), Mat.Cobblestone)
	local hw = 6
	Hanok.corridor(model, V3(C.x0, w, C.z0), V3(C.x1, w, C.z0), { outward = 1 })
	Hanok.corridor(model, V3(C.x0, w, C.z0 + hw), V3(C.x0, w, C.z1 - hw), { outward = 1 })
	Hanok.corridor(model, V3(C.x1, w, C.z1 - hw), V3(C.x1, w, C.z0 + hw), { outward = 1 })
	Hanok.corridor(model, V3(C.x1, w, C.z1), V3(24, w, C.z1), { outward = 1 })
	Hanok.corridor(model, V3(-24, w, C.z1), V3(C.x0, w, C.z1), { outward = 1 })
	-- 근정문
	Hanok.hall(model, CFrame.new(0, w, C.z1) * CFrame.Angles(0, SOUTH, 0), {
		name = "Geunjeongmun",
		bays = 3,
		depthBays = 2,
		bay = 15,
		colH = 12,
		palace = true,
		platformH = 1.6,
		walls = "open",
		roofStyle = "hipgable",
		japsang = 5,
		sign = "勤政門",
	})
	-- 박석 길과 품계석
	Builder.slab(model, -9, 9, -790, C.z1 - 20, w + 0.45, 0.4, Palette.graniteWarm, Mat.Slate)
	for k = 0, 11 do
		local z = C.z1 - 32 - k * 7
		for _, x in { -16, 16 } do
			Builder.box(model, V3(1.6, 2.6, 1.0), CFrame.new(x, w + 1.6, z), Palette.granite, Mat.Granite)
			Builder.box(model, V3(2.6, 0.6, 1.8), CFrame.new(x, w + 0.6, z), Palette.granite, Mat.Granite)
		end
	end

	-- 근정전: 이중 월대 위 중층 팔작지붕
	local gjz = -775
	local y1 = terrace(model, 0, gjz, 150, 124, w, 4.5, 20)
	local y2 = terrace(model, 0, gjz - 4, 120, 100, y1, 4.5, 16)
	Hanok.hall(model, CFrame.new(0, y2, gjz - 6) * CFrame.Angles(0, SOUTH, 0), {
		name = "Geunjeongjeon",
		bays = 5,
		depthBays = 5,
		bay = 15,
		colH = 19,
		colD = 2.0,
		palace = true,
		platformH = 2,
		platformMargin = 3,
		twoStory = true,
		upperColH = 15,
		roofStyle = "hipgable",
		japsang = 7,
		sign = "勤政殿",
	})
	-- 월대 위 드무(청동 솥)
	for _, x in { -52, 52 } do
		Builder.cylY(model, 3, 4.4, CFrame.new(x, y2 + 1.5, gjz + 40), Palette.metalDark, Mat.Metal)
	end
	Text.infoBoard(model, CFrame.new(46, w, C.z1 - 40) * CFrame.Angles(0, SOUTH, 0), Credits.byId.geunjeongjeon)

	-- 사정전 (근정전 뒤 편전)
	Hanok.hall(model, CFrame.new(0, w, -912) * CFrame.Angles(0, SOUTH, 0), {
		name = "Sajeongjeon",
		bays = 5,
		depthBays = 3,
		bay = 12,
		colH = 13,
		palace = true,
		platformH = 3,
		roofStyle = "hipgable",
		japsang = 5,
		sign = "思政殿",
	})

	-- 경회루와 연못
	local pond = { x0 = -318, x1 = -168, z0 = -900, z1 = -720 }
	local pm = Builder.model(model, "Gyeonghoeru")
	-- 연못: 지면보다 낮게 파고 돌로 호안을 쌓았다
	local rimTop = w + 1.2
	local bedY = -3.5
	Builder.slab(
		pm,
		pond.x0,
		pond.x1,
		pond.z0,
		pond.z1,
		-1.6,
		0.4,
		Palette.water,
		Mat.Glass,
		{ Transparency = 0.2, CanCollide = false, CanQuery = false, Name = "Water" }
	)
	Builder.slab(pm, pond.x0, pond.x1, pond.z0, pond.z1, bedY, 3.5, Color3.fromRGB(70, 90, 80), Mat.Mud)
	for _, e in
		{
			{ pond.x0, pond.x1, pond.z0, pond.z0 + 2 },
			{ pond.x0, pond.x1, pond.z1 - 2, pond.z1 },
			{ pond.x0, pond.x0 + 2, pond.z0, pond.z1 },
			{ pond.x1 - 2, pond.x1, pond.z0, pond.z1 },
		}
	do
		Builder.slab(pm, e[1], e[2], e[3], e[4], rimTop, rimTop - bedY + 1, Palette.granite, Mat.Cobblestone)
	end
	-- 누각 섬
	local px, pz = -238, -810
	local isl = { w = 106, d = 82 }
	Builder.slab(
		pm,
		px - isl.w / 2,
		px + isl.w / 2,
		pz - isl.d / 2,
		pz + isl.d / 2,
		rimTop,
		rimTop - bedY + 1,
		Palette.granite,
		Mat.Cobblestone
	)
	-- 정면 7칸(남북) × 측면 5칸, 돌기둥 48개 (바깥 네모기둥 24 + 안쪽 둥근기둥 24)
	local bayL, bayS = 13, 13
	local L, S = 7 * bayL, 5 * bayS
	local pillarH = 16
	local floorY = rimTop + pillarH
	for i = 0, 5 do
		for j = 0, 7 do
			local x = px - S / 2 + i * bayS
			local z = pz - L / 2 + j * bayL
			local outer = i == 0 or i == 5 or j == 0 or j == 7
			if outer then
				Builder.box(pm, V3(2.2, pillarH, 2.2), CFrame.new(x, rimTop + pillarH / 2, z), Palette.granite, Mat.Granite)
			else
				Builder.cylY(pm, pillarH, 2.4, CFrame.new(x, rimTop + pillarH / 2, z), Palette.granite, Mat.Granite)
			end
		end
	end
	Hanok.hall(pm, CFrame.new(px, floorY, pz) * CFrame.Angles(0, -math.pi / 2, 0), {
		name = "Upper",
		bays = 7,
		depthBays = 5,
		bay = bayL,
		depthBay = bayS,
		colH = 13,
		palace = true,
		platformH = 1,
		platformMargin = 1.5,
		walls = "open",
		raisedFloor = 0.1,
		roofStyle = "hipgable",
		japsang = 6,
		sign = "慶會樓",
	})
	-- 동쪽 돌다리 3개
	for _, dz in { -26, 0, 26 } do
		local x0, x1 = px + isl.w / 2, pond.x1
		Builder.box(pm, V3(x1 - x0 + 4, 1.4, 9), CFrame.new((x0 + x1) / 2, rimTop - 0.6, pz + dz), Palette.granite, Mat.Granite)
		Builder.box(pm, V3(2, rimTop - bedY, 7), CFrame.new((x0 + x1) / 2, (rimTop + bedY) / 2 - 1, pz + dz), Palette.granite, Mat.Granite)
		for _, sz in { -4.2, 4.2 } do
			Builder.box(
				pm,
				V3(x1 - x0 + 4, 2, 0.6),
				CFrame.new((x0 + x1) / 2 + 1, rimTop + 1.1, pz + dz + sz),
				Palette.granite,
				Mat.Granite
			)
		end
	end
	-- 소나무 섬 2개
	for _, isle in { V3(-290, 0, -748), V3(-290, 0, -872) } do
		Builder.slab(pm, isle.X - 9, isle.X + 9, isle.Z - 9, isle.Z + 9, rimTop, rimTop - bedY + 1, Palette.granite, Mat.Cobblestone)
		Builder.slab(pm, isle.X - 8, isle.X + 8, isle.Z - 8, isle.Z + 8, rimTop + 0.3, 0.4, Palette.grass, Mat.Grass)
		Nature.tree(pm, V3(isle.X, rimTop + 0.3, isle.Z), "pine", rng, 0.9)
	end
	Text.infoBoard(model, CFrame.new(-150, w, -700) * CFrame.Angles(0, math.pi / 2, 0), Credits.byId.gyeonghoeru)

	-- 정원수
	local trees = Builder.folder(model, "Trees")
	for _ = 1, 46 do
		local x, z = rng:range(P.x0 + 15, P.x1 - 15), rng:range(P.z0 + 15, P.z1 - 15)
		local inCourt = x > C.x0 - 12 and x < C.x1 + 12 and z > C.z0 - 12 and z < C.z1 + 30
		local inPond = x > pond.x0 - 12 and x < pond.x1 + 12 and z > pond.z0 - 12 and z < pond.z1 + 12
		local inFront = math.abs(x) < 70 and z > hz - 30
		local inBack = math.abs(x) < 60 and z < -880
		if not (inCourt or inPond or inFront or inBack) then
			Nature.tree(trees, V3(x, w, z), rng:chance(0.6) and "pine" or (rng:chance(0.5) and "maple" or "zelkova"), rng, 1)
		end
	end
	return model
end

return Gyeongbokgung
