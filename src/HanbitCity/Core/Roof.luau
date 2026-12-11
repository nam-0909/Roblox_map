--[[
	Roof: 한옥 기와지붕 생성기
	지붕을 위에서 아래로 내려가는 "링(사각 테두리)" 여러 개로 정의하고,
	링 사이를 삼각형으로 이어 곡선 처마(앙곡·안허리곡)를 표현한다.

	style
	  "hipgable" 팔작지붕 (궁궐 정전, 누각, 한옥 안채)
	  "hip"      우진각지붕 (숭례문·흥인지문·광화문 문루)
	  "gable"    맞배지붕 (회랑, 대문, 작은 부속채)
]]

local Builder = require(script.Parent.Builder)
local Palette = require(script.Parent.Palette)

local Roof = {}
local V3 = Vector3.new

local function ringPoint(r, edge, s)
	local u = s * s
	local f = (r.flare or 0) * u
	local y = r.y + (r.lift or 0) * u
	local sx = s >= 0 and 1 or -1
	if edge == "front" then
		return V3(s * r.ax + sx * f, y, -(r.az + f))
	elseif edge == "back" then
		return V3(s * r.ax + sx * f, y, r.az + f)
	elseif edge == "left" then
		return V3(-(r.ax + f), y, s * r.az + sx * f)
	else
		return V3(r.ax + f, y, s * r.az + sx * f)
	end
end

local EDGES = { "front", "back", "left", "right" }

-- rings: 위→아래 순서의 링 목록. 각 링 {ax, az, y, lift, flare}
function Roof.mesh(parent, cf, rings, o)
	local tile = o.tileColor or Palette.roofTile
	local gableColor = o.gableColor or Palette.plaster
	local mat = o.material or Enum.Material.Slate
	local thick = o.thickness or 0.6
	local nLong = o.segments or 4
	local nShort = o.sideSegments or math.max(1, math.floor(nLong / 2))

	for band = 1, #rings - 1 do
		local A, B = rings[band], rings[band + 1]
		for _, edge in EDGES do
			local n = (edge == "front" or edge == "back") and nLong or nShort
			for i = 0, n - 1 do
				local s0 = -1 + 2 * i / n
				local s1 = -1 + 2 * (i + 1) / n
				local a0, a1 = ringPoint(A, edge, s0), ringPoint(A, edge, s1)
				local b0, b1 = ringPoint(B, edge, s0), ringPoint(B, edge, s1)
				-- 수직면(합각·박공)은 벽 색으로
				local nrm = (a1 - a0):Cross(b0 - a0)
				if nrm.Magnitude < 1e-4 then
					nrm = (b1 - a0):Cross(b0 - a0)
				end
				local vertical = nrm.Magnitude > 1e-4 and math.abs(nrm.Unit.Y) < 0.2
				local color = vertical and gableColor or tile
				local m = vertical and Enum.Material.SmoothPlastic or mat
				Builder.tri(parent, cf * a0, cf * a1, cf * b1, color, m, thick)
				Builder.tri(parent, cf * a0, cf * b1, cf * b0, color, m, thick)
			end
		end
	end

	-- 기와골 (수키와 줄) + 막새 + 서까래 끝. o.tiles = 기와골 간격
	if o.tiles then
		Roof.tileRows(parent, cf, rings, o)
	end

	-- 추녀마루 / 내림마루
	local ridgeColor = o.ridgeColor or Palette.roofTileDark
	local rw = o.ridgeWidth or 0.9
	for band = 1, #rings - 1 do
		local A, B = rings[band], rings[band + 1]
		for _, sx in { -1, 1 } do
			for _, edge in { "front", "back" } do
				local pa = ringPoint(A, edge, sx) + V3(0, rw * 0.4, 0)
				local pb = ringPoint(B, edge, sx) + V3(0, rw * 0.4, 0)
				Builder.beam(parent, cf * pa, cf * pb, rw, rw, ridgeColor, Enum.Material.SmoothPlastic)
				-- 잡상 (궁궐 지붕 추녀마루 위 작은 토우)
				if o.japsang and band == #rings - 1 then
					for k = 1, o.japsang do
						local t = 0.35 + 0.45 * (k / (o.japsang + 1))
						local p = pa:Lerp(pb, t) + V3(0, rw * 0.8, 0)
						Builder.box(parent, V3(0.7, 1.1, 0.7), cf * CFrame.new(p), Palette.roofTileDark)
					end
				end
			end
		end
	end
end

--[[
	tileRows: 경사면마다 위에서 아래로 내려오는 수키와 줄, 처마 끝 막새, 처마 밑 서까래 끝을 단다.
	수직면(합각·박공)은 건너뛴다. 줄은 링 사이 띠마다 한 토막씩이라 곡선 처마를 따라 휜다.
]]
function Roof.tileRows(parent, cf, rings, o)
	local sp = o.tiles
	local rowColor = o.rowColor or Palette.roofTileDark
	local lift = V3(0, (o.thickness or 0.6) / 2 + 0.28, 0)
	local last = rings[#rings]
	local rafterColor = o.rafterColor or Palette.woodDark
	for _, edge in EDGES do
		local long = edge == "front" or edge == "back"
		local width = long and last.ax * 2 or last.az * 2
		local n = math.max(2, math.floor(width / sp + 0.5))
		for i = 1, n - 1 do
			local s = -1 + 2 * i / n
			for band = 1, #rings - 1 do
				local pa, pb = ringPoint(rings[band], edge, s), ringPoint(rings[band + 1], edge, s)
				local seg = pb - pa
				local outward = long and math.abs(seg.Z) or math.abs(seg.X)
				if outward > 0.3 then
					Builder.rod(parent, cf * (pa + lift), cf * (pb + lift), 0.62, rowColor, Enum.Material.Slate)
				end
			end
			-- 막새 (줄 끝 둥근 마구리) + 서까래 끝
			local pb = ringPoint(last, edge, s)
			local pa = ringPoint(rings[#rings - 1], edge, s)
			local out = V3(pb.X - pa.X, 0, pb.Z - pa.Z)
			if o.eaveEnds ~= false and out.Magnitude > 0.3 then
				out = out.Unit
				Builder.rod(parent, cf * (pb + lift), cf * (pb + lift + out * 0.25), 0.9, rowColor, Enum.Material.Slate)
				if o.rafters ~= false then
					local r0 = pb - out * 1.6 - V3(0, 0.75, 0)
					Builder.rod(parent, cf * r0, cf * (r0 + out * 1.3 - V3(0, 0.25, 0)), 0.55, rafterColor, Enum.Material.Wood)
				end
			end
		end
	end
end

-- 표준 지붕. cf = 지붕 바닥(처마 기준선) 중심, LookVector = 건물 정면
function Roof.build(parent, cf, W, D, o)
	o = o or {}
	local style = o.style or "hipgable"
	local over = o.overhang or math.max(3, D * 0.22)
	local ex, ez = W / 2 + over, D / 2 + over
	local H = o.height or (D * 0.34 + over * 0.3)
	local lift = o.lift or H * 0.18
	local flare = o.flare or over * 0.3
	local rings

	if style == "gable" then
		rings = {
			{ ax = ex, az = 0, y = H },
			{ ax = ex, az = ez * 0.55, y = H * 0.36, lift = lift * 0.2 },
			{ ax = ex, az = ez, y = 0, lift = lift * 0.5 },
		}
	elseif style == "hip" then
		local rx = math.max(ex - ez * 1.05, ex * 0.2)
		rings = {
			{ ax = rx, az = 0, y = H },
			{ ax = rx + (ex - rx) * 0.55, az = ez * 0.55, y = H * 0.34, lift = lift * 0.3, flare = flare * 0.3 },
			{ ax = ex, az = ez, y = 0, lift = lift, flare = flare },
		}
	else
		local rx = math.max(ex - ez * 1.1, ex * 0.38)
		local gz = ez * 0.42
		rings = {
			{ ax = rx, az = 0, y = H },
			{ ax = rx, az = gz, y = H * 0.46 },
			{ ax = ex, az = ez, y = 0, lift = lift, flare = flare },
		}
	end

	local model = parent
	Roof.mesh(model, cf, rings, o)

	-- 용마루
	local ridgeColor = o.ridgeColor or Palette.roofTileDark
	local top = rings[1]
	local ridgeLen = top.ax * 2 + 1.2
	Builder.box(model, V3(ridgeLen, 1.5, 1.6), cf * CFrame.new(0, H + 0.6, 0), ridgeColor)
	-- 취두 (용마루 양 끝 장식)
	if o.ornaments ~= false then
		for _, sx in { -1, 1 } do
			Builder.box(model, V3(1.6, 2.6, 2.0), cf * CFrame.new(sx * (top.ax + 0.6), H + 1.4, 0), Palette.roofTileDark)
		end
	end
	-- 처마 밑 (서까래·단청 면)
	if o.soffit ~= false then
		Builder.box(
			model,
			V3(ex * 2 - 0.8, 0.5, ez * 2 - 0.8),
			cf * CFrame.new(0, -0.45, 0),
			o.soffitColor or Palette.dancheongGreen,
			Enum.Material.SmoothPlastic,
			{ CastShadow = false }
		)
	end
	return H
end

-- 중층 건물 아래층 지붕 (가운데가 뚫린 테두리 지붕)
function Roof.skirt(parent, cf, innerW, innerD, W, D, o)
	o = o or {}
	local over = o.overhang or 5
	local ex, ez = W / 2 + over, D / 2 + over
	local h = o.height or 6
	local lift = o.lift or h * 0.25
	local rings = {
		{ ax = innerW / 2, az = innerD / 2, y = h },
		{ ax = ex, az = ez, y = 0, lift = lift, flare = o.flare or over * 0.3 },
	}
	Roof.mesh(parent, cf, rings, o)
	if o.soffit ~= false then
		Builder.box(
			parent,
			V3(ex * 2 - 0.8, 0.5, ez * 2 - 0.8),
			cf * CFrame.new(0, -0.45, 0),
			o.soffitColor or Palette.dancheongGreen,
			Enum.Material.SmoothPlastic,
			{ CastShadow = false }
		)
	end
	return h
end

-- 담장·회랑 위 간단한 맞배 기와 (사각 부재 두 장)
function Roof.cap(parent, p1, p2, width, rise, color)
	local d = p2 - p1
	local len = d.Magnitude
	if len < 0.1 then
		return
	end
	local cf = Builder.lookAlong((p1 + p2) / 2, d)
	local half = width / 2
	local slope = math.atan2(rise, half)
	local slant = math.sqrt(half * half + rise * rise)
	color = color or Palette.roofTile
	for _, side in { -1, 1 } do
		local local_ = CFrame.new(side * half / 2, rise / 2, 0) * CFrame.Angles(0, 0, -side * slope)
		Builder.box(parent, V3(slant + 0.4, 0.5, len + 0.4), cf * local_, color, Enum.Material.Slate)
	end
	Builder.box(parent, V3(0.8, 0.8, len + 0.6), cf * CFrame.new(0, rise + 0.1, 0), Palette.roofTileDark)
end

return Roof
