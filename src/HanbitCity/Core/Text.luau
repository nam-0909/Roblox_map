--[[
	Text: 한글 간판, 관광 안내판(출처 표기), 태극기
	SurfaceGui + TextLabel 로 만든다. 한글은 Roblox 기본 폰트의 CJK 대체 글꼴로 표시된다.
]]

local Builder = require(script.Parent.Builder)
local Palette = require(script.Parent.Palette)

local Text = {}
local V3 = Vector3.new

local FONT_BOLD = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)
local FONT_REGULAR = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium)
Text.FONT_BOLD = FONT_BOLD
Text.FONT_REGULAR = FONT_REGULAR

local function newGui(_part, o)
	local gui = Instance.new("SurfaceGui")
	gui.Name = o.name or "Label"
	gui.Face = o.face or Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = o.ppu or 24
	gui.MaxDistance = o.maxDistance or 320
	gui.ClipsDescendants = true
	if o.glow then
		gui.LightInfluence = 0
		gui.Brightness = o.glow
	else
		gui.LightInfluence = 1
	end
	return gui
end

local function newLabel(parent, text, o, pos, size)
	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = pos or UDim2.fromScale(0.5, 0.5)
	label.Size = size or UDim2.fromScale(o.scaleX or 0.9, o.scaleY or 0.82)
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Text = text
	label.TextColor3 = o.color or Color3.new(1, 1, 1)
	label.TextScaled = true
	label.TextWrapped = true
	label.FontFace = o.font or FONT_BOLD
	if o.xAlign then
		label.TextXAlignment = o.xAlign
	end
	label.Parent = parent
	return label
end

-- 파트 한 면에 글자 붙이기
function Text.surface(part, text, o)
	o = o or {}
	local gui = newGui(part, o)
	newLabel(gui, text, o, o.labelPos, o.labelSize)
	gui.Parent = part
	return gui
end

-- 간판 파트 + 글자 (정면 = cf.LookVector 방향)
function Text.sign(parent, cf, size, text, o)
	o = o or {}
	local part = Builder.box(parent, size, cf, o.bg or Palette.white, o.material or Enum.Material.SmoothPlastic, {
		CastShadow = false,
	})
	part.Name = "Sign"
	Text.surface(part, text, o)
	if o.both then
		local back = table.clone(o)
		back.face = Enum.NormalId.Back
		Text.surface(part, text, back)
	end
	return part
end

-- 세로 간판용: 글자 사이에 줄바꿈
function Text.vertical(str)
	local chars = {}
	for _, code in utf8.codes(str) do
		table.insert(chars, utf8.char(code))
	end
	return table.concat(chars, "\n")
end

------------------------------------------------------------------------
-- 관광 안내판 (갈색) : 각 명소 옆에 출처와 원래 위치를 표기
------------------------------------------------------------------------
function Text.infoBoard(parent, cf, entry)
	local model = Builder.model(parent, "InfoBoard_" .. (entry.id or "landmark"))
	local W, H = 10, 7
	-- 기둥 두 개
	for _, sx in { -1, 1 } do
		Builder.cylY(model, 5.6, 0.45, cf * CFrame.new(sx * (W / 2 - 0.8), 2.8, 0), Palette.metalDark, Enum.Material.Metal)
	end
	local board = Builder.box(model, V3(W, H, 0.35), cf * CFrame.new(0, 5.6 + H / 2 - 0.4, 0), Palette.signBrown)
	board.Name = "Board"
	local gui = newGui(board, { ppu = 36, maxDistance = 120, name = "Credit" })
	local white = Color3.fromRGB(255, 255, 255)
	local cream = Color3.fromRGB(240, 226, 196)
	local title = entry.name .. (entry.hanja and ("  " .. entry.hanja) or "")
	newLabel(gui, title, { color = white }, UDim2.fromScale(0.5, 0.11), UDim2.fromScale(0.92, 0.17))
	local sub = (entry.en or "") .. (entry.designation and ("  ·  " .. entry.designation) or "")
	newLabel(gui, sub, { color = cream, font = FONT_REGULAR }, UDim2.fromScale(0.5, 0.25), UDim2.fromScale(0.92, 0.08))
	local body = {}
	if entry.location then
		table.insert(body, "원래 위치: " .. entry.location)
	end
	if entry.built then
		table.insert(body, "건립: " .. entry.built)
	end
	if entry.note then
		table.insert(body, entry.note)
	end
	newLabel(
		gui,
		table.concat(body, "\n"),
		{ color = white, font = FONT_REGULAR, xAlign = Enum.TextXAlignment.Left },
		UDim2.fromScale(0.5, 0.52),
		UDim2.fromScale(0.9, 0.38)
	)
	local srcNames = {}
	for _, src in entry.sources or {} do
		table.insert(srcNames, src[1])
	end
	local footer = (
		entry.modern
			and "※ 현대 건축물을 단순화한 오마주 모델입니다 (저작권·상표는 각 권리자에게 있음)"
		or "※ 실제 문화유산을 참고해 기본 파트로 단순화한 재현 모델입니다"
	)
		.. "\n출처: "
		.. table.concat(srcNames, ", ")
	newLabel(
		gui,
		footer,
		{ color = cream, font = FONT_REGULAR, xAlign = Enum.TextXAlignment.Left },
		UDim2.fromScale(0.5, 0.86),
		UDim2.fromScale(0.9, 0.2)
	)
	gui.Parent = board
	-- 뒷면에는 영어 이름
	Text.surface(board, (entry.en or entry.name) .. "\n" .. "Hanbit City · Credits in CREDITS.md", {
		face = Enum.NormalId.Back,
		ppu = 20,
		maxDistance = 100,
		color = cream,
		font = FONT_REGULAR,
		scaleY = 0.4,
	})
	return model
end

------------------------------------------------------------------------
-- 태극기 (UI 프레임으로 그림)
------------------------------------------------------------------------
local function frame(parent, cx, cy, w, h, color, rot)
	-- cx, cy, w, h : 깃발 세로 길이(H)를 1로 둔 단위. 깃발 가로 = 1.5
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale((0.75 + cx) / 1.5, 0.5 + cy)
	f.Size = UDim2.fromScale(w / 1.5, h)
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	f.Rotation = rot or 0
	f.Parent = parent
	return f
end

local function circle(parent, cx, cy, d, color)
	local f = frame(parent, cx, cy, d, d, color)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = f
	return f
end

local RED = Color3.fromRGB(205, 46, 58)
local BLUE = Color3.fromRGB(0, 71, 160)
local BLACK = Color3.fromRGB(0, 0, 0)

local function trigram(parent, angleDeg, dist, pattern)
	-- pattern: {true/false, ...} 바깥→안쪽, true = 이어진 막대
	local a = math.rad(angleDeg)
	local dirx, diry = math.cos(a), math.sin(a)
	local barLen, barT, gap = 0.25, 1 / 24, 1 / 48
	local rot = angleDeg + 90
	for k, solid in pattern do
		local off = dist + (k - 2) * (barT + gap)
		local cx, cy = dirx * off, diry * off
		if solid then
			frame(parent, cx, cy, barLen, barT, BLACK, rot)
		else
			local half = (barLen - 1 / 24) / 2
			local px, py = math.cos(math.rad(rot)), math.sin(math.rad(rot))
			local shift = half / 2 + 1 / 48
			frame(parent, cx + px * shift, cy + py * shift, half, barT, BLACK, rot)
			frame(parent, cx - px * shift, cy - py * shift, half, barT, BLACK, rot)
		end
	end
end

local function drawTaegukgi(gui)
	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	bg.BorderSizePixel = 0
	bg.Parent = gui
	-- 태극: 위 빨강, 아래 파랑. 경계는 왼쪽 위→오른쪽 아래 대각선(약 33.69°)
	local big = circle(bg, 0, 0, 0.5, Color3.new(1, 1, 1))
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, RED),
		ColorSequenceKeypoint.new(0.499, RED),
		ColorSequenceKeypoint.new(0.501, BLUE),
		ColorSequenceKeypoint.new(1, BLUE),
	})
	grad.Rotation = 123.69
	grad.Parent = big
	local a = math.rad(33.69)
	local ox, oy = math.cos(a) * 0.125, math.sin(a) * 0.125
	circle(bg, -ox, -oy, 0.25, RED)
	circle(bg, ox, oy, 0.25, BLUE)
	-- 4괘: 건(왼쪽 위) 곤(오른쪽 아래) 감(오른쪽 위) 리(왼쪽 아래)
	local d = 0.44
	trigram(bg, 180 + 33.69, d, { true, true, true }) -- 건 ☰
	trigram(bg, 33.69, d, { false, false, false }) -- 곤 ☷
	trigram(bg, -33.69, d, { false, true, false }) -- 감 ☵
	trigram(bg, 180 - 33.69, d, { true, false, true }) -- 리 ☲
end

-- 깃대와 태극기. pos = 깃대 바닥
function Text.flag(parent, pos, facing, height)
	height = height or 22
	local model = Builder.model(parent, "Taegukgi")
	Builder.cylY(model, height, 0.5, CFrame.new(pos + V3(0, height / 2, 0)), Palette.white, Enum.Material.Metal)
	Builder.ball(model, 1, pos + V3(0, height + 0.4, 0), Palette.gold, Enum.Material.Metal)
	local fw, fh = 9, 6
	local dir = facing or V3(1, 0, 0)
	local side = V3(-dir.Z, 0, dir.X)
	local center = pos + V3(0, height - fh / 2 - 0.6, 0) + side * (fw / 2 + 0.3)
	local flagPart = Builder.box(model, V3(fw, fh, 0.12), Builder.facing(center, dir), Palette.white, Enum.Material.Fabric, {
		CanCollide = false,
		CastShadow = false,
	})
	flagPart.Name = "Flag"
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = newGui(flagPart, { ppu = 30, maxDistance = 400, face = face, name = "Taegukgi" })
		drawTaegukgi(gui)
		gui.Parent = flagPart
	end
	return model
end

return Text
