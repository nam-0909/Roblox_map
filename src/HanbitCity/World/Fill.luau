--[[
	Fill: 구역을 채우는 공통 도우미
	  buildings    블록 둘레 대지마다 건물 세우기
	  hanokBlock   블록 하나를 한옥 살림집 격자로 채우기
	  poles        전봇대 + 늘어진 전선 (한국 골목 풍경)
	  parkedCars   블록 둘레 도로변 주차 차량 (엄폐물)
	  trafficLights 교차로 신호등
	  trees        사각 영역에 나무 흩뿌리기 (피할 영역 지정)
	  spawn        스폰 지점 표시 파트 (게임 코드에서 사용)
]]

local Root = script.Parent.Parent
local Builder = require(Root.Core.Builder)
local Palette = require(Root.Core.Palette)
local Hanok = require(Root.Kit.Hanok)
local Nature = require(Root.Kit.Nature)
local Props = require(Root.Kit.Props)
local Layout = require(script.Parent.Layout)
local Streets = require(script.Parent.Streets)

local Fill = {}
local V3 = Vector3.new
local Mat = Enum.Material
local Y = Layout.Y

-- 블록 둘레 대지에 picker(lot) 로 건물 세우기
function Fill.buildings(_parent, cell, rng, lotOpts, picker)
	local lots, inner = Streets.lots(cell, lotOpts or {}, rng)
	for _, lot in lots do
		picker(lot)
	end
	return lots, inner
end

-- 블록 안쪽 마당(빈 땅) 채우기: 주차장 또는 녹지
function Fill.courtyard(parent, inner, rng, kind)
	local w, d = inner.x1 - inner.x0, inner.z1 - inner.z0
	if w < 8 or d < 8 then
		return
	end
	local cz = (inner.z0 + inner.z1) / 2
	if kind == "parking" then
		Builder.slab(
			parent,
			inner.x0 + 1,
			inner.x1 - 1,
			inner.z0 + 1,
			inner.z1 - 1,
			Y.walk + 0.05,
			0.2,
			Palette.asphaltLight,
			Mat.Asphalt,
			{ CastShadow = false }
		)
		local n = math.floor((w - 4) / 9)
		for i = 0, n - 1 do
			if rng:chance(0.55) then
				Props.car(parent, CFrame.new(inner.x0 + 6.5 + i * 9, Y.walk + 0.1, cz + (rng:chance(0.5) and -d / 4 or d / 4)), rng)
			end
		end
	else
		Builder.slab(
			parent,
			inner.x0 + 1,
			inner.x1 - 1,
			inner.z0 + 1,
			inner.z1 - 1,
			Y.walk + 0.1,
			0.3,
			Palette.grass,
			Mat.Grass,
			{ CastShadow = false }
		)
		local n = math.max(1, math.floor(w * d / 700))
		for _ = 1, n do
			Nature.tree(
				parent,
				V3(rng:range(inner.x0 + 4, inner.x1 - 4), Y.walk + 0.2, rng:range(inner.z0 + 4, inner.z1 - 4)),
				kind or "zelkova",
				rng,
				0.9
			)
		end
	end
end

-- 한옥 블록: 북쪽 줄은 북쪽을, 남쪽 줄은 남쪽을 바라보는 살림집 격자
function Fill.hanokBlock(parent, cell, rng, o)
	o = o or {}
	local inset = o.inset or 4
	local gap = o.gap or 4
	local x0, x1, z0, z1 = cell.x0 + inset, cell.x1 - inset, cell.z0 + inset, cell.z1 - inset
	local W, D = o.W or 52, o.D or 46
	local nx = math.max(1, math.floor((x1 - x0 + gap) / (W + gap)))
	local nz = math.max(1, math.floor((z1 - z0 + gap) / (D + gap)))
	local wFit = (x1 - x0 - (nx - 1) * gap) / nx
	local dFit = (z1 - z0 - (nz - 1) * gap) / nz
	local model = Builder.model(parent, "HanokBlock")
	Builder.slab(model, x0 - 1, x1 + 1, z0 - 1, z1 + 1, Y.walk + 0.05, 0.2, Palette.stonePave, Mat.Cobblestone, { CastShadow = false })
	for i = 0, nx - 1 do
		for j = 0, nz - 1 do
			local cx = x0 + wFit / 2 + i * (wFit + gap)
			local cz = z0 + dFit / 2 + j * (dFit + gap)
			local yaw = (j + 0.5 < nz / 2) and 0 or math.pi
			local cf = CFrame.new(cx, Y.walk + 0.1, cz) * CFrame.Angles(0, yaw, 0)
			if rng:chance(o.density or 0.85) then
				Hanok.house(model, cf, { width = wFit, depth = dFit, mirror = rng:chance(0.5) }, rng)
			else
				-- 빈 마당: 텃밭 + 감나무 + 장독대
				Builder.box(model, V3(wFit - 10, 0.6, dFit - 12), cf * CFrame.new(0, 0.3, 0), Palette.dirt, Mat.Ground)
				for k = 0, 3 do
					Builder.box(
						model,
						V3(wFit - 14, 0.8, 1.4),
						cf * CFrame.new(0, 0.8, -dFit / 2 + 10 + k * 5),
						Palette.leaf,
						Mat.LeafyGrass,
						{ CastShadow = false }
					)
				end
				Nature.tree(model, cf * V3(wFit / 2 - 6, 0, dFit / 2 - 6), "persimmon", rng, 0.9)
				Hanok.jangdokdae(model, cf * CFrame.new(-wFit / 2 + 7, 0, dFit / 2 - 5), rng)
				Hanok.damjang(model, cf * V3(-wFit / 2, 0, -dFit / 2), cf * V3(wFit / 2, 0, -dFit / 2), { height = 4.5 })
			end
		end
	end
	return model
end

-- 전봇대 줄 + 전선. a, b = 바닥 위 시작/끝, side = 전봇대가 서는 쪽 수평 방향
function Fill.poles(parent, a, b, spacing, rng, roadDir)
	local d = b - a
	local len = d.Magnitude
	local n = math.max(1, math.floor(len / spacing))
	local prevTop
	for k = 0, n do
		local p = a + d * (k / n)
		Props.pole(parent, p, roadDir, rng)
		local top = p + V3(0, 24.6, 0)
		if prevTop then
			Props.wire(parent, prevTop, top, rng:range(1.2, 2.4))
			Props.wire(parent, prevTop + V3(0, -1.6, 0), top + V3(0, -1.6, 0), rng:range(1.4, 2.8))
			-- 아래쪽 굵은 통신선 다발
			Props.wire(parent, prevTop + V3(0, -9.1, 0), top + V3(0, -9.1, 0), rng:range(2, 3.4), 0.3)
		end
		prevTop = top
	end
end

-- 블록 둘레 도로에 주차 차량. offset = 연석에서 차 중심까지
function Fill.parkedCars(parent, cell, rng, chance, offset)
	chance = chance or 0.25
	offset = offset or 4.5
	local edges = {
		{ V3(cell.x0 + 14, 0, cell.z0 - offset), V3(cell.x1 - 14, 0, cell.z0 - offset), 0 },
		{ V3(cell.x0 + 14, 0, cell.z1 + offset), V3(cell.x1 - 14, 0, cell.z1 + offset), 0 },
		{ V3(cell.x0 - offset, 0, cell.z0 + 14), V3(cell.x0 - offset, 0, cell.z1 - 14), math.pi / 2 },
		{ V3(cell.x1 + offset, 0, cell.z0 + 14), V3(cell.x1 + offset, 0, cell.z1 - 14), math.pi / 2 },
	}
	for _, e in edges do
		local a, b, yaw = e[1], e[2], e[3]
		local len = (b - a).Magnitude
		local n = math.floor(len / 18)
		for k = 0, n do
			if rng:chance(chance) then
				local p = a + (b - a) * (k / math.max(1, n))
				local cf = CFrame.new(p.X, Y.road, p.Z) * CFrame.Angles(0, yaw + (rng:chance(0.5) and math.pi / 2 or -math.pi / 2), 0)
				if rng:chance(0.18) then
					Props.taxi(parent, cf, rng)
				else
					Props.car(parent, cf, rng)
				end
			end
		end
	end
end

-- 교차로 네 귀퉁이 신호등 (도로 폭 minWidth 이상인 곳만)
function Fill.trafficLights(parent, spec, minWidth, rng)
	minWidth = minWidth or 24
	local xg = Streets.gaps(spec.xBlocks, spec.x0, spec.x1)
	local zg = Streets.gaps(spec.zBlocks, spec.z0, spec.z1)
	for _, gx in xg do
		for _, gz in zg do
			if gx[2] - gx[1] >= minWidth and gz[2] - gz[1] >= minWidth and (not rng or rng:chance(0.7)) then
				-- 두 귀퉁이에만 (마주 보게)
				Props.trafficLight(parent, V3(gx[1] - 2, Y.walk, gz[1] - 2), V3(0, 0, 1), math.min(14, (gz[2] - gz[1]) / 2))
				Props.trafficLight(parent, V3(gx[2] + 2, Y.walk, gz[2] + 2), V3(0, 0, -1), math.min(14, (gz[2] - gz[1]) / 2))
			end
		end
	end
end

-- 사각 영역에 나무 흩뿌리기. avoid = 사각형 목록
function Fill.trees(parent, rect, n, kinds, rng, avoid, y, scale)
	local placed = 0
	for _ = 1, n * 3 do
		if placed >= n then
			break
		end
		local x, z = rng:range(rect.x0, rect.x1), rng:range(rect.z0, rect.z1)
		local ok = true
		for _, r in avoid or {} do
			if Layout.inside(x, z, r) then
				ok = false
				break
			end
		end
		if ok then
			local base = type(y) == "function" and y(x, z) or (y or Y.ground)
			Nature.tree(parent, V3(x, base, z), type(kinds) == "table" and rng:pick(kinds) or kinds, rng, scale or 1)
			placed += 1
		end
	end
end

-- 스폰 지점 (보이지 않는 표시 파트). 게임 스크립트가 HanbitCity.SpawnPoints 폴더를 읽어 쓴다
function Fill.spawn(folder, name, pos, zone)
	local p = Builder.box(folder, V3(6, 1, 6), CFrame.new(pos + V3(0, 0.5, 0)), Palette.white, Mat.SmoothPlastic, {
		Transparency = 1,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Name = name,
	})
	p:SetAttribute("Zone", zone)
	return p
end

return Fill
