--[[
	Streets: 격자형 구역(district) 만들기
	  - 구역 전체에 아스팔트를 깔고, 블록(가구)마다 보도 높이의 판을 올린다.
	    블록 사이 틈이 곧 도로가 된다.
	  - 도로 폭에 따라 중앙선(노란 실선), 차선(흰 점선), 횡단보도를 그린다.
	  - 블록 둘레를 따라 건물 대지(lot)를 나눠 준다.
]]

local Core = script.Parent.Parent.Core
local Builder = require(Core.Builder)
local Palette = require(Core.Palette)
local Layout = require(script.Parent.Layout)

local Streets = {}
local V3 = Vector3.new
local Mat = Enum.Material
local Y = Layout.Y

-- 구역의 블록 칸 목록
function Streets.cells(spec)
	local cells = {}
	for i, xb in spec.xBlocks do
		for j, zb in spec.zBlocks do
			table.insert(cells, { x0 = xb[1], x1 = xb[2], z0 = zb[1], z1 = zb[2], i = i, j = j })
		end
	end
	return cells
end

-- 블록 사이 / 구역 가장자리 도로 구간 목록. axis = "x" (남북 도로) | "z" (동서 도로)
local function gaps(blocks, lo, hi)
	local list = {}
	local prev = lo
	for _, b in blocks do
		if b[1] - prev > 1 then
			table.insert(list, { prev, b[1] })
		end
		prev = b[2]
	end
	if hi - prev > 1 then
		table.insert(list, { prev, hi })
	end
	return list
end
Streets.gaps = gaps

function Streets.blockSlab(parent, cell, color, material, holes)
	local top = Y.walk
	Builder.slabHoles(parent, cell, holes, top, 1.2, color or Palette.sidewalk, material or Mat.Pavement)
	-- 연석
	local c = Palette.curb
	Builder.box(
		parent,
		V3(cell.x1 - cell.x0, 0.9, 0.8),
		CFrame.new((cell.x0 + cell.x1) / 2, top - 0.35, cell.z0 + 0.4),
		c,
		Mat.Concrete,
		{ CastShadow = false }
	)
	Builder.box(
		parent,
		V3(cell.x1 - cell.x0, 0.9, 0.8),
		CFrame.new((cell.x0 + cell.x1) / 2, top - 0.35, cell.z1 - 0.4),
		c,
		Mat.Concrete,
		{ CastShadow = false }
	)
	Builder.box(
		parent,
		V3(0.8, 0.9, cell.z1 - cell.z0 - 1.6),
		CFrame.new(cell.x0 + 0.4, top - 0.35, (cell.z0 + cell.z1) / 2),
		c,
		Mat.Concrete,
		{ CastShadow = false }
	)
	Builder.box(
		parent,
		V3(0.8, 0.9, cell.z1 - cell.z0 - 1.6),
		CFrame.new(cell.x1 - 0.4, top - 0.35, (cell.z0 + cell.z1) / 2),
		c,
		Mat.Concrete,
		{ CastShadow = false }
	)
end

local function line(parent, x0, x1, z0, z1, color)
	if x1 - x0 < 0.5 or z1 - z0 < 0.5 then
		return
	end
	Builder.box(parent, V3(x1 - x0, 0.1, z1 - z0), CFrame.new((x0 + x1) / 2, Y.road + 0.05, (z0 + z1) / 2), color, Mat.SmoothPlastic, {
		CastShadow = false,
		CanCollide = false,
		CanQuery = false,
	})
end

-- 도로 한 구간의 노면 표시. along = "z" 면 남북 방향 도로
function Streets.markSegment(parent, along, c0, c1, s0, s1, width)
	-- c0..c1: 도로 폭 방향 좌표, s0..s1: 도로 진행 방향 좌표
	local mid = (c0 + c1) / 2
	local len = s1 - s0
	if len < 6 then
		return
	end
	local function seg(cA, cB, sA, sB, color)
		if along == "z" then
			line(parent, cA, cB, sA, sB, color)
		else
			line(parent, sA, sB, cA, cB, color)
		end
	end
	if width >= 40 then
		seg(mid - 1.1, mid - 0.4, s0, s1, Palette.laneYellow)
		seg(mid + 0.4, mid + 1.1, s0, s1, Palette.laneYellow)
		-- 흰 점선 차선
		local laneW = 11
		local nLanes = math.floor((width / 2 - 2) / laneW)
		for k = 1, nLanes - 1 do
			for _, sgn in { -1, 1 } do
				local c = mid + sgn * (1 + k * laneW)
				local s = s0 + 3
				while s + 6 < s1 - 3 do
					seg(c - 0.3, c + 0.3, s, s + 6, Palette.laneWhite)
					s += 14
				end
			end
		end
	elseif width >= 20 then
		seg(mid - 0.35, mid + 0.35, s0, s1, Palette.laneYellow)
	end
end

-- 횡단보도: 진행 방향 along 의 도로를 가로질러 s 위치에
function Streets.crosswalk(parent, along, c0, c1, s, depth)
	depth = depth or 7
	local w = c1 - c0
	local n = math.floor((w - 2) / 3.6)
	local start = c0 + (w - (n - 1) * 3.6) / 2
	for k = 0, n - 1 do
		local c = start + k * 3.6
		if along == "z" then
			line(parent, c - 0.9, c + 0.9, s - depth / 2, s + depth / 2, Palette.laneWhite)
		else
			line(parent, s - depth / 2, s + depth / 2, c - 0.9, c + 0.9, Palette.laneWhite)
		end
	end
end

--[[
	district: spec = { x0,x1,z0,z1, xBlocks, zBlocks, base="asphalt"|"stone"|false,
	                   baseRects = {...} (선택), skipCells = function(cell) -> bool,
	                   blockColor, blockMaterial, crosswalkMin }
	반환: 블록 칸 목록
]]
function Streets.district(parent, spec)
	local folder = Builder.folder(parent, "Streets")
	local baseColor = spec.base == "stone" and Palette.stonePave or Palette.asphalt
	local baseMat = spec.base == "stone" and Mat.Cobblestone or Mat.Asphalt
	if spec.base ~= false then
		for _, r in Builder.rectsMinus(spec.baseRects or { spec }, Layout.holes) do
			Builder.bigSlab(folder, r.x0, r.x1, r.z0, r.z1, Y.road, 1.4, baseColor, baseMat, { Name = "Road" })
		end
	end
	local cells = Streets.cells(spec)
	for _, cell in cells do
		if not (spec.skipCells and spec.skipCells(cell)) then
			Streets.blockSlab(folder, cell, spec.blockColor, spec.blockMaterial, Layout.holes)
		end
	end
	if spec.base == "asphalt" or spec.base == nil then
		local xg = gaps(spec.xBlocks, spec.x0, spec.x1)
		local zg = gaps(spec.zBlocks, spec.z0, spec.z1)
		local marks = Builder.folder(folder, "Markings")
		local cwMin = spec.crosswalkMin or 20
		-- 남북 도로 (x 틈), 동서 도로 사이 구간마다
		for _, g in xg do
			local w = g[2] - g[1]
			local sPrev = spec.z0
			local bounds = {}
			for _, zg2 in zg do
				table.insert(bounds, zg2)
			end
			table.insert(bounds, { spec.z1, spec.z1 })
			for _, zg2 in bounds do
				local s0, s1 = sPrev, zg2[1]
				if not (spec.skipMarks and spec.skipMarks("z", g[1], g[2], s0, s1)) then
					Streets.markSegment(marks, "z", g[1], g[2], s0 + 9, s1 - 9, w)
					if w >= cwMin and (zg2[2] - zg2[1]) >= cwMin then
						if s1 < spec.z1 then
							Streets.crosswalk(marks, "z", g[1], g[2], s1 - 4.5)
						end
						if s0 > spec.z0 then
							Streets.crosswalk(marks, "z", g[1], g[2], s0 + 4.5)
						end
					end
				end
				sPrev = zg2[2]
			end
		end
		for _, g in zg do
			local w = g[2] - g[1]
			local sPrev = spec.x0
			local bounds = {}
			for _, xg2 in xg do
				table.insert(bounds, xg2)
			end
			table.insert(bounds, { spec.x1, spec.x1 })
			for _, xg2 in bounds do
				local s0, s1 = sPrev, xg2[1]
				if not (spec.skipMarks and spec.skipMarks("x", g[1], g[2], s0, s1)) then
					Streets.markSegment(marks, "x", g[1], g[2], s0 + 9, s1 - 9, w)
					if w >= cwMin and (xg2[2] - xg2[1]) >= cwMin then
						if s1 < spec.x1 then
							Streets.crosswalk(marks, "x", g[1], g[2], s1 - 4.5)
						end
						if s0 > spec.x0 then
							Streets.crosswalk(marks, "x", g[1], g[2], s0 + 4.5)
						end
					end
				end
				sPrev = xg2[2]
			end
		end
	end
	return cells
end

--[[
	lots: 블록 둘레에 바깥(도로)을 바라보는 대지를 나눈다.
	o = { inset, depth, minW, maxW, gap }
	반환: { {cf, w, d, corner, side}... } (cf 는 보도 높이, LookVector = 도로 쪽)
]]
function Streets.lots(cell, o, rng)
	local inset = o.inset or 6
	local x0, x1, z0, z1 = cell.x0 + inset, cell.x1 - inset, cell.z0 + inset, cell.z1 - inset
	local W, D = x1 - x0, z1 - z0
	local depth = math.min(o.depth or 26, D / 2, W / 2)
	local minW, maxW, gap = o.minW or 18, o.maxW or 34, o.gap or 1.5
	local lots = {}
	local function run(len, place)
		local t = 0
		local list = {}
		while t < len - 0.1 do
			local w = rng:range(minW, maxW)
			if len - t - w < minW * 0.7 then
				w = len - t
			end
			table.insert(list, { t, w })
			t += w + gap
		end
		for idx, item in list do
			place(item[1] + item[2] / 2, item[2], idx == 1, idx == #list)
		end
	end
	local function add(x, z, yaw, w, corner, side)
		table.insert(lots, { cf = Builder.yaw(x, Y.walk, z, yaw), w = w, d = depth, corner = corner, side = side })
	end
	-- 북쪽 변 (z0) 정면 -Z, 남쪽 변 (z1) 정면 +Z
	run(W, function(t, w, first, last)
		add(x0 + t, z0 + depth / 2, 0, w, first or last, "n")
	end)
	run(W, function(t, w, first, last)
		add(x1 - t, z1 - depth / 2, math.pi, w, first or last, "s")
	end)
	-- 서쪽·동쪽 변 (모서리 사이)
	local innerLen = D - depth * 2 - gap * 2
	if innerLen > minW * 0.8 then
		run(innerLen, function(t, w)
			add(x0 + depth / 2, z1 - depth - gap - t, math.pi / 2, w, false, "w")
		end)
		run(innerLen, function(t, w)
			add(x1 - depth / 2, z0 + depth + gap + t, -math.pi / 2, w, false, "e")
		end)
	end
	return lots, { x0 = x0 + depth, x1 = x1 - depth, z0 = z0 + depth, z1 = z1 - depth }
end

-- 블록 가장자리 보도에 가로수·가로등
function Streets.sidewalkProps(parent, cell, rng, o)
	o = o or {}
	local Nature = require(script.Parent.Parent.Kit.Nature)
	local Props = require(script.Parent.Parent.Kit.Props)
	local treeKind = o.tree or "ginkgo"
	local spacing = o.spacing or 30
	local off = o.offset or 3
	local edges = {
		{ V3(cell.x0, 0, cell.z0 + off), V3(cell.x1, 0, cell.z0 + off), V3(0, 0, -1) },
		{ V3(cell.x0, 0, cell.z1 - off), V3(cell.x1, 0, cell.z1 - off), V3(0, 0, 1) },
		{ V3(cell.x0 + off, 0, cell.z0), V3(cell.x0 + off, 0, cell.z1), V3(-1, 0, 0) },
		{ V3(cell.x1 - off, 0, cell.z0), V3(cell.x1 - off, 0, cell.z1), V3(1, 0, 0) },
	}
	for e, edge in edges do
		local a, b, out = edge[1], edge[2], edge[3]
		local len = (b - a).Magnitude
		local n = math.floor((len - 20) / spacing)
		for k = 0, n do
			local p = a + (b - a).Unit * (10 + k * spacing) + V3(0, Y.walk, 0)
			if k % 2 == 0 then
				if o.trees ~= false then
					Nature.tree(parent, p, treeKind, rng, o.treeScale or 0.85)
				end
			elseif o.lamps ~= false then
				Props.streetLamp(parent, p, out, (k + e) % 4 == 1)
			end
		end
	end
end

return Streets
