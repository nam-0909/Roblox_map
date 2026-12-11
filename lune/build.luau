--[[
	한빛시 오프라인 빌드 (Lune)

		lune run lune/build.luau            -- 저장소 루트에서 실행

	만드는 파일
		build/HanbitCity.rbxm   맵 모델 (Studio: Workspace 우클릭 → Insert from File)
		build/HanbitCity.rbxl   바로 열어 볼 수 있는 테스트 플레이스 (조명·스폰·소스 포함)
		build/preview.json      tools/preview 렌더러용 파트 목록
		CREDITS.md              Data/Credits 로 만든 출처 문서

	옵션 (환경 변수)
		HANBIT_SEED=123         다른 시드로 만들기
		HANBIT_NO_PLACE=1       .rbxl 생략
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Loader = require("./lib/loader")
local Export = require("./lib/export")

local ROOT = process.cwd
if not fs.isDir(ROOT .. "/src/HanbitCity") then
	-- lune/ 안에서 실행한 경우
	ROOT = ROOT .. "/.."
end
local SRC = ROOT .. "/src/HanbitCity"
local OUT = ROOT .. "/build"
if not fs.isDir(OUT) then
	fs.writeDir(OUT)
end

local tree = Loader.tree(SRC, "HanbitCity")
local HanbitCity = Loader.require(tree)
local Layout = Loader.require(tree.World.Layout)
local CreditsData = Loader.require(tree.Data.Credits)

local seed = tonumber(process.env.HANBIT_SEED or "") or Layout.SEED
local t0 = os.clock()
local city, report = HanbitCity.Build(nil, { seed = seed, verbose = true })
local total = city:GetAttribute("PartCount")
print(string.format("[build] %d parts, %.1fs", total, os.clock() - t0))

-- 1) 맵 모델
local modelBytes = roblox.serializeModel({ city })
fs.writeFile(OUT .. "/HanbitCity.rbxm", modelBytes)
print(string.format("[build] build/HanbitCity.rbxm  %.1f MB", #modelBytes / 1048576))

-- 2) 미리보기 데이터
local n = Export.parts(city, OUT .. "/preview.json")
print("[build] build/preview.json  " .. n .. " parts")

-- 3) 테스트 플레이스
local function addSource(dir, parent, name)
	local initPath = dir .. "/init.luau"
	local inst
	if fs.isFile(initPath) then
		inst = roblox.Instance.new("ModuleScript")
		inst.Source = fs.readFile(initPath)
	else
		inst = roblox.Instance.new("Folder")
	end
	inst.Name = name
	local entries = fs.readDir(dir)
	table.sort(entries)
	for _, entry in entries do
		local full = dir .. "/" .. entry
		if fs.isDir(full) then
			addSource(full, inst, entry)
		elseif entry ~= "init.luau" and entry:match("%.luau$") then
			local m = roblox.Instance.new("ModuleScript")
			m.Name = entry:gsub("%.luau$", "")
			m.Source = fs.readFile(full)
			m.Parent = inst
		end
	end
	inst.Parent = parent
	return inst
end

if process.env.HANBIT_NO_PLACE ~= "1" then
	local game = roblox.Instance.new("DataModel")
	local workspace = game:GetService("Workspace")
	local lighting = game:GetService("Lighting")
	local serverStorage = game:GetService("ServerStorage")
	workspace.StreamingEnabled = true
	lighting.ClockTime = 14.5
	lighting.GeographicLatitude = 37.5
	lighting.Brightness = 2.4
	lighting.EnvironmentDiffuseScale = 0.6
	lighting.EnvironmentSpecularScale = 0.6
	lighting.Technology = roblox.Enum.Technology.ShadowMap
	local atmosphere = roblox.Instance.new("Atmosphere")
	atmosphere.Density = 0.28
	atmosphere.Offset = 0.2
	atmosphere.Color = roblox.Color3.fromRGB(199, 214, 230)
	atmosphere.Decay = roblox.Color3.fromRGB(120, 140, 160)
	atmosphere.Glare = 0.2
	atmosphere.Haze = 1.2
	atmosphere.Parent = lighting
	city.Parent = workspace
	local spawn = roblox.Instance.new("SpawnLocation")
	spawn.Name = "TestSpawn"
	spawn.Anchored = true
	spawn.Size = roblox.Vector3.new(10, 1, 10)
	spawn.CFrame = roblox.CFrame.new(0, Layout.Y.walk + 0.6, -455)
	spawn.Transparency = 0.6
	spawn.CanCollide = false
	spawn.Neutral = true
	spawn.Parent = workspace
	addSource(SRC, serverStorage, "HanbitCity")
	local placeBytes = roblox.serializePlace(game)
	fs.writeFile(OUT .. "/HanbitCity.rbxl", placeBytes)
	print(string.format("[build] build/HanbitCity.rbxl  %.1f MB", #placeBytes / 1048576))
end

-- 4) CREDITS.md
local lines = {
	"# CREDITS · 출처",
	"",
	"한빛시(Hanbit City)는 한국의 실제 명소를 참고해 **Roblox 기본 파트(Part/WedgePart)만으로 새로 만든** 가상 도시입니다.",
	"외부 3D 모델, 텍스처, 지도 데이터(OpenStreetMap 등), 위성·항공 사진, Google 3D 타일은 **전혀 사용하지 않았습니다**.",
	"각 건축물의 형태는 아래 공개 자료의 설명과 사진을 참고해 단순화했습니다. 게임 속 갈색 관광 안내판에도 같은 출처가 표시됩니다.",
	"",
	"> 이 파일은 `lune run lune/build.luau` 가 `src/HanbitCity/Data/Credits.luau` 에서 자동으로 만듭니다. 직접 고치지 말고 Credits.luau 를 고치세요.",
	"",
	"## 재현한 명소",
	"",
	"| 명소 | 지정 | 원래 위치 | 건립 | 비고 | 출처 |",
	"|---|---|---|---|---|---|",
}
for _, e in CreditsData.list do
	local src = {}
	for _, s in e.sources do
		table.insert(src, string.format("[%s](%s)", s[1], s[2]))
	end
	local name = string.format("**%s**%s<br>%s", e.name, e.hanja and (" " .. e.hanja) or "", e.en or "")
	local note = (e.note or "") .. (e.modern and " ※ 현대 건축물 오마주(단순화)" or "")
	table.insert(
		lines,
		string.format(
			"| %s | %s | %s | %s | %s | %s |",
			name,
			e.designation or "-",
			e.location or "-",
			e.built or "-",
			note,
			table.concat(src, "<br>")
		)
	)
end
local extra = {
	"",
	"## 현대 건축물에 대한 주의",
	"",
	"남산서울타워, 롯데월드타워, 63빌딩, 광안대교는 저작권·상표권이 살아 있을 수 있는 현대 건축물입니다.",
	"한빛시의 모델은 실루엣만 참고해 크게 단순화하고 높이를 줄인 **오마주**이며, 실제 상호·로고는 넣지 않았습니다",
	"(간판의 회사·상점 이름은 모두 가상의 이름입니다). 수익화하는 게임에서 쓰기 전에 각 권리자의 정책을 한 번 더 확인하세요.",
	"",
	"## 외부 지도·모델 자료: 쓰지 않은 이유와 나중에 넣을 때의 표기",
	"",
	"처음에 검토한 무료 자료들은 라이선스 조건이 붙어 있어서, 이 맵에는 넣지 않고 모두 직접 만들었습니다.",
	"나중에 직접 추가한다면 아래 표기 의무를 지켜 주세요.",
	"",
	"| 자료 | 이 맵에서 | 추가할 때 지킬 것 |",
	"|---|---|---|",
	"| [OpenStreetMap](https://www.openstreetmap.org/copyright) (WorldLoader 같은 OSM 플러그인, Blender Blosm) | 사용 안 함 | ODbL 1.0. 게임 설명이나 게임 안에 `© OpenStreetMap contributors` 표기. 지도 데이터 자체를 고쳐 공개하면 그 데이터도 ODbL 로 공개 |",
	"| [공공누리](https://www.kogl.or.kr) 자료 (국가유산청 사진·도면 등) | 공개된 설명만 참고 (사진·도면 파일은 넣지 않음) | 제1유형 출처표시 / 제2유형 +상업적 이용금지 / 제3유형 +변경금지 / 제4유형 +둘 다 금지. `출처: 기관명, 자료명, 공공누리 제N유형` 형식으로 표기 |",
	"| 국토지리정보원 수치표고모델(DEM) | 사용 안 함 (지형은 코드로 만든 노이즈 함수) | 제공처 이용 약관과 출처 표기 |",
	"| Roblox Creator Store · Sketchfab 모델 | 사용 안 함 | 모델마다 라이선스 확인. CC BY 면 작성자·라이선스 표기 |",
	"| Google 지도 · Google 3D 타일 | 사용 안 함 | 약관상 데이터를 추출해 게임에 넣을 수 없음 |",
	"",
	"## 개발 도구 (저장소에 설치/설정됨)",
	"",
	"| 도구 | 용도 | 라이선스 |",
	"|---|---|---|",
	"| [Rojo](https://github.com/rojo-rbx/rojo) 7.7.1 | 파일 ↔ Roblox Studio 동기화 | MPL-2.0 |",
	"| [Lune](https://github.com/lune-org/lune) 0.11.2 | 오프라인으로 맵 빌드 (.rbxm/.rbxl) | MPL-2.0 |",
	"| [Selene](https://github.com/Kampfkarren/selene) 0.33.0 | Luau 린터 | MPL-2.0 |",
	"| [StyLua](https://github.com/JohnnyMorganz/StyLua) 2.6.0 | Luau 포매터 | MPL-2.0 |",
	"| [Rokit](https://github.com/rojo-rbx/rokit) | 위 도구 버전 고정·설치 | MPL-2.0 |",
	"| [three.js](https://threejs.org) | 미리보기 이미지 렌더 (tools/preview) | MIT |",
	"| [Playwright](https://playwright.dev) | 미리보기 스크린샷 | Apache-2.0 |",
	"",
	"글꼴은 Roblox 기본 제공 BuilderSans 를 쓰며, 한글은 Roblox 의 기본 CJK 대체 글꼴로 표시됩니다.",
	"",
}
for _, l in extra do
	table.insert(lines, l)
end
fs.writeFile(ROOT .. "/CREDITS.md", table.concat(lines, "\n"))
print("[build] CREDITS.md")

local reportLines = {}
for _, r in report do
	table.insert(reportLines, string.format("%s=%d", r[1], r[2]))
end
print("[build] " .. table.concat(reportLines, " "))
