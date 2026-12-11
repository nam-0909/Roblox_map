--[[
	성문과 기념문: 숭례문, 흥인지문(옹성), 독립문(영은문 주초)
]]

local Root = script.Parent.Parent
local Builder = require(Root.Core.Builder)
local Palette = require(Root.Core.Palette)
local Text = require(Root.Core.Text)
local Fortress = require(Root.Kit.Fortress)
local Nature = require(Root.Kit.Nature)
local Layout = require(Root.World.Layout)
local Credits = require(Root.Data.Credits)

local Gates = {}
local V3 = Vector3.new
local Mat = Enum.Material
local Y = Layout.Y

local function lawnIsland(parent, x0, x1, z0, z1)
	Builder.slab(parent, x0, x1, z0, z1, Y.walk, 1.2, Palette.curb, Mat.Concrete)
	Builder.slab(parent, x0 + 1.2, x1 - 1.2, z0 + 1.2, z1 - 1.2, Y.walk + 0.15, 0.4, Palette.grass, Mat.Grass)
end

-- 숭례문: 도심 남쪽 광장 끝 교통섬. 남쪽(+Z)을 바라본다
function Gates.sungnyemun(root, _rng)
	local S = Layout.sungnyemun
	local model = Builder.model(root, "Sungnyemun")
	Builder.farLOD(model)
	lawnIsland(model, S.x0, S.x1, S.z0, S.z1)
	local base = Y.walk + 0.15
	local cf = CFrame.new(S.x, base, S.z) * CFrame.Angles(0, math.pi, 0)
	Fortress.gate(model, cf, {
		name = "Gate",
		width = 92,
		depth = 40,
		height = 22,
		arches = { { x = 0, w = 17, spring = 11 } },
		hall = { bays = 5, depthBays = 2, bay = 14, colH = 13, twoStory = true, roofStyle = "hip", japsang = 7 },
		sign = "崇禮門",
		signVertical = true,
	})
	-- 2013년 복원 때 되살린 양옆 성벽 일부
	for _, sx in { -1, 1 } do
		local a = V3(S.x + sx * 46, base, S.z)
		local b = V3(S.x + sx * 78, base, S.z)
		Fortress.wall(model, a, b, { height = 17, thickness = 12, outward = sx, parapet = { unit = 8 } })
	end
	-- 잔디 위 낮은 나무와 안내판
	for _, p in { V3(-62, 0, -10), V3(62, 0, -10), V3(-62, 0, -52), V3(62, 0, -52) } do
		Nature.shrub(model, V3(S.x + p.X, base, S.z + p.Z + 22), 5, Palette.leafDark)
	end
	Text.infoBoard(model, CFrame.new(S.x + 30, base, S.z1 - 4) * CFrame.Angles(0, math.pi, 0), Credits.byId.sungnyemun)
	return model
end

-- 흥인지문: 동쪽을 바라보고, 바깥에 반원형 옹성
function Gates.heunginjimun(root, rng)
	local H = Layout.heunginjimun
	local model = Builder.model(root, "Heunginjimun")
	Builder.farLOD(model)
	local base = Y.walk
	-- 성문 앞뒤 광장
	Builder.slab(model, H.cell.x0, H.cell.x1, H.cell.z0, H.cell.z1, base + 0.1, 0.4, Palette.graniteWarm, Mat.Slate)
	local cf = CFrame.new(H.x, base, H.z) * CFrame.Angles(0, -math.pi / 2, 0)
	Fortress.gate(model, cf, {
		name = "Gate",
		width = 86,
		depth = 36,
		height = 21,
		arches = { { x = 0, w = 16, spring = 10 } },
		hall = { bays = 5, depthBays = 2, bay = 13, colH = 12, twoStory = true, roofStyle = "hip", japsang = 7 },
		sign = "興仁之門",
	})
	-- 옹성 (동쪽 반원, 남쪽으로 출입구가 열림)
	Fortress.ongseong(model, V3(H.x + 18, base, H.z), 46, -math.pi / 2, math.pi * 0.32, {
		height = 17,
		thickness = 9,
		outward = -1,
	})
	-- 남북으로 이어지는 성벽 토막
	for _, sz in { -1, 1 } do
		Fortress.wall(
			model,
			V3(H.x, base, H.z + sz * 43),
			V3(H.x, base, H.z + sz * 68),
			{ height = 16, thickness = 12, outward = -sz, parapet = { unit = 8 } }
		)
	end
	Text.infoBoard(model, CFrame.new(H.x - 34, base, H.z + 60) * CFrame.Angles(0, math.pi / 2, 0), Credits.byId.heunginjimun)
	for _, p in { V3(-40, 0, -60), V3(-40, 0, 40), V3(80, 0, -66) } do
		Nature.tree(model, V3(H.x + p.X, base, H.z + p.Z), "zelkova", rng, 1)
	end
	return model
end

-- 독립문: 화강암 아치 문 + 앞쪽 영은문 주초 2개
function Gates.dongnimmun(parent, cf)
	local model = Builder.model(parent, "Dongnimmun")
	local g, mat = Palette.granite, Mat.Granite
	local W, D = 38, 20
	Fortress.archWall(model, cf, {
		width = W,
		height = 34,
		depth = D,
		arches = { { x = 0, w = 12.5, spring = 16 } },
		color = g,
		material = mat,
	})
	-- 상부 (처마 돌림띠 + 현판부 + 여장)
	Builder.box(model, V3(W + 2.4, 1.6, D + 2.4), cf * CFrame.new(0, 34.8, 0), Palette.graniteWarm, mat)
	local attic = Builder.box(model, V3(W - 2, 9, D - 2), cf * CFrame.new(0, 40.1, 0), g, mat)
	Text.surface(
		attic,
		"독립문",
		{ face = Enum.NormalId.Front, color = Palette.boardBlack, ppu = 20, scaleX = 0.5, scaleY = 0.55, maxDistance = 600 }
	)
	Text.surface(
		attic,
		"獨立門",
		{ face = Enum.NormalId.Back, color = Palette.boardBlack, ppu = 20, scaleX = 0.5, scaleY = 0.55, maxDistance = 600 }
	)
	Builder.box(model, V3(W - 1, 1, D - 1), cf * CFrame.new(0, 45.1, 0), Palette.graniteWarm, mat)
	for i = -4, 4 do
		for _, sz in { -1, 1 } do
			Builder.box(model, V3(2.2, 2.4, 1.2), cf * CFrame.new(i * 4.2, 46.8, sz * (D / 2 - 1.4)), g, mat)
		end
	end
	-- 영은문 주초
	for _, sx in { -1, 1 } do
		Builder.box(model, V3(4, 1.2, 4), cf * CFrame.new(sx * 10, 0.6, -34), g, mat)
		Builder.box(model, V3(2.8, 8, 2.8), cf * CFrame.new(sx * 10, 5.2, -34), Palette.graniteWarm, mat)
		Builder.box(model, V3(3.4, 1, 3.4), cf * CFrame.new(sx * 10, 9.6, -34), g, mat)
	end
	return model
end

return Gates
