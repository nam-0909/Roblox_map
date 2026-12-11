--[[
	Palette: 한빛시 전체에서 쓰는 색상표
	단청 오방색, 기와, 화강암, 현대 도시 색을 한곳에 모아 둔다.
]]

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local Palette = {
	-- 전통 건축 (단청 / 목조 / 석조)
	pillarRed = rgb(146, 50, 38), -- 석간주 기둥
	dancheongGreen = rgb(58, 128, 104), -- 뇌록
	dancheongBlue = rgb(40, 82, 146),
	dancheongYellow = rgb(232, 182, 62),
	dancheongRed = rgb(192, 54, 44),
	dancheongWhite = rgb(240, 236, 226),
	hanji = rgb(244, 238, 222), -- 창호지
	plaster = rgb(236, 230, 216), -- 회벽
	plasterWarm = rgb(214, 186, 150), -- 궁궐 담장
	wood = rgb(126, 86, 54),
	woodLight = rgb(178, 136, 92),
	woodDark = rgb(84, 56, 36),
	roofTile = rgb(66, 70, 76), -- 기와
	roofTileDark = rgb(50, 52, 58),
	ridgeWhite = rgb(224, 220, 210), -- 양성바름 용마루
	granite = rgb(184, 178, 166),
	graniteDark = rgb(136, 132, 124),
	graniteWarm = rgb(196, 184, 160),
	fieldStone = rgb(150, 140, 122),
	brickGrey = rgb(96, 96, 100), -- 전돌
	basalt = rgb(62, 60, 60), -- 제주 현무암
	boardBlack = rgb(28, 26, 26),
	gold = rgb(214, 172, 66),

	-- 현대 도시
	asphalt = rgb(54, 56, 60),
	asphaltLight = rgb(74, 76, 80),
	sidewalk = rgb(176, 152, 134), -- 붉은 보도블록
	sidewalkGrey = rgb(164, 164, 160),
	stonePave = rgb(186, 176, 160), -- 한옥마을 돌길
	curb = rgb(196, 194, 188),
	laneWhite = rgb(236, 236, 230),
	laneYellow = rgb(240, 192, 44),
	concrete = rgb(190, 188, 182),
	concreteDark = rgb(142, 142, 140),
	glassBlue = rgb(100, 140, 170),
	glassTeal = rgb(92, 150, 152),
	glassDark = rgb(50, 64, 80),
	glassSilver = rgb(180, 194, 206),
	glassWindow = rgb(70, 96, 120),
	goldGlass = rgb(214, 168, 62),
	brickRed = rgb(154, 76, 56),
	brickBrown = rgb(118, 72, 52),
	brickBeige = rgb(196, 168, 132),
	aptWhite = rgb(238, 236, 228),
	aptAccent = rgb(72, 112, 162),
	roofGreen = rgb(76, 144, 98), -- 옥상 녹색 방수페인트
	tankBlue = rgb(60, 122, 204),
	tankYellow = rgb(236, 196, 60),
	metal = rgb(150, 154, 158),
	metalDark = rgb(70, 72, 76),
	black = rgb(24, 24, 26),
	white = rgb(245, 245, 242),
	tarpOrange = rgb(236, 112, 40), -- 포장마차 천막
	taxiOrange = rgb(234, 120, 40),
	busBlue = rgb(40, 96, 200),
	busGreen = rgb(60, 168, 72),
	busRed = rgb(214, 52, 48),
	signBrown = rgb(108, 66, 40), -- 관광 안내판 갈색
	roadSignBlue = rgb(28, 74, 160),

	-- 자연
	grass = rgb(92, 142, 72),
	grassDark = rgb(66, 114, 58),
	grassLight = rgb(126, 164, 82),
	forest = rgb(54, 96, 52),
	forestDark = rgb(40, 78, 44),
	rock = rgb(124, 120, 112),
	dirt = rgb(134, 108, 80),
	sand = rgb(224, 206, 162),
	water = rgb(52, 122, 152),
	sea = rgb(36, 98, 142),
	pine = rgb(42, 88, 54),
	ginkgo = rgb(240, 196, 44),
	cherry = rgb(246, 182, 204),
	maple = rgb(204, 64, 42),
	leaf = rgb(78, 142, 62),
	leafDark = rgb(58, 116, 52),
	persimmon = rgb(240, 120, 30),
	tangerine = rgb(248, 150, 30),
	trunk = rgb(96, 70, 50),
	pineTrunk = rgb(140, 84, 60),
}

-- 간판 배경 / 글자 조합 (한국 상가 간판 느낌)
Palette.signSets = {
	{ bg = rgb(214, 40, 40), fg = rgb(255, 255, 255) },
	{ bg = rgb(250, 210, 40), fg = rgb(30, 30, 30) },
	{ bg = rgb(30, 90, 190), fg = rgb(255, 255, 255) },
	{ bg = rgb(30, 140, 70), fg = rgb(255, 255, 255) },
	{ bg = rgb(245, 245, 240), fg = rgb(200, 30, 30) },
	{ bg = rgb(245, 245, 240), fg = rgb(30, 60, 160) },
	{ bg = rgb(240, 120, 30), fg = rgb(255, 255, 255) },
	{ bg = rgb(40, 40, 44), fg = rgb(250, 210, 60) },
	{ bg = rgb(120, 40, 140), fg = rgb(255, 255, 255) },
	{ bg = rgb(0, 150, 160), fg = rgb(255, 255, 255) },
}

-- 감천문화마을 파스텔 지붕/벽 색
Palette.pastels = {
	rgb(244, 170, 180),
	rgb(250, 220, 120),
	rgb(140, 200, 236),
	rgb(150, 220, 180),
	rgb(206, 170, 230),
	rgb(250, 190, 130),
	rgb(240, 240, 236),
	rgb(120, 180, 220),
}

Palette.carColors = {
	rgb(240, 240, 238),
	rgb(240, 240, 238),
	rgb(28, 28, 30),
	rgb(28, 28, 30),
	rgb(150, 154, 160),
	rgb(110, 114, 120),
	rgb(40, 60, 110),
	rgb(130, 30, 30),
}

Palette.containerColors = {
	rgb(190, 60, 40),
	rgb(40, 90, 160),
	rgb(40, 130, 90),
	rgb(220, 150, 40),
	rgb(130, 130, 136),
	rgb(150, 40, 60),
	rgb(230, 230, 226),
	rgb(60, 60, 64),
}

return Palette
