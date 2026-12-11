--[[
	Fortress: 성곽 키트 (한양도성·수원 화성·성문 석축)
	  wall       직선 성벽 + 여장(성가퀴)
	  pathWall   지형 높이를 따라가는 성벽 (산 능선용)
	  archWall   홍예(아치) 통로가 뚫린 석축
	  gate       석축 + 중층 문루 (숭례문·흥인지문·광화문·팔달문)
	  ongseong   반원형 옹성
]]

local Core = script.Parent.Parent.Core
local Builder = require(Core.Builder)
local Palette = require(Core.Palette)
local Hanok = require(script.Parent.Hanok)

local Fortress = {}
local V3 = Vector3.new
local Mat = Enum.Material

-- 여장: 성벽 위 바깥쪽 가장자리를 따라 늘어선 낮은 담 (총안 사이 틈 포함)
function Fortress.parapet(parent, cf, length, o)
	o = o or {}
	local unit = o.unit or 9
	local h = o.height or 3.6
	local t = o.thickness or 1.6
	local color = o.color or Palette.granite
	local n = math.max(1, math.floor(length / unit + 0.5))
	local step = length / n
	for i = 0, n - 1 do
		local z = -length / 2 + (i + 0.5) * step
		Builder.box(parent, V3(t, h, step - 1.1), cf * CFrame.new(0, h / 2, z), color, o.material or Mat.Brick)
		-- 지붕돌(옥개)
		Builder.box(parent, V3(t + 0.6, 0.5, step - 0.9), cf * CFrame.new(0, h + 0.25, z), o.capColor or Palette.graniteDark, Mat.Slate)
	end
end

--[[
	wall: p1, p2 = 성벽 바닥 중심선 양 끝 (y = 바닥 높이)
	o.height, o.thickness, o.outward (+1 = 진행방향 오른쪽이 바깥), o.inner (안쪽 여장도)
]]
function Fortress.wall(parent, p1, p2, o)
	o = o or {}
	local H = o.height or 20
	local T = o.thickness or 10
	local d = V3(p2.X - p1.X, 0, p2.Z - p1.Z)
	local len = d.Magnitude
	if len < 0.5 then
		return
	end
	local baseY = math.min(p1.Y, p2.Y) - (o.bury or 2)
	local topY = math.max(p1.Y, p2.Y) + H
	local mid = V3((p1.X + p2.X) / 2, (baseY + topY) / 2, (p1.Z + p2.Z) / 2)
	local cf = Builder.lookAlong(mid, d)
	Builder.box(parent, V3(T, topY - baseY, len + (o.overlap or 0.6)), cf, o.color or Palette.granite, o.material or Mat.Cobblestone)
	-- 성벽 위 통로(회곽도)
	local top = cf * CFrame.new(0, (topY - baseY) / 2, 0)
	Builder.box(parent, V3(T - 0.2, 0.4, len + 0.6), top * CFrame.new(0, 0.2, 0), Palette.graniteDark, Mat.Slate, { CastShadow = false })
	local side = o.outward or 1
	Fortress.parapet(parent, top * CFrame.new(side * (T / 2 - 0.8), 0.4, 0), len, o.parapet)
	if o.inner then
		local inner = table.clone(o.parapet or {})
		inner.height = 2.2
		Fortress.parapet(parent, top * CFrame.new(-side * (T / 2 - 0.8), 0.4, 0), len, inner)
	end
	return topY
end

-- 지형 높이를 따라가는 성벽. points = {Vector3(x,0,z)...}, heightFn(x,z)
function Fortress.pathWall(parent, points, heightFn, o)
	o = o or {}
	local seg = o.segment or 22
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local d = b - a
		local n = math.max(1, math.ceil(d.Magnitude / seg))
		for k = 0, n - 1 do
			local pa = a + d * (k / n)
			local pb = a + d * ((k + 1) / n)
			pa = V3(pa.X, heightFn(pa.X, pa.Z), pa.Z)
			pb = V3(pb.X, heightFn(pb.X, pb.Z), pb.Z)
			Fortress.wall(parent, pa, pb, o)
		end
	end
end

--[[
	archWall: cf = 석축 바닥 중심, 로컬 X = 폭, Z = 깊이(통로 방향)
	o.width, o.height, o.depth, o.arches = {{x, w, spring}}
]]
function Fortress.archWall(parent, cf, o)
	local W, H, Dp = o.width, o.height, o.depth
	local color = o.color or Palette.granite
	local trim = o.trimColor or Palette.graniteWarm
	local mat = o.material or Mat.Cobblestone
	local function solid(x0, x1, y0, y1)
		if x1 - x0 > 0.05 and y1 - y0 > 0.05 then
			Builder.box(parent, V3(x1 - x0, y1 - y0, Dp), cf * CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, 0), color, mat)
		end
	end
	local arches = table.clone(o.arches)
	table.sort(arches, function(a, b)
		return a.x < b.x
	end)
	local x = -W / 2
	for _, a in arches do
		local left, r = a.x - a.w / 2, a.w / 2
		local crown = a.spring + r
		solid(x, left, 0, H)
		solid(left, left + a.w, crown, H)
		local n = 6
		for k = 0, n - 1 do
			local y0 = a.spring + r * k / n
			local y1 = a.spring + r * (k + 1) / n
			local ym = (y0 + y1) / 2
			local half = math.sqrt(math.max(0, r * r - (ym - a.spring) ^ 2))
			solid(left, a.x - half, y0, y1)
			solid(a.x + half, left + a.w, y0, y1)
		end
		-- 홍예 천장(볼트)과 앞뒤 홍예석
		local segs = 9
		for k = 0, segs - 1 do
			local t0, t1 = math.pi * k / segs, math.pi * (k + 1) / segs
			local tm = (t0 + t1) / 2
			local chord = 2 * (r + 0.6) * math.sin((t1 - t0) / 2) + 0.15
			local cx, cy = a.x + (r + 0.6) * math.cos(tm), a.spring + (r + 0.6) * math.sin(tm)
			local rot = CFrame.new(cx, cy, 0) * CFrame.Angles(0, 0, tm + math.pi / 2)
			Builder.box(parent, V3(chord, 1.2, Dp - 0.2), cf * rot, Palette.graniteDark, Mat.Granite)
			for _, zs in { -1, 1 } do
				local rr = r + 1.2
				local ccx, ccy = a.x + rr * math.cos(tm), a.spring + rr * math.sin(tm)
				local c2 = 2 * rr * math.sin((t1 - t0) / 2) + 0.1
				Builder.box(
					parent,
					V3(c2, 2.4, 0.7),
					cf * CFrame.new(ccx, ccy, zs * (Dp / 2 + 0.2)) * CFrame.Angles(0, 0, tm + math.pi / 2),
					trim,
					Mat.Granite
				)
			end
		end
		-- 바닥 박석
		Builder.box(parent, V3(a.w, 0.3, Dp), cf * CFrame.new(a.x, 0.15, 0), Palette.graniteDark, Mat.Slate)
		x = left + a.w
	end
	solid(x, W / 2, 0, H)
	-- 상단 돌림띠
	Builder.box(parent, V3(W + 1, 1, Dp + 1), cf * CFrame.new(0, H - 0.5, 0), trim, Mat.Granite)
end

--[[
	gate: 석축 + 문루. cf = 바닥 중심, LookVector = 성 바깥(정면)
	o.width, o.depth, o.height, o.arches, o.hall (Hanok.hall 옵션), o.sign
]]
function Fortress.gate(parent, cf, o)
	local model = Builder.model(parent, o.name or "Gate")
	local W, Dp, H = o.width, o.depth, o.height
	Fortress.archWall(model, cf, { width = W, height = H, depth = Dp, arches = o.arches, color = o.color })
	-- 석축 위 여장 (앞뒤, 좌우)
	local top = cf * CFrame.new(0, H, 0)
	local pOpts = { height = 3.2, unit = 8, color = o.parapetColor or Palette.brickGrey }
	Fortress.parapet(model, top * CFrame.new(0, 0, -Dp / 2 + 0.8) * CFrame.Angles(0, math.pi / 2, 0), W - 2, pOpts)
	Fortress.parapet(model, top * CFrame.new(0, 0, Dp / 2 - 0.8) * CFrame.Angles(0, math.pi / 2, 0), W - 2, pOpts)
	Fortress.parapet(model, top * CFrame.new(-W / 2 + 0.8, 0, 0), Dp - 4, pOpts)
	Fortress.parapet(model, top * CFrame.new(W / 2 - 0.8, 0, 0), Dp - 4, pOpts)
	-- 문루
	local hallOpts = table.clone(o.hall)
	hallOpts.name = "Munru"
	hallOpts.platformH = hallOpts.platformH or 1
	hallOpts.platformMargin = hallOpts.platformMargin or 2
	hallOpts.palace = true
	hallOpts.sign = o.sign
	hallOpts.signVertical = o.signVertical
	local _, topY = Hanok.hall(model, top, hallOpts)
	return model, H + topY
end

-- 옹성: center 기준 반지름 radius 의 원호 성벽 (각도 a0→a1, 라디안, 0 = +X)
function Fortress.ongseong(parent, center, radius, a0, a1, o)
	o = o or {}
	local n = o.segments or 14
	local pts = {}
	for i = 0, n do
		local a = a0 + (a1 - a0) * i / n
		table.insert(pts, V3(center.X + math.cos(a) * radius, center.Y, center.Z + math.sin(a) * radius))
	end
	for i = 1, n do
		Fortress.wall(parent, pts[i], pts[i + 1], {
			height = o.height or 18,
			thickness = o.thickness or 9,
			outward = o.outward or -1,
			overlap = 2.4,
			parapet = { unit = 8, color = o.parapetColor or Palette.brickGrey },
		})
	end
end

return Fortress
