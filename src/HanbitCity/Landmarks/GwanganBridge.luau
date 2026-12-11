--[[
	광안대교 오마주: 강 하구를 건너는 복층 현수교
	주탑 2개, 포물선 주케이블, 행어, 아래층 트러스, 야간 조명 띠.
	북쪽·남쪽 진입 경사로로 해안도로와 이어진다.
]]

local Root = script.Parent.Parent
local Builder = require(Root.Core.Builder)
local Palette = require(Root.Core.Palette)
local Text = require(Root.Core.Text)
local Layout = require(Root.World.Layout)
local Credits = require(Root.Data.Credits)

local Bridge = {}
local V3 = Vector3.new
local Mat = Enum.Material
local Y = Layout.Y

function Bridge.build(root)
	local B = Layout.bridges.gwangan
	local model = Builder.model(root, "GwanganBridge")
	local x, W, top = B.x, B.width, B.deckY
	local hw = W / 2
	local deckT = 3
	local lowerY = top - 10
	local white = Color3.fromRGB(232, 234, 236)
	local light = { CastShadow = false }

	-- 진입 경사로 (해안도로 → 상판)
	local rampN = B.z0 - B.rampN
	Builder.wedge(
		model,
		V3(W, top - Y.road, rampN),
		CFrame.new(x, Y.road + (top - Y.road) / 2, B.rampN + rampN / 2),
		Palette.asphalt,
		Mat.Asphalt
	)
	local rampS = B.rampS - B.z1
	Builder.wedge(
		model,
		V3(W, top - Y.road, rampS),
		CFrame.new(x, Y.road + (top - Y.road) / 2, B.z1 + rampS / 2) * CFrame.Angles(0, math.pi, 0),
		Palette.asphalt,
		Mat.Asphalt
	)
	for _, r in { { B.rampN, B.z0, Y.road, top }, { B.rampS, B.z1, Y.road, top } } do
		for _, sx in { -1, 1 } do
			local a = V3(x + sx * (hw - 0.8), r[3] + 1.6, r[1])
			local b = V3(x + sx * (hw - 0.8), r[4] + 1.6, r[2])
			Builder.beam(model, a, b, 1.6, 3.2, Palette.concrete, Mat.Concrete)
		end
	end

	-- 상판 (위층 도로)
	local len = B.z1 - B.z0
	local zc = (B.z0 + B.z1) / 2
	Builder.box(model, V3(W, deckT, len), CFrame.new(x, top - deckT / 2, zc), Palette.asphalt, Mat.Asphalt, { Name = "Deck" })
	Builder.box(model, V3(W + 2, 1.4, len), CFrame.new(x, top - deckT - 0.7, zc), white, Mat.Metal)
	for _, sx in { -1, 1 } do
		Builder.box(model, V3(1.4, 3, len), CFrame.new(x + sx * (hw - 0.7), top + 1.5, zc), Palette.concrete, Mat.Concrete)
		Builder.box(model, V3(0.6, 0.5, len), CFrame.new(x + sx * (hw + 0.4), top - 1.2, zc), Color3.fromRGB(110, 90, 255), Mat.Neon, light)
	end
	-- 차선 (흰 점선 2줄 + 가장자리선)
	for _, lx in { -hw / 3, hw / 3 } do
		for z = B.z0 + 6, B.z1 - 6, 18 do
			Builder.box(model, V3(0.6, 0.1, 8), CFrame.new(x + lx, top + 0.05, z), Palette.laneWhite, Mat.SmoothPlastic, light)
		end
	end
	-- 아래층 (트러스로 연결된 복층 구조)
	Builder.box(model, V3(W - 4, 2, len), CFrame.new(x, lowerY, zc), Palette.concreteDark, Mat.Concrete)
	local bay = 15
	local nb = math.floor(len / bay)
	for i = 0, nb do
		local z = B.z0 + i * (len / nb)
		for _, sx in { -1, 1 } do
			local px = x + sx * (hw - 1)
			Builder.box(model, V3(0.9, top - deckT - lowerY, 0.9), CFrame.new(px, (top - deckT + lowerY) / 2, z), white, Mat.Metal)
			if i < nb then
				local z2 = B.z0 + (i + 1) * (len / nb)
				local a = V3(px, lowerY + 1, (i % 2 == 0) and z or z2)
				local b = V3(px, top - deckT - 0.5, (i % 2 == 0) and z2 or z)
				Builder.beam(model, a, b, 0.6, 0.6, white, Mat.Metal)
			end
		end
	end

	-- 중간 교각 (물속). 양 끝은 경사로 옹벽이 받친다
	for _, z in { Layout.river.z0 + 10, Layout.river.z1 - 5 } do
		local h = lowerY - 1 - Y.riverBed
		Builder.box(model, V3(W - 8, h, 6), CFrame.new(x, Y.riverBed + h / 2, z), Palette.concrete, Mat.Concrete)
	end

	-- 주탑
	local towers = { 190, 340 }
	local towerTop = top + 64
	local legX = hw + 3
	for _, tz in towers do
		Builder.box(model, V3(W + 18, 7, 18), CFrame.new(x, Y.riverBed + 3.5, tz), Palette.concrete, Mat.Concrete)
		for _, sx in { -1, 1 } do
			local h = towerTop - (Y.riverBed + 7)
			Builder.box(model, V3(4.4, h, 6), CFrame.new(x + sx * legX, Y.riverBed + 7 + h / 2, tz), white, Mat.Concrete)
			Builder.box(model, V3(5.2, 3, 6.8), CFrame.new(x + sx * legX, towerTop + 1.5, tz), white, Mat.Concrete)
			Builder.box(
				model,
				V3(1, 20, 1),
				CFrame.new(x + sx * (legX + 2.3), towerTop - 12, tz - 3.2),
				Color3.fromRGB(120, 200, 255),
				Mat.Neon,
				light
			)
		end
		for _, cy in { lowerY - 3, top + 34, towerTop - 4 } do
			Builder.box(model, V3(legX * 2, 4, 5), CFrame.new(x, cy, tz), white, Mat.Concrete)
		end
	end

	-- 주케이블 (포물선) + 행어
	local t1, t2 = towers[1], towers[2]
	local sag = top + 4
	local function mainY(z)
		local c = (t1 + t2) / 2
		local half = (t2 - t1) / 2
		local u = (z - c) / half
		return sag + (towerTop - sag) * u * u
	end
	local function sideY(z, zt, za)
		-- 탑(zt)에서 앵커(za)까지 살짝 처진 곡선
		local u = (z - zt) / (za - zt)
		return towerTop + (top + 1.5 - towerTop) * u - 6 * u * (1 - u)
	end
	local function cableY(z)
		if z < t1 then
			return sideY(z, t1, B.z0)
		elseif z > t2 then
			return sideY(z, t2, B.z1)
		end
		return mainY(z)
	end
	for _, sx in { -1, 1 } do
		local cx = x + sx * legX
		local step = 7.5
		local z = B.z0
		local prev = V3(cx, cableY(z), z)
		while z < B.z1 - 0.01 do
			local nz = math.min(B.z1, z + step)
			if z < t1 and nz > t1 then
				nz = t1
			elseif z < t2 and nz > t2 then
				nz = t2
			end
			local p = V3(cx, cableY(nz), nz)
			Builder.beam(model, prev, p, 1.3, 1.3, white, Mat.Metal)
			prev = p
			z = nz
		end
		for hz = B.z0 + 10, B.z1 - 10, 10 do
			local cy = cableY(hz)
			if math.abs(hz - t1) > 4 and math.abs(hz - t2) > 4 and cy - top > 2.5 then
				Builder.beam(model, V3(cx, top, hz), V3(cx, cy, hz), 0.3, 0.3, white, Mat.Metal, { CanCollide = false })
			end
		end
	end

	Text.infoBoard(model, CFrame.new(1029, Y.walk, B.rampN - 6) * CFrame.Angles(0, -math.pi / 2, 0), Credits.byId.gwangandaegyo)
	return model
end

return Bridge
