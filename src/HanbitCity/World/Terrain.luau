--[[
	Terrain: 지면, 산(삼각형 메시), 한강·바다, 제방, 맵 경계
	산은 높이 함수 Terrain.height(x, z) 하나로 정의해서
	메시·나무 배치·성벽·건물 높이가 모두 같은 지형을 따라가게 했다.
]]

local Core = script.Parent.Parent.Core
local Builder = require(Core.Builder)
local Palette = require(Core.Palette)
local Layout = require(script.Parent.Layout)

local Terrain = {}
local V3 = Vector3.new
local Mat = Enum.Material
local Y = Layout.Y

local function smooth(t)
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
local function ss(e0, e1, x)
	return smooth((x - e0) / (e1 - e0))
end
local function bump(x, cx, w)
	local d = (x - cx) / w
	return math.exp(-d * d)
end

local function north(x, z)
	if z > -955 then
		return 0
	end
	local base = ss(-955, -1140, z) * (1 - 0.35 * ss(-1230, -1350, z))
	local coast = ss(1180, 1050, x)
	local ridge = 120 + 40 * math.noise(x / 240, 0.37) + 110 * bump(x, 0, 260) + 70 * bump(x, -700, 220) + 90 * bump(x, 760, 260)
	local detail = math.noise(x / 70, z / 70, 1.7) * 14
	return base * coast * (ridge + detail)
end

local function south(x, z)
	if z < 1188 then
		return 0
	end
	local base = ss(1188, 1370, z)
	local coast = ss(1180, 1050, x)
	local ridge = 110 + 40 * math.noise(x / 220, 2.11) + 100 * bump(x, -1000, 240) + 120 * bump(x, -200, 300) + 60 * bump(x, 500, 250)
	local detail = math.noise(x / 70, z / 70, 5.3) * 14
	return base * coast * (ridge + detail)
end

local function west(x, z)
	if x > -1252 then
		return 0
	end
	local base = ss(-1254, -1430, x)
	return base * (50 + 30 * math.noise(z / 200, 4.2) + math.noise(x / 60, z / 60, 7.7) * 8)
end

local function namsan(x, z)
	local N = Layout.namsan
	if x < N.x0 or x > N.x1 or z < N.z0 or z > N.z1 then
		return 0
	end
	local edge = math.min(x - N.x0, N.x1 - x, z - N.z0, N.z1 - z)
	local fade = ss(0, 80, edge)
	local dx, dz = (x - N.peakX) / 185, (z - N.peakZ) / 150
	local r2 = dx * dx + dz * dz
	local h = N.h * math.exp(-r2)
	if r2 < 0.035 then
		h = N.h * math.exp(-0.035) -- 정상부 평탄지 (타워 자리)
	end
	h += math.noise(x / 55, z / 55, 3.3) * 7 * math.min(1, r2 * 4)
	return math.max(0, h * fade)
end

local function gamcheon(x, z)
	local G = Layout.gamcheon
	if x < G.x0 or x > G.x1 or z < G.z0 or z > G.z1 then
		return 0
	end
	local fadeZ = ss(G.z0, G.z0 + 70, z) * ss(G.z1, G.z1 - 70, z)
	-- 서쪽에서 전망대(viewX)까지 오르고, 해안도로 쪽으로 다시 낮아진다
	local rise = ss(G.x0, G.viewX, x)
	local drop = 1 - 0.75 * ss(G.viewX, G.x1, x)
	return (G.h * rise * drop + math.noise(x / 50, z / 50, 9.1) * 5 * rise) * fadeZ
end

function Terrain.height(x, z)
	return math.max(north(x, z), south(x, z), west(x, z), namsan(x, z), gamcheon(x, z))
end

-- 지형 위 실제 지면 높이 (평지는 0)
function Terrain.surface(x, z)
	local h = Terrain.height(x, z)
	return h > 0.8 and h or 0
end

local function triColor(h, ny, n)
	local slope = 1 - ny
	if slope > 0.58 then
		return Palette.rock:Lerp(Palette.fieldStone, n), Mat.Rock
	elseif h > 150 then
		return Palette.forestDark:Lerp(Palette.forest, n), Mat.Grass
	elseif h > 45 then
		return Palette.forest:Lerp(Palette.grassDark, n * 0.6), Mat.Grass
	else
		return Palette.grassDark:Lerp(Palette.grass, n), Mat.Grass
	end
end

-- 산 메시 목록 { x0, x1, z0, z1, 격자 크기 } (나무 배치도 같은 목록으로 실제 메시 높이를 계산한다)
function Terrain.meshes()
	local M = Layout.map
	local N = Layout.namsan
	local G = Layout.gamcheon
	return {
		{ M.x0, Layout.seaX, M.z0, -955, 40 },
		{ M.x0, Layout.seaX, 1188, M.z1, 40 },
		{ M.x0, -1252, -955, 1188, 44 },
		{ N.x0, N.x1, N.z0, N.z1, 26 },
		{ G.x0, G.x1, G.z0, G.z1, 22 },
	}
end

local function grid(x0, x1, z0, z1, cell)
	local nx = math.max(1, math.ceil((x1 - x0) / cell))
	local nz = math.max(1, math.ceil((z1 - z0) / cell))
	return nx, nz, (x1 - x0) / nx, (z1 - z0) / nz
end

local function vertexH(x, z)
	local h = Terrain.height(x, z)
	return h < 0.8 and -0.9 or h
end

-- 삼각형 메시 표면의 실제 높이 (나무가 뜨거나 묻히지 않게)
function Terrain.meshHeight(x, z, list)
	for _, m in list or Terrain.meshes() do
		local x0, x1, z0, z1 = m[1], m[2], m[3], m[4]
		if x >= x0 and x <= x1 and z >= z0 and z <= z1 then
			local nx, nz, dx, dz = grid(x0, x1, z0, z1, m[5])
			local fi, fj = (x - x0) / dx, (z - z0) / dz
			local i, j = math.clamp(math.floor(fi), 0, nx - 1), math.clamp(math.floor(fj), 0, nz - 1)
			local u, v = fi - i, fj - j
			local h00, h10 = vertexH(x0 + i * dx, z0 + j * dz), vertexH(x0 + (i + 1) * dx, z0 + j * dz)
			local h01, h11 = vertexH(x0 + i * dx, z0 + (j + 1) * dz), vertexH(x0 + (i + 1) * dx, z0 + (j + 1) * dz)
			if (i + j) % 2 == 0 then
				if u >= v then
					return h00 + (h10 - h00) * u + (h11 - h10) * v
				end
				return h00 + (h11 - h01) * u + (h01 - h00) * v
			end
			if u + v <= 1 then
				return h00 + (h10 - h00) * u + (h01 - h00) * v
			end
			return h11 + (h01 - h11) * (1 - u) + (h10 - h11) * (1 - v)
		end
	end
	return Terrain.surface(x, z)
end

-- 사각 영역을 삼각형 메시로 덮는다
function Terrain.mesh(parent, x0, x1, z0, z1, cell)
	local nx, nz, dx, dz = grid(x0, x1, z0, z1, cell)
	local hs = {}
	for i = 0, nx do
		hs[i] = {}
		for j = 0, nz do
			hs[i][j] = Terrain.height(x0 + i * dx, z0 + j * dz)
		end
	end
	local function pt(i, j)
		local h = hs[i][j]
		return V3(x0 + i * dx, h < 0.8 and -0.9 or h, z0 + j * dz)
	end
	for i = 0, nx - 1 do
		for j = 0, nz - 1 do
			local hmax = math.max(hs[i][j], hs[i + 1][j], hs[i][j + 1], hs[i + 1][j + 1])
			if hmax > 0.8 then
				local a, b, c, d = pt(i, j), pt(i + 1, j), pt(i + 1, j + 1), pt(i, j + 1)
				local tris = ((i + j) % 2 == 0) and { { a, b, c }, { a, c, d } } or { { a, b, d }, { b, c, d } }
				for _, t in tris do
					local p, q, r = t[1], t[2], t[3]
					local nrm = (q - p):Cross(r - p)
					if nrm.Magnitude > 1e-4 then
						local ny = math.abs(nrm.Unit.Y)
						local mean = (p.Y + q.Y + r.Y) / 3
						local n = (math.noise((p.X + q.X) * 0.013, (p.Z + r.Z) * 0.013, 0.5) + 0.5)
						local color, mat = triColor(mean, ny, math.clamp(n, 0, 1))
						Builder.tri(parent, p, q, r, color, mat, 2.4, true)
					end
				end
			end
		end
	end
end

-- 감천마을 언덕 동쪽 끝 옹벽 (해안도로 쪽 절벽)
local function retainingWall(parent)
	local G = Layout.gamcheon
	local x = G.x1
	local step = 20
	for z = G.z0, G.z1 - step, step do
		local h0, h1 = Terrain.height(x - 0.5, z), Terrain.height(x - 0.5, z + step)
		local h = math.max(h0, h1)
		if h > 1 then
			Builder.box(parent, V3(3, h + 2, step + 0.2), CFrame.new(x + 1.5, h / 2 - 1, z + step / 2), Palette.concrete, Mat.Concrete)
		end
	end
end

local function water(parent, x0, x1, z0, z1, color)
	Builder.bigSlab(parent, x0, x1, z0, z1, Y.water, 0.6, color, Mat.Glass, {
		Transparency = 0.32,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Name = "Water",
	})
end

local function embankment(parent, x0, x1, z0, z1)
	-- 수직 제방 벽 (윗면 = 지면 + 갓돌)
	local sx, sz = math.max(2, x1 - x0), math.max(2, z1 - z0)
	Builder.box(
		parent,
		V3(sx, Y.walk - Y.riverBed + 0.4, sz),
		CFrame.new((x0 + x1) / 2, (Y.walk + 0.4 + Y.riverBed) / 2, (z0 + z1) / 2),
		Palette.concrete,
		Mat.Concrete
	)
end

function Terrain.build(root)
	local folder = Builder.folder(root, "Terrain")
	local ground = Builder.folder(folder, "Ground")
	local M = Layout.map
	local R, C, I = Layout.river, Layout.channel, Layout.island

	-- 기본 지면 (물 영역 제외)
	local grassProps = { Name = "Ground" }
	local land = {
		{ x0 = M.x0, x1 = Layout.seaX, z0 = M.z0, z1 = R.z0 },
		{ x0 = M.x0, x1 = Layout.seaX, z0 = R.z1, z1 = M.z1 },
		{ x0 = M.x0, x1 = R.x0, z0 = R.z0, z1 = C.z0 },
		{ x0 = M.x0, x1 = R.x0, z0 = C.z1, z1 = R.z1 },
	}
	for _, rect in Builder.rectsMinus(land, Layout.holes) do
		Builder.bigSlab(ground, rect.x0, rect.x1, rect.z0, rect.z1, Y.ground, 24, Palette.grass, Mat.Grass, grassProps)
	end
	Builder.slab(ground, I.x0, I.x1, I.z0, I.z1, Y.ground, 10, Palette.grass, Mat.Grass, grassProps)
	-- 파낸 곳의 바닥
	for _, h in Layout.holes do
		Builder.slab(ground, h.x0, h.x1, h.z0, h.z1, h.floor or -7, 4, Palette.concreteDark, Mat.Concrete)
	end

	-- 강바닥 / 바다 바닥
	local beds = Builder.folder(folder, "Water")
	Builder.bigSlab(beds, R.x0, R.x1, R.z0, R.z1, Y.riverBed, 4, Palette.dirt, Mat.Mud)
	Builder.slab(beds, C.x0, C.x1, C.z0, C.z1, Y.riverBed, 4, Palette.dirt, Mat.Mud)
	Builder.bigSlab(beds, Layout.seaX, M.x1, M.z0, M.z1, Y.seaBed, 4, Color3.fromRGB(150, 140, 110), Mat.Sand)
	water(beds, R.x0, R.x1, R.z0, R.z1, Palette.water)
	water(beds, C.x0, C.x1, C.z0, C.z1, Palette.water)
	water(beds, Layout.seaX, M.x1, M.z0, M.z1, Palette.sea)

	-- 제방
	local banks = Builder.folder(folder, "Embankment")
	embankment(banks, R.x0, R.x1, R.z0, R.z0 + 2)
	embankment(banks, R.x0, R.x1, R.z1 - 2, R.z1)
	embankment(banks, C.x0, C.x1, C.z0, C.z0 + 2)
	embankment(banks, C.x0, C.x1, C.z1 - 2, C.z1)
	embankment(banks, R.x0, R.x0 + 2, R.z0, C.z0)
	embankment(banks, R.x0, R.x0 + 2, C.z1, R.z1)
	embankment(banks, I.x0 - 2, I.x1 + 2, I.z0 - 2, I.z0)
	embankment(banks, I.x0 - 2, I.x1 + 2, I.z1, I.z1 + 2)
	embankment(banks, I.x0 - 2, I.x0, I.z0, I.z1)
	embankment(banks, I.x1, I.x1 + 2, I.z0, I.z1)
	-- 물가로 내려가는 계단 (나들목)
	for _, x in { -820, -420, 240, 620 } do
		for k = 1, 4 do
			local h = Y.riverBed + (Y.walk - Y.riverBed) * (k / 5)
			Builder.box(
				banks,
				V3(16, h - Y.riverBed, 2.4),
				CFrame.new(x, (h + Y.riverBed) / 2, R.z0 + 2 + (5 - k) * 2.4 - 1.2),
				Palette.concrete,
				Mat.Concrete
			)
			Builder.box(
				banks,
				V3(16, h - Y.riverBed, 2.4),
				CFrame.new(x + 60, (h + Y.riverBed) / 2, R.z1 - 2 - (5 - k) * 2.4 + 1.2),
				Palette.concrete,
				Mat.Concrete
			)
		end
	end
	-- 동쪽 해안 방파 벽 (해변 제외)
	Builder.box(
		banks,
		V3(4, Y.walk - Y.seaBed, R.z0 - M.z0 - (Layout.beach.z1 - Layout.beach.z0)),
		CFrame.new(Layout.seaX + 2, (Y.walk + Y.seaBed) / 2, (M.z0 + Layout.beach.z0) / 2),
		Palette.rock,
		Mat.Rock
	)
	Builder.bigSlab(banks, Layout.seaX, Layout.seaX + 4, R.z1, M.z1, Y.walk, Y.walk - Y.seaBed, Palette.concrete, Mat.Concrete)
	-- 해변 모래 경사
	local B = Layout.beach
	Builder.slab(banks, B.x0, B.x1, B.z0, B.z1, 0.4, 1, Palette.sand, Mat.Sand)
	Builder.wedge(
		banks,
		V3(B.z1 - B.z0, 14.4, 90),
		Builder.facing(V3(Layout.seaX + 45, Y.seaBed + 7.2, (B.z0 + B.z1) / 2), V3(1, 0, 0)),
		Palette.sand,
		Mat.Sand
	)

	-- 산과 언덕
	local hills = Builder.folder(folder, "Mountains")
	for _, m in Terrain.meshes() do
		Terrain.mesh(hills, m[1], m[2], m[3], m[4], m[5])
	end
	retainingWall(hills)

	-- 보이지 않는 맵 경계
	local P = Layout.play
	local bounds = Builder.folder(folder, "Boundary")
	local bprops = { Transparency = 1, CanCollide = true, CastShadow = false, CanQuery = false, Name = "Boundary" }
	local bh = 600
	local function wallX(x)
		local half = (P.z1 - P.z0) / 2
		for k = 0, 1 do
			local zc = P.z0 + half * (k + 0.5)
			Builder.box(bounds, V3(4, bh, half), CFrame.new(x, bh / 2 - 20, zc), Palette.white, nil, bprops)
		end
	end
	local function wallZ(z)
		local half = (P.x1 - P.x0) / 2
		for k = 0, 1 do
			local xc = P.x0 + half * (k + 0.5)
			Builder.box(bounds, V3(half, bh, 4), CFrame.new(xc, bh / 2 - 20, z), Palette.white, nil, bprops)
		end
	end
	wallX(P.x0)
	wallX(P.x1)
	wallZ(P.z0)
	wallZ(P.z1)
	return folder
end

return Terrain
