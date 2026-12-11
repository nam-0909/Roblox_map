--[[
	Interior: 들어갈 수 있는 1층 공간
	  storefront  상가 1층 (편의점·식당·카페·사무실) — 유리 진열창, 문, 실내 집기, 천장 조명
	  lobby       오피스 로비 — 유리벽, 자동문 자리, 안내데스크, 엘리베이터
	모든 함수: cf = 건물 바닥 중심, LookVector = 정면(도로 쪽), 정면 벽은 z = -D/2
	문틈은 폭 6 이상, 높이 7.5 이상으로 비워 두어 캐릭터가 지나갈 수 있다.
]]

local Core = script.Parent.Parent.Core
local Builder = require(Core.Builder)
local Palette = require(Core.Palette)
local Text = require(Core.Text)

local Interior = {}
local V3 = Vector3.new
local Mat = Enum.Material

local DOOR_W = 6
local DOOR_H = 7.8

local function light(parent, cf, pos, size, range)
	local panel = Builder.lbox(parent, cf, pos, size, Color3.fromRGB(255, 250, 236), Mat.Neon, { CastShadow = false, CanCollide = false })
	local l = Instance.new("PointLight")
	l.Range = range or 18
	l.Brightness = 0.9
	l.Color = Color3.fromRGB(255, 244, 224)
	l.Shadows = false
	l.Parent = panel
	return panel
end

-- 1층 가게 이름으로 실내 종류 정하기
local KIND_WORDS = {
	{
		"store",
		{ "편의점", "약국", "휴대폰", "안경", "꽃집", "정육점", "반찬", "마트", "문구", "서점", "화장품", "옷" },
	},
	{ "cafe", { "카페", "베이커리", "빵", "커피", "디저트", "아이스" } },
	{
		"food",
		{
			"치킨",
			"분식",
			"국밥",
			"김밥",
			"떡볶이",
			"족발",
			"삼겹살",
			"곱창",
			"횟집",
			"고기",
			"냉면",
			"칼국수",
			"포차",
			"식당",
			"갈비",
			"찌개",
		},
	},
}
function Interior.kindOf(name)
	for _, entry in KIND_WORDS do
		for _, w in entry[2] do
			if string.find(name, w, 1, true) then
				return entry[1]
			end
		end
	end
	return "office"
end

local function table4(parent, cf, x, z, rng, top)
	Builder.lbox(parent, cf, V3(x, 2.7, z), V3(3.6, 0.3, 3.6), top or Palette.woodLight, Mat.Wood)
	Builder.lbox(parent, cf, V3(x, 1.3, z), V3(0.6, 2.6, 0.6), Palette.metalDark, Mat.Metal)
	local stool = rng:pick({ Color3.fromRGB(200, 50, 40), Color3.fromRGB(60, 110, 200), Palette.woodDark })
	for _, sz in { -1, 1 } do
		Builder.cylY(parent, 1.8, 1.4, cf * CFrame.new(x, 0.9, z + sz * 2.8), stool, Mat.Plastic)
	end
end

--[[
	storefront(model, cf, W, D, fh, wallColor, wallMat, name, rng)
	1층 상가 껍데기와 실내. 위층 몸체(y = fh 부터)는 호출한 쪽이 만든다.
]]
function Interior.storefront(m, cf, W, D, fh, wc, wm, name, rng)
	local f = -D / 2
	local t = 0.8
	-- 벽 (뒤·양옆) + 바닥 타일
	Builder.lbox(m, cf, V3(0, fh / 2, D / 2 - t / 2), V3(W, fh, t), wc, wm)
	for _, sx in { -1, 1 } do
		Builder.lbox(m, cf, V3(sx * (W / 2 - t / 2), fh / 2, 0), V3(t, fh, D - 2 * t), wc, wm)
	end
	Builder.lbox(
		m,
		cf,
		V3(0, 0.05, 0),
		V3(W - 2 * t, 0.1, D - 2 * t),
		rng:pick({ Palette.white, Palette.granite, Palette.woodLight }),
		Mat.Marble
	)
	-- 정면: 문틈 양옆 유리 + 문 위 벽
	local dx = math.clamp(rng:range(-W / 4, W / 4), -W / 2 + t + DOOR_W / 2 + 1.5, W / 2 - t - DOOR_W / 2 - 1.5)
	local gl, gr = -W / 2 + t, W / 2 - t
	local d0, d1 = dx - DOOR_W / 2, dx + DOOR_W / 2
	local glassProps = { Transparency = 0.55, Reflectance = 0.08 }
	if d0 - gl > 0.5 then
		Builder.lbox(m, cf, V3((gl + d0) / 2, DOOR_H / 2, f + 0.4), V3(d0 - gl, DOOR_H, 0.3), Palette.glassBlue, Mat.Glass, glassProps)
	end
	if gr - d1 > 0.5 then
		Builder.lbox(m, cf, V3((d1 + gr) / 2, DOOR_H / 2, f + 0.4), V3(gr - d1, DOOR_H, 0.3), Palette.glassBlue, Mat.Glass, glassProps)
	end
	Builder.lbox(m, cf, V3(0, (DOOR_H + fh) / 2, f + t / 2), V3(W, fh - DOOR_H, t), wc, wm)
	for _, x in { d0, d1 } do
		Builder.lbox(m, cf, V3(x, DOOR_H / 2, f + 0.4), V3(0.4, DOOR_H, 0.5), Palette.metalDark, Mat.Metal)
	end
	-- 천장 조명
	light(m, cf, V3(0, fh - 0.15, 0), V3(math.max(4, W * 0.5), 0.2, math.max(3, D * 0.3)), math.max(16, W * 0.8))
	-- 실내 집기
	local kind = Interior.kindOf(name)
	local back = D / 2 - t
	local cx = dx > 0 and -W / 4 or W / 4 -- 문 반대쪽
	if kind == "store" then
		Builder.lbox(m, cf, V3(cx, 1.6, f + 4), V3(math.min(7, W * 0.3), 3.2, 2.2), Palette.white, Mat.SmoothPlastic)
		Builder.lbox(m, cf, V3(cx, 3.6, f + 4), V3(1.4, 0.8, 1.2), Palette.black, Mat.SmoothPlastic)
		-- 뒷벽 냉장고 + 진열대 두 줄
		Builder.lbox(m, cf, V3(0, 3.4, back - 1), V3(W - 4, 6.8, 1.8), Color3.fromRGB(210, 236, 250), Mat.Glass, { Transparency = 0.2 })
		-- 냉장고 문틀 (세로 3줄)
		for k = -1, 1 do
			Builder.detail(m, cf, V3(k * (W - 4) / 4, 3.4, back - 1.95), V3(0.25, 6.8, 0.12), Palette.metalDark, Mat.Metal)
		end
		-- 진열대 두 줄: 선반 몸체 + 칸마다 색이 다른 상품 줄 3단
		for k, z in { 0, D * 0.2 } do
			local len = W * 0.45
			local x = (k == 1) and -dx * 0.3 or dx * 0.2
			Builder.lbox(m, cf, V3(x, 2.4, z), V3(len, 4.8, 1.2), Palette.metal, Mat.Metal)
			for lv = 0, 2 do
				Builder.detail(m, cf, V3(x, 1.0 + lv * 1.4, z), V3(len - 0.4, 0.9, 1.7), rng:pick(Palette.pastels), Mat.SmoothPlastic)
			end
		end
	elseif kind == "cafe" then
		Builder.lbox(m, cf, V3(0, 1.8, back - 3), V3(W * 0.6, 3.6, 2.4), Palette.woodDark, Mat.Wood)
		Builder.lbox(m, cf, V3(W * 0.15, 4.1, back - 3), V3(W * 0.2, 1.0, 1.6), Palette.white, Mat.Glass, { Transparency = 0.3 })
		-- 작은 테이블 + 의자 (문 앞 통로는 비움)
		local cols = math.max(2, math.floor((W - 4) / 6))
		for i = 1, cols do
			local x = -W / 2 + 2 + (i - 0.5) * (W - 4) / cols
			for _, z in { f + 4.5, f + 10 } do
				if math.abs(x - dx) > 3.6 or z > f + 6 then
					Builder.lbox(m, cf, V3(x, 2.6, z), V3(2.6, 0.25, 2.6), Palette.white, Mat.Marble)
					Builder.lbox(m, cf, V3(x, 1.3, z), V3(0.4, 2.6, 0.4), Palette.metalDark, Mat.Metal)
					Builder.lbox(m, cf, V3(x, 1.0, z + 2.1), V3(1.6, 2.0, 1.4), Palette.woodLight, Mat.Wood)
				end
			end
		end
		Builder.lbox(m, cf, V3(-cx * 1.2, 1.4, back - 1), V3(W * 0.3, 2.8, 1.6), Color3.fromRGB(120, 80, 60), Mat.Fabric)
		-- 메뉴판 + 펜던트 조명 두 개
		Text.sign(
			m,
			cf * CFrame.new(0, 6.4, back - 0.2),
			V3(math.min(8, W * 0.4), 2.4, 0.15),
			"MENU\n아메리카노 4,500  카페라떼 5,000",
			{
				bg = Palette.boardBlack,
				color = Palette.white,
				ppu = 24,
			}
		)
		for _, sx in { -1, 1 } do
			Builder.detail(m, cf, V3(sx * W * 0.15, fh - 1.6, back - 3), V3(0.08, 2.8, 0.08), Palette.black, Mat.SmoothPlastic)
			Builder.detail(m, cf, V3(sx * W * 0.15, fh - 3.2, back - 3), V3(0.9, 0.6, 0.9), Color3.fromRGB(255, 220, 160), Mat.Neon)
		end
	elseif kind == "food" then
		Builder.lbox(m, cf, V3(0, 1.7, back - 1.4), V3(W - 3, 3.4, 2.6), Palette.metal, Mat.Metal)
		Builder.lbox(m, cf, V3(0, 6.2, back - 0.6), V3(W - 3, 1.2, 1.0), Palette.metalDark, Mat.Metal)
		Text.sign(m, cf * CFrame.new(0, 8.4, back - 0.2), V3(math.min(12, W * 0.6), 1.6, 0.15), name .. "  메뉴", {
			bg = Palette.white,
			color = Palette.busRed,
			ppu = 20,
		})
		-- 고깃집이면 테이블마다 천장 배기 덕트
		local grill = string.find(name, "고기", 1, true)
			or string.find(name, "삼겹살", 1, true)
			or string.find(name, "갈비", 1, true)
			or string.find(name, "곱창", 1, true)
		local nx = math.max(1, math.floor((W - 6) / 9))
		local rows = D >= 26 and 3 or 2
		for i = 1, nx do
			local x = -W / 2 + 3 + (i - 0.5) * (W - 6) / nx
			for r = 0, rows - 1 do
				local z = f + 5.5 + r * 7.5
				if (r > 0 or math.abs(x - dx) > 4) and z < back - 6 then
					table4(m, cf, x, z, rng)
					if grill then
						Builder.cylY(m, fh - 5, 1.1, cf * CFrame.new(x, 5 + (fh - 5) / 2, z), Palette.metal, Mat.Metal, Builder.DETAIL)
					end
				end
			end
		end
	else
		Builder.lbox(m, cf, V3(cx, 1.5, back - 4), V3(7, 3, 2.6), Palette.woodDark, Mat.Wood)
		-- 모니터 두 대 + 의자
		for _, sx in { -1, 1 } do
			Builder.detail(m, cf, V3(cx + sx * 1.6, 4.0, back - 4.4), V3(2.2, 1.4, 0.15), Palette.black, Mat.SmoothPlastic)
		end
		Builder.lbox(m, cf, V3(cx, 1.6, back - 6.4), V3(1.8, 3.2, 1.8), Palette.black, Mat.Fabric)
		Builder.lbox(m, cf, V3(-cx, 1.2, f + 5), V3(6, 2.4, 2.6), Color3.fromRGB(70, 70, 80), Mat.Fabric)
		Builder.lbox(m, cf, V3(0, 3.5, back - 0.5), V3(W * 0.5, 5, 0.6), Palette.woodLight, Mat.Wood)
	end
	return dx
end

--[[
	lobby(model, cf, w, d, h, frameColor, rng)
	오피스 로비: 유리 정면(가운데 문), 유리 옆벽, 돌 뒷벽, 엘리베이터 문, 안내데스크, 화분.
]]
function Interior.lobby(m, cf, w, d, h, frame, rng)
	local f = -d / 2
	local glassProps = { Transparency = 0.5, Reflectance = 0.12 }
	local stone = rng:pick({ Palette.granite, Palette.graniteDark, Color3.fromRGB(214, 208, 196) })
	-- 정면 유리 (문 8칸 비움) + 문틀
	local door = 8
	local side = (w - door) / 2
	for _, sx in { -1, 1 } do
		Builder.lbox(m, cf, V3(sx * (door / 2 + side / 2), h / 2, f), V3(side, h, 0.4), Palette.glassDark, Mat.Glass, glassProps)
		Builder.lbox(m, cf, V3(sx * (door / 2 + 0.2), DOOR_H / 2 + 0.6, f), V3(0.5, DOOR_H + 1.2, 0.6), frame, Mat.Metal)
		-- 옆벽 유리
		Builder.lbox(m, cf, V3(sx * (w / 2), h / 2, 0), V3(0.4, h, d), Palette.glassDark, Mat.Glass, glassProps)
	end
	Builder.lbox(m, cf, V3(0, (DOOR_H + 1.2 + h) / 2, f), V3(door, h - DOOR_H - 1.2, 0.4), Palette.glassDark, Mat.Glass, glassProps)
	-- 뒷벽 + 엘리베이터 문 두 개
	Builder.lbox(m, cf, V3(0, h / 2, d / 2), V3(w, h, 1), stone, Mat.Marble)
	for _, x in { -5, 5 } do
		Builder.lbox(m, cf, V3(x, 4, d / 2 - 0.55), V3(4.4, 8, 0.2), Palette.metal, Mat.Metal, { Reflectance = 0.2 })
	end
	-- 바닥 + 안내데스크 + 화분
	Builder.lbox(m, cf, V3(0, 0.05, 0), V3(w - 0.6, 0.1, d - 0.6), stone, Mat.Marble, { Reflectance = 0.05 })
	Builder.lbox(m, cf, V3(0, 1.8, d * 0.1), V3(math.min(12, w * 0.4), 3.6, 2.6), frame, Mat.Marble)
	for _, sx in { -1, 1 } do
		local p = V3(sx * (w / 2 - 3), 0, f + 3)
		Builder.cylY(m, 2.4, 2.4, cf * CFrame.new(p + V3(0, 1.2, 0)), Palette.concreteDark, Mat.Concrete)
		Builder.ball(m, 3.4, (cf * CFrame.new(p + V3(0, 4.2, 0))).Position, Palette.leafDark, Mat.LeafyGrass)
	end
	light(m, cf, V3(0, h - 0.2, 0), V3(w * 0.6, 0.2, d * 0.4), math.max(20, w * 0.6))
end

return Interior
