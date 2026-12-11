--[[
	Builder: 파트 생성 도우미
	맵의 모든 지오메트리는 Roblox 기본 파트(Part / WedgePart)로만 만든다.
	외부 메시·텍스처·지도 데이터는 전혀 쓰지 않는다.
]]

local Builder = {}

Builder.stats = { parts = 0 }

local SMOOTH = Enum.SurfaceType.Smooth
local DEFAULT_MATERIAL = Enum.Material.SmoothPlastic
local V3 = Vector3.new
local UP = V3(0, 1, 0)

local function applyProps(inst, props)
	if props then
		for key, value in props do
			inst[key] = value
		end
	end
end

function Builder.model(parent, name)
	local m = Instance.new("Model")
	m.Name = name or "Model"
	m.Parent = parent
	return m
end

-- 멀리서도 보여야 하는 큰 건물: StreamingEnabled 에서 스트리밍 반경 밖이면 SLIM 저해상도 모형으로 그린다.
-- 게시된 플레이스에서만 동작하고, 스크립트 권한에 따라 막힐 수 있어 pcall 로 감싼다.
function Builder.farLOD(model)
	pcall(function()
		model.LevelOfDetail = Enum.ModelLevelOfDetail.SLIM
	end)
	return model
end

function Builder.folder(parent, name)
	local f = Instance.new("Folder")
	f.Name = name or "Folder"
	f.Parent = parent
	return f
end

function Builder.make(className, parent, size, cf, color, material, props)
	local p = Instance.new(className)
	p.Anchored = true
	p.TopSurface = SMOOTH
	p.BottomSurface = SMOOTH
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or DEFAULT_MATERIAL
	-- 작은 장식은 그림자를 끄면 성능이 좋아진다
	if size.X * size.Y * size.Z < 6 then
		p.CastShadow = false
	end
	applyProps(p, props)
	p.Parent = parent
	Builder.stats.parts += 1
	return p
end

-- 오른쪽(X), 위(Y), 뒤(Z) 축으로 CFrame 만들기 (Studio/Lune 공통)
function Builder.fromMatrix(pos, rx, ry, rz)
	return CFrame.new(pos.X, pos.Y, pos.Z, rx.X, ry.X, rz.X, rx.Y, ry.Y, rz.Y, rx.Z, ry.Z, rz.Z)
end

-- pos 에서 dir 방향을 바라보는 CFrame (LookVector = dir)
function Builder.lookAlong(pos, dir, upHint)
	local back = -dir.Unit
	upHint = upHint or UP
	if math.abs(back:Dot(upHint)) > 0.999 then
		upHint = V3(1, 0, 0)
	end
	local right = upHint:Cross(back).Unit
	local up = back:Cross(right)
	return Builder.fromMatrix(pos, right, up, back)
end

-- 수평 방향을 바라보는 CFrame. dir 은 Vector3 (y 무시)
function Builder.facing(pos, dir)
	return Builder.lookAlong(pos, V3(dir.X, 0, dir.Z))
end

function Builder.yaw(x, y, z, angle)
	return CFrame.new(x, y, z) * CFrame.Angles(0, angle or 0, 0)
end

------------------------------------------------------------------------
-- 기본 도형
------------------------------------------------------------------------

function Builder.box(parent, size, cf, color, material, props)
	return Builder.make("Part", parent, size, cf, color, material, props)
end

-- cf 기준 로컬 좌표에 상자 배치
function Builder.lbox(parent, cf, pos, size, color, material, props)
	return Builder.make("Part", parent, size, cf * CFrame.new(pos), color, material, props)
end

-- 작은 장식 부재 (창틀, 문살, 줄눈, 기와골 같은 세부): 충돌·터치·그림자를 꺼서 물리와 그림자 비용을 줄인다
Builder.DETAIL = { CanCollide = false, CanTouch = false, CastShadow = false }

function Builder.detail(parent, cf, pos, size, color, material)
	return Builder.make("Part", parent, size, cf * CFrame.new(pos), color, material, Builder.DETAIL)
end

-- 두 점을 잇는 가는 원기둥 장식 (기와골, 난간살, 배관)
function Builder.rod(parent, p1, p2, diameter, color, material)
	local d = p2 - p1
	local len = d.Magnitude
	if len < 0.02 then
		return nil
	end
	local cf = Builder.lookAlong((p1 + p2) / 2, d) * CFrame.Angles(0, math.pi / 2, 0)
	local p = Builder.make("Part", parent, V3(len, diameter, diameter), cf, color, material, Builder.DETAIL)
	p.Shape = Enum.PartType.Cylinder
	return p
end

function Builder.wedge(parent, size, cf, color, material, props)
	return Builder.make("WedgePart", parent, size, cf, color, material, props)
end

-- 원기둥 (cf 의 X축이 원기둥 축)
function Builder.cyl(parent, length, diameter, cf, color, material, props)
	local p = Builder.make("Part", parent, V3(length, diameter, diameter), cf, color, material, props)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- 세로 원기둥. cf 는 원기둥 중심
function Builder.cylY(parent, height, diameter, cf, color, material, props)
	return Builder.cyl(parent, height, diameter, cf * CFrame.Angles(0, 0, math.pi / 2), color, material, props)
end

function Builder.ball(parent, diameter, pos, color, material, props)
	local p = Builder.make("Part", parent, V3(diameter, diameter, diameter), CFrame.new(pos), color, material, props)
	p.Shape = Enum.PartType.Ball
	return p
end

-- 두 점을 잇는 각재 (전선, 사선 부재, 케이블 등)
function Builder.beam(parent, p1, p2, w, h, color, material, props)
	local d = p2 - p1
	local len = d.Magnitude
	if len < 0.02 then
		return nil
	end
	local cf = Builder.lookAlong((p1 + p2) / 2, d)
	return Builder.make("Part", parent, V3(w, h or w, len), cf, color, material, props)
end

-- 임의 삼각형 = 직각 쐐기 2개 (Roblox 에서 널리 쓰이는 방식)
-- sink 가 참이면 두께만큼 아래로 내려 윗면이 정확히 삼각형 평면에 오게 한다 (지형용)
function Builder.tri(parent, a, b, c, color, material, thickness, sink, props)
	thickness = thickness or 0.4
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if abd > acd and abd > bcd then
		c, a = a, c
	elseif acd > bcd and acd > abd then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local cross = ac:Cross(ab)
	if cross.Magnitude < 1e-5 or bc.Magnitude < 1e-4 then
		return
	end
	local right = cross.Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local height = math.abs(ab:Dot(up))
	if height < 0.02 then
		return
	end
	local shift = V3(0, 0, 0)
	if sink then
		local n = right.Y > 0 and -right or right
		shift = n * (thickness / 2)
	end
	local d1 = math.abs(ab:Dot(back))
	local d2 = math.abs(ac:Dot(back))
	if d1 > 0.02 then
		Builder.make(
			"WedgePart",
			parent,
			V3(thickness, height, d1),
			Builder.fromMatrix((a + b) / 2 + shift, right, up, back),
			color,
			material,
			props
		)
	end
	if d2 > 0.02 then
		Builder.make(
			"WedgePart",
			parent,
			V3(thickness, height, d2),
			Builder.fromMatrix((a + c) / 2 + shift, -right, up, -back),
			color,
			material,
			props
		)
	end
end

function Builder.quad(parent, a, b, c, d, color, material, thickness, sink, props)
	Builder.tri(parent, a, b, c, color, material, thickness, sink, props)
	Builder.tri(parent, a, c, d, color, material, thickness, sink, props)
end

-- 바닥 위 직사각형 판 (x0..x1, z0..z1, 윗면 높이 top)
function Builder.slab(parent, x0, x1, z0, z1, top, thickness, color, material, props)
	thickness = thickness or 1
	local sx, sz = math.abs(x1 - x0), math.abs(z1 - z0)
	if sx < 0.05 or sz < 0.05 then
		return nil
	end
	return Builder.make(
		"Part",
		parent,
		V3(sx, thickness, sz),
		CFrame.new((x0 + x1) / 2, top - thickness / 2, (z0 + z1) / 2),
		color,
		material,
		props
	)
end

-- 큰 판을 최대 크기(2048) 이하 조각으로 나눠 깐다
function Builder.bigSlab(parent, x0, x1, z0, z1, top, thickness, color, material, props)
	local maxSize = 2000
	local nx = math.max(1, math.ceil((x1 - x0) / maxSize))
	local nz = math.max(1, math.ceil((z1 - z0) / maxSize))
	local dx, dz = (x1 - x0) / nx, (z1 - z0) / nz
	for i = 0, nx - 1 do
		for j = 0, nz - 1 do
			Builder.slab(parent, x0 + dx * i, x0 + dx * (i + 1), z0 + dz * j, z0 + dz * (j + 1), top, thickness, color, material, props)
		end
	end
end

-- 사각형 목록에서 구멍(사각형)들을 뺀 나머지 사각형 목록
local function subtractRect(r, h)
	if h.x1 <= r.x0 or h.x0 >= r.x1 or h.z1 <= r.z0 or h.z0 >= r.z1 then
		return { r }
	end
	local out = {}
	if h.z0 > r.z0 then
		table.insert(out, { x0 = r.x0, x1 = r.x1, z0 = r.z0, z1 = h.z0 })
	end
	if h.z1 < r.z1 then
		table.insert(out, { x0 = r.x0, x1 = r.x1, z0 = h.z1, z1 = r.z1 })
	end
	local z0, z1 = math.max(r.z0, h.z0), math.min(r.z1, h.z1)
	if h.x0 > r.x0 then
		table.insert(out, { x0 = r.x0, x1 = h.x0, z0 = z0, z1 = z1 })
	end
	if h.x1 < r.x1 then
		table.insert(out, { x0 = h.x1, x1 = r.x1, z0 = z0, z1 = z1 })
	end
	return out
end

function Builder.rectsMinus(rects, holes)
	for _, h in holes or {} do
		local nextRects = {}
		for _, r in rects do
			for _, q in subtractRect(r, h) do
				table.insert(nextRects, q)
			end
		end
		rects = nextRects
	end
	return rects
end

-- 구멍을 피해 큰 판 깔기
function Builder.slabHoles(parent, rect, holes, top, thickness, color, material, props)
	for _, r in Builder.rectsMinus({ rect }, holes) do
		Builder.bigSlab(parent, r.x0, r.x1, r.z0, r.z1, top, thickness, color, material, props)
	end
end

return Builder
