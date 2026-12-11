--[[
	Hanok: 전통 목조 건축 키트
	  hall      궁궐 전각·문루·누각·살림채 공용 (기단, 기둥, 창방, 공포, 창호, 지붕)
	  house     북촌형 한옥 살림집 (담장 + 대문 + ㄱ자 안채/사랑채 + 장독대)
	  damjang   기와 얹은 담장
	  corridor  궁궐 회랑(행각)
]]

local Core = script.Parent.Parent.Core
local Builder = require(Core.Builder)
local Palette = require(Core.Palette)
local Roof = require(Core.Roof)
local Text = require(Core.Text)

local Hanok = {}
local V3 = Vector3.new
local Mat = Enum.Material

-- 한 층 (기둥 + 창방 + 공포 + 벽/창호). 지붕 받침 높이(로컬 y)를 돌려준다
local function story(model, cf, s)
	local W, D = s.bays * s.bay, s.dBays * s.dBay
	local y0, colH, colD = s.baseY, s.colH, s.colD
	local palace = s.palace
	local colColor = s.columnColor or (palace and Palette.pillarRed or Palette.wood)
	local beamColor = palace and Palette.dancheongGreen or Palette.woodDark

	-- 기둥 위치 (둘레)
	local cols = {}
	for i = 0, s.bays do
		for j = 0, s.dBays do
			if i == 0 or i == s.bays or j == 0 or j == s.dBays then
				table.insert(cols, V3(-W / 2 + i * s.bay, 0, -D / 2 + j * s.dBay))
			end
		end
	end
	for _, c in cols do
		if s.square then
			Builder.lbox(model, cf, V3(c.X, y0 + colH / 2, c.Z), V3(colD, colH, colD), colColor, Mat.Wood)
		else
			Builder.cylY(model, colH, colD, cf * CFrame.new(c.X, y0 + colH / 2, c.Z), colColor, Mat.Wood)
		end
		if s.baseStones then
			Builder.lbox(model, cf, V3(c.X, y0 + 0.3, c.Z), V3(colD * 1.5, 0.6, colD * 1.5), Palette.granite, Mat.Granite)
		end
	end

	-- 창방 / 평방
	local bt = colD * 0.95
	local by = y0 + colH - 0.7
	for _, z in { -D / 2, D / 2 } do
		Builder.lbox(model, cf, V3(0, by, z), V3(W + colD, 1.4, bt), beamColor, Mat.Wood)
	end
	for _, x in { -W / 2, W / 2 } do
		Builder.lbox(model, cf, V3(x, by, 0), V3(bt, 1.4, D + colD), beamColor, Mat.Wood)
	end
	local topY = y0 + colH
	if palace then
		-- 평방 + 단청 띠
		for _, z in { -D / 2, D / 2 } do
			Builder.lbox(model, cf, V3(0, topY + 0.5, z), V3(W + colD + 0.6, 1.0, bt + 0.4), Palette.dancheongGreen)
			Builder.lbox(
				model,
				cf,
				V3(0, by - 0.1, z + (z < 0 and -bt / 2 - 0.06 or bt / 2 + 0.06)),
				V3(W - colD, 0.35, 0.1),
				Palette.dancheongBlue
			)
		end
		for _, x in { -W / 2, W / 2 } do
			Builder.lbox(model, cf, V3(x, topY + 0.5, 0), V3(bt + 0.4, 1.0, D + colD + 0.6), Palette.dancheongGreen)
		end
		topY += 1.0
		-- 다포 공포 (기둥 위 + 칸 사이)
		local step = s.bay / 2
		local function bracket(x, z, outward)
			Builder.lbox(model, cf, V3(x, topY + 0.6, z), V3(1.6, 1.2, 1.6), Palette.dancheongGreen)
			Builder.lbox(
				model,
				cf,
				V3(x, topY + 1.5, z) + outward * 0.6,
				V3(1.2, 0.7, 1.2) + V3(math.abs(outward.X), 0, math.abs(outward.Z)) * 1.4,
				Palette.dancheongRed
			)
		end
		local nx = math.floor(W / step + 0.5)
		for i = 0, nx do
			local x = -W / 2 + i * (W / nx)
			bracket(x, -D / 2, V3(0, 0, -1))
			bracket(x, D / 2, V3(0, 0, 1))
		end
		local nz = math.max(1, math.floor(D / step + 0.5))
		for j = 1, nz - 1 do
			local z = -D / 2 + j * (D / nz)
			bracket(-W / 2, z, V3(-1, 0, 0))
			bracket(W / 2, z, V3(1, 0, 0))
		end
		topY += 2.0
	else
		topY += 0.4
	end

	-- 벽과 창호
	if s.lite and s.walls ~= "open" then
		-- 가벼운 살림집용: 면마다 한 장씩 (파트 수 절약)
		local panelH = colH - 1.6
		local py = y0 + panelH / 2 + 0.1
		Builder.lbox(model, cf, V3(0, py, -D / 2), V3(W - colD, panelH, 0.5), Palette.hanji, Mat.SmoothPlastic)
		for i = 0, s.bays - 1 do
			Builder.lbox(model, cf, V3(-W / 2 + (i + 0.5) * s.bay, py, -D / 2 - 0.3), V3(0.35, panelH, 0.2), Palette.wood, Mat.Wood)
		end
		Builder.lbox(model, cf, V3(0, y0 + panelH * 0.32, -D / 2 - 0.3), V3(W - colD, 0.35, 0.2), Palette.wood, Mat.Wood)
		Builder.lbox(model, cf, V3(0, py, D / 2), V3(W - colD, panelH, 0.5), Palette.plaster, Mat.Plaster)
		Builder.lbox(model, cf, V3(-W / 2, py, 0), V3(0.5, panelH, D - colD), Palette.plaster, Mat.Plaster)
		Builder.lbox(model, cf, V3(W / 2, py, 0), V3(0.5, panelH, D - colD), Palette.plaster, Mat.Plaster)
	elseif s.walls ~= "open" then
		local panelH = colH - 1.6
		local py = y0 + panelH / 2 + 0.1
		local function panel(x, z, len, alongX, front)
			local size = alongX and V3(len - colD, panelH, 0.5) or V3(0.5, panelH, len - colD)
			if front and s.walls == "doors" then
				local doorColor = palace and Palette.woodDark or Palette.hanji
				Builder.lbox(model, cf, V3(x, py, z), size, doorColor, palace and Mat.Wood or Mat.SmoothPlastic)
				-- 문살 (세로 두 줄 + 가로 한 줄)
				local stripColor = palace and Palette.dancheongGreen or Palette.wood
				local n = alongX and V3(0, 0, z < 0 and -0.3 or 0.3) or V3(x < 0 and -0.3 or 0.3, 0, 0)
				local w = len - colD
				for _, t in { -1 / 6, 1 / 6 } do
					local off = alongX and V3(t * w, 0, 0) or V3(0, 0, t * w)
					Builder.lbox(
						model,
						cf,
						V3(x, py, z) + off + n,
						alongX and V3(0.35, panelH, 0.2) or V3(0.2, panelH, 0.35),
						stripColor,
						Mat.Wood
					)
				end
				Builder.lbox(
					model,
					cf,
					V3(x, y0 + panelH * 0.32, z) + n,
					alongX and V3(w, 0.35, 0.2) or V3(0.2, 0.35, w),
					stripColor,
					Mat.Wood
				)
			else
				Builder.lbox(model, cf, V3(x, py, z), size, Palette.plaster, Mat.Plaster)
				Builder.lbox(
					model,
					cf,
					V3(x, y0 + 1.2, z),
					size + V3(alongX and 0 or 0.2, -panelH + 2.4, alongX and 0.2 or 0),
					palace and Palette.dancheongGreen or Palette.wood,
					Mat.Wood
				)
			end
		end
		for i = 0, s.bays - 1 do
			local x = -W / 2 + (i + 0.5) * s.bay
			panel(x, -D / 2, s.bay, true, true)
			panel(x, D / 2, s.bay, true, s.backDoors)
		end
		for j = 0, s.dBays - 1 do
			local z = -D / 2 + (j + 0.5) * s.dBay
			panel(-W / 2, z, s.dBay, false, false)
			panel(W / 2, z, s.dBay, false, false)
		end
	end
	return topY
end

--[[
	hall: cf = 기단 바닥 중심, LookVector = 정면
	o.bays, o.depthBays, o.bay, o.depthBay, o.colH, o.colD
	o.platformH, o.platformMargin, o.palace(단청), o.walls("doors"|"closed"|"open")
	o.roofStyle, o.roofHeight, o.overhang, o.twoStory, o.upperColH, o.upperInset
	o.sign (현판 글자), o.signVertical, o.japsang
]]
function Hanok.hall(parent, cf, o)
	o = o or {}
	local model = Builder.model(parent, o.name or "Hall")
	local s = {
		bays = o.bays or 3,
		dBays = o.depthBays or 2,
		bay = o.bay or 12,
		dBay = o.depthBay or o.bay or 12,
		colH = o.colH or 12,
		palace = o.palace,
		walls = o.walls or "doors",
		backDoors = o.backDoors,
		columnColor = o.columnColor,
		square = o.squareColumns,
		baseStones = o.baseStones ~= false and not o.lite,
		lite = o.lite,
	}
	s.colD = o.colD or math.max(1.1, s.bay * 0.11)
	local W, D = s.bays * s.bay, s.dBays * s.dBay
	local pH = o.platformH or 3
	local pm = o.platformMargin or 5

	if pH > 0 then
		Builder.lbox(model, cf, V3(0, pH / 2, 0), V3(W + 2 * pm, pH, D + 2 * pm), o.platformColor or Palette.granite, Mat.Granite)
		-- 정면 계단
		local n = math.max(2, math.ceil(pH / 0.9))
		local tread = 1.3
		local stairW = math.min(W * 0.4, s.bay * 1.2)
		for k = 1, n - 1 do
			local h = pH * k / n
			local z = -(D / 2 + pm) - (n - 1 - k) * tread - tread / 2
			Builder.lbox(model, cf, V3(0, h / 2, z), V3(stairW, h, tread), Palette.graniteDark, Mat.Granite)
		end
	end

	local floorY = pH
	if o.raisedFloor then
		-- 누각처럼 들어 올린 마루
		Builder.lbox(
			model,
			cf,
			V3(0, pH + o.raisedFloor - 0.4, 0),
			V3(W + s.colD * 2, 0.8, D + s.colD * 2),
			Palette.woodLight,
			Mat.WoodPlanks
		)
		if s.walls == "open" then
			-- 난간
			for _, z in { -D / 2 - s.colD, D / 2 + s.colD } do
				Builder.lbox(model, cf, V3(0, pH + o.raisedFloor + 1.4, z), V3(W + s.colD * 2, 0.4, 0.4), Palette.wood, Mat.Wood)
			end
			for _, x in { -W / 2 - s.colD, W / 2 + s.colD } do
				Builder.lbox(model, cf, V3(x, pH + o.raisedFloor + 1.4, 0), V3(0.4, 0.4, D + s.colD * 2), Palette.wood, Mat.Wood)
			end
		end
	end

	s.baseY = floorY
	local roofBase = story(model, cf, s)
	local roofW, roofD = W, D

	local roofOpts = {
		style = o.roofStyle or "hipgable",
		overhang = o.overhang or math.max(3, D * 0.24),
		height = o.roofHeight,
		tileColor = o.tileColor,
		ridgeColor = o.ridgeColor or (s.palace and Palette.ridgeWhite or Palette.roofTileDark),
		soffitColor = s.palace and Palette.dancheongGreen or Palette.woodLight,
		gableColor = s.palace and Color3.fromRGB(118, 54, 42) or Palette.plaster,
		segments = o.roofSegments or (s.palace and 4 or 2),
		japsang = o.japsang,
		thickness = o.roofThickness,
		-- 기와골 간격: 궁궐은 촘촘하게, 살림집은 성기게 (파트 수 절약)
		tiles = o.tiles or (s.palace and 2.8 or (o.lite and 5.5 or 4)),
		eaveEnds = s.palace or not o.lite,
		rafterColor = s.palace and Palette.dancheongGreen or Palette.woodDark,
	}

	if o.twoStory then
		local inset = o.upperInset or s.bay * 0.5
		local skirtH = o.skirtHeight or s.colH * 0.42
		Roof.skirt(model, cf * CFrame.new(0, roofBase, 0), W - 2 * inset, D - 2 * inset, W, D, {
			overhang = o.lowerOverhang or roofOpts.overhang * 0.85,
			height = skirtH,
			ridgeColor = roofOpts.ridgeColor,
			soffitColor = roofOpts.soffitColor,
			segments = roofOpts.segments,
			japsang = o.japsang and math.max(2, o.japsang - 2) or nil,
			tiles = roofOpts.tiles,
			eaveEnds = roofOpts.eaveEnds,
			rafterColor = roofOpts.rafterColor,
		})
		local u = {
			bays = s.bays,
			dBays = s.dBays,
			bay = (W - 2 * inset) / s.bays,
			dBay = (D - 2 * inset) / s.dBays,
			colH = o.upperColH or s.colH * 0.85,
			colD = s.colD * 0.9,
			palace = s.palace,
			walls = o.upperWalls or "closed",
			columnColor = s.columnColor,
			baseStones = false,
			baseY = roofBase + skirtH - 1.0,
		}
		roofBase = story(model, cf, u)
		roofW, roofD = W - 2 * inset, D - 2 * inset
		roofOpts.overhang = o.overhang or math.max(3, roofD * 0.26)
	end

	local roofH = Roof.build(model, cf * CFrame.new(0, roofBase, 0), roofW, roofD, roofOpts)

	if o.sign then
		local boardW = math.min(roofW * 0.32, 14)
		local vertical = o.signVertical
		local size = vertical and V3(3.4, 7.5, 0.4) or V3(boardW, 3.2, 0.4)
		local y = roofBase - (vertical and 3.8 or 1.9)
		local board =
			Text.sign(model, cf * CFrame.new(0, y, -roofD / 2 - s.colD * 0.9), size, vertical and Text.vertical(o.sign) or o.sign, {
				bg = Palette.boardBlack,
				color = Palette.gold,
				ppu = 30,
				scaleX = 0.84,
				scaleY = 0.86,
				maxDistance = 450,
			})
		board.Name = "Hyeonpan"
	end

	return model, roofBase + roofH
end

------------------------------------------------------------------------
-- 담장 (돌 아랫단 + 회벽 + 기와 얹기). p1, p2 는 바닥 위 점
------------------------------------------------------------------------
function Hanok.damjang(parent, p1, p2, o)
	o = o or {}
	local h = o.height or 6
	local t = o.thickness or 1.6
	local d = p2 - p1
	local len = d.Magnitude
	if len < 0.5 then
		return
	end
	local cf = Builder.lookAlong((p1 + p2) / 2, d)
	local stoneH = o.stoneHeight or h * 0.35
	Builder.box(parent, V3(t, stoneH, len), cf * CFrame.new(0, stoneH / 2, 0), o.stoneColor or Palette.fieldStone, Mat.Cobblestone)
	Builder.box(
		parent,
		V3(t * 0.9, h - stoneH, len),
		cf * CFrame.new(0, stoneH + (h - stoneH) / 2, 0),
		o.wallColor or Palette.plaster,
		Mat.Plaster
	)
	if o.cap ~= false then
		Roof.cap(parent, (p1 + V3(0, h, 0)), (p2 + V3(0, h, 0)), t + 2.2, 1.1, o.capColor)
	end
end

------------------------------------------------------------------------
-- 회랑 (궁궐 행각). 바깥쪽 벽 + 안쪽 기둥 열 + 맞배지붕
------------------------------------------------------------------------
function Hanok.corridor(parent, p1, p2, o)
	o = o or {}
	local width = o.width or 12
	local colH = o.colH or 10
	local d = p2 - p1
	local len = d.Magnitude
	local cf = Builder.lookAlong((p1 + p2) / 2, d)
	local outward = o.outward or 1 -- +1 이면 로컬 +X 쪽이 바깥
	-- 바닥 기단
	Builder.box(parent, V3(width + 2, 1.2, len), cf * CFrame.new(0, 0.6, 0), Palette.granite, Mat.Granite)
	-- 기둥: 안쪽 열과 바깥 열
	local n = math.max(1, math.floor(len / 11 + 0.5))
	for i = 0, n do
		local z = -len / 2 + i * (len / n)
		for _, side in { -1, 1 } do
			Builder.cylY(parent, colH, 1.1, cf * CFrame.new(side * width / 2, 1.2 + colH / 2, z), Palette.pillarRed, Mat.Wood)
		end
	end
	-- 바깥 벽
	Builder.box(parent, V3(0.8, colH - 1, len), cf * CFrame.new(outward * width / 2, 1.2 + (colH - 1) / 2, 0), Palette.plaster, Mat.Plaster)
	-- 창방
	for _, side in { -1, 1 } do
		Builder.box(parent, V3(1.1, 1.2, len + 1), cf * CFrame.new(side * width / 2, 1.2 + colH - 0.4, 0), Palette.dancheongGreen, Mat.Wood)
	end
	-- 지붕
	local roofY = 1.2 + colH + 0.4
	Roof.cap(parent, cf * V3(0, roofY, len / 2 + 1.5), cf * V3(0, roofY, -len / 2 - 1.5), width + 7, 4.6, Palette.roofTile)
	Builder.box(
		parent,
		V3(width + 5, 0.4, len + 2),
		cf * CFrame.new(0, roofY - 0.1, 0),
		Palette.dancheongGreen,
		Mat.SmoothPlastic,
		{ CastShadow = false }
	)
end

------------------------------------------------------------------------
-- 장독대: 돌 단 위에 옹기 여러 개
------------------------------------------------------------------------
function Hanok.jangdokdae(parent, cf, rng)
	Builder.box(parent, V3(7, 0.8, 4.6), cf * CFrame.new(0, 0.4, 0), Palette.fieldStone, Mat.Cobblestone)
	local brown = Color3.fromRGB(110, 62, 34)
	for i = 0, 4 do
		local x = -2.6 + i * 1.3 + rng:range(-0.2, 0.2)
		local z = (i % 2 == 0) and -0.9 or 0.9
		local s = rng:range(1.2, 2.0)
		Builder.ball(parent, s, (cf * V3(x, 0.8 + s * 0.42, z)), brown, Mat.Slate)
		Builder.cylY(parent, 0.35, s * 0.62, cf * CFrame.new(x, 0.8 + s * 0.85, z), Palette.roofTileDark)
	end
end

------------------------------------------------------------------------
-- 북촌형 한옥 살림집. cf = 대지 중심(바닥), LookVector = 골목(대문 쪽)
------------------------------------------------------------------------
function Hanok.house(parent, cf, o, rng)
	o = o or {}
	local model = Builder.model(parent, o.name or "Hanok")
	local W, D = o.width or 56, o.depth or 44
	local mirror = o.mirror and -1 or 1
	-- 마당
	Builder.lbox(model, cf, V3(0, 0.15, 0), V3(W - 2, 0.3, D - 2), Color3.fromRGB(196, 178, 150), Mat.Sand)
	-- 담장 + 대문
	local hw, hd = W / 2, D / 2
	local gateHalf = 4.5
	local gx = mirror * (hw * 0.45)
	local function wp(x, z)
		return cf * V3(x, 0, z)
	end
	Hanok.damjang(model, wp(-hw, -hd), wp(gx - gateHalf, -hd))
	Hanok.damjang(model, wp(gx + gateHalf, -hd), wp(hw, -hd))
	Hanok.damjang(model, wp(hw, -hd), wp(hw, hd))
	Hanok.damjang(model, wp(hw, hd), wp(-hw, hd))
	Hanok.damjang(model, wp(-hw, hd), wp(-hw, -hd))
	-- 대문 (나무문 + 작은 맞배지붕)
	for _, sx in { -1, 1 } do
		Builder.lbox(model, cf, V3(gx + sx * (gateHalf - 0.5), 4, -hd), V3(1, 8, 1), Palette.wood, Mat.Wood)
	end
	Builder.lbox(model, cf, V3(gx - gateHalf / 2 + 0.5, 3.2, -hd + 0.4), V3(gateHalf - 1, 6.4, 0.4), Palette.woodDark, Mat.Wood)
	Builder.lbox(model, cf, V3(gx + gateHalf / 2 - 0.5, 3.2, -hd + 0.4), V3(gateHalf - 1, 6.4, 0.4), Palette.woodDark, Mat.Wood)
	Roof.cap(model, wp(gx - gateHalf - 1.5, -hd) + V3(0, 8.2, 0), wp(gx + gateHalf + 1.5, -hd) + V3(0, 8.2, 0), 7, 2.2)

	local hallOpts = function(bays, dBays)
		return {
			bays = bays,
			depthBays = dBays,
			bay = 8.5,
			depthBay = 7,
			colH = 8.5,
			colD = 0.95,
			platformH = 1.6,
			platformMargin = 2.2,
			roofStyle = rng:chance(0.7) and "hipgable" or "gable",
			overhang = 3.4,
			roofSegments = 2,
			walls = "doors",
			name = "Chae",
			lite = o.lite ~= false,
		}
	end
	-- 안채 (뒤쪽, 정면은 마당 = -Z)
	local anBays = math.max(3, math.floor((W - 18) / 8.5))
	local anW = anBays * 8.5
	local anX = -mirror * (hw - 3 - anW / 2 - 2)
	Hanok.hall(model, cf * CFrame.new(anX, 0.3, hd - 3 - 7 - 2.2), hallOpts(anBays, 2))
	-- 사랑채 (옆 날개, 마당을 바라봄)
	local wingLen = math.max(2, math.floor((D - 30) / 8.5))
	local wingX = -mirror * (hw - 3 - 7 - 2.2)
	local wingZ = -hd + 4 + wingLen * 8.5 / 2 + 2.2
	Hanok.hall(model, cf * CFrame.new(wingX, 0.3, wingZ) * CFrame.Angles(0, mirror * math.pi / 2, 0), hallOpts(wingLen, 2))
	-- 장독대, 나무, 평상
	Hanok.jangdokdae(model, cf * CFrame.new(mirror * (hw - 7), 0.3, hd - 5), rng)
	if o.tree ~= false and rng:chance(0.6) then
		local Nature = require(script.Parent.Nature)
		Nature.tree(model, cf * V3(mirror * (hw - 9), 0.3, -hd + 9), rng:chance(0.5) and "persimmon" or "zelkova", rng, 0.75)
	end
	if rng:chance(0.5) then
		local p = cf * CFrame.new(mirror * 4, 0.3, 2)
		Builder.box(model, V3(7, 0.5, 5), p * CFrame.new(0, 1.6, 0), Palette.woodLight, Mat.WoodPlanks)
		for _, sx in { -3, 3 } do
			for _, sz in { -2, 2 } do
				Builder.box(model, V3(0.5, 1.4, 0.5), p * CFrame.new(sx, 0.7, sz), Palette.wood, Mat.Wood)
			end
		end
	end
	return model
end

return Hanok
