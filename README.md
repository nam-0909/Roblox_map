# 한빛시 (Hanbit City) · Roblox FPS 맵

한국의 유명한 건축물과 장소를 한 도시에 모아 만든 **가상의 도시**입니다.
서울 경복궁 앞 광장에서 출발해 청계천, 남산타워, 한강, 경주 불국사, 부산 감천마을과 항구까지 걸어서 이어집니다.
모든 건물은 **Roblox 기본 파트만으로 코드로 생성**했고, 외부 3D 모델이나 지도 데이터는 쓰지 않았습니다.
명소마다 게임 안 갈색 안내판에 출처가 적혀 있고, 전체 목록은 [CREDITS.md](CREDITS.md)에 있습니다.

![전체 모습](docs/preview/overview.jpg)

| | | |
|---|---|---|
| ![경복궁](docs/preview/palace.jpg) 경복궁·근정전·경회루 | ![광화문](docs/preview/gwanghwamun.jpg) 광화문·월대·해치 | ![도심](docs/preview/downtown.jpg) 도심·청계천·숭례문 |
| ![남산](docs/preview/namsan.jpg) 남산·서울타워·케이블카 | ![롯데](docs/preview/lotte.jpg) 롯데월드타워형 초고층 | ![여의도](docs/preview/yeouido.jpg) 한강·63빌딩 섬 |
| ![광안](docs/preview/gwangan.jpg) 광안대교형 현수교 | ![경주](docs/preview/gyeongju.jpg) 경주 역사공원·대릉원 | ![불국사](docs/preview/bulguksa.jpg) 불국사·다보탑·석가탑 |
| ![첨성대](docs/preview/cheomseongdae.jpg) 첨성대 | ![화성](docs/preview/hwaseong.jpg) 수원 화성·화홍문 | ![북촌](docs/preview/bukchon.jpg) 북촌 한옥마을·흥인지문 |
| ![서촌](docs/preview/seochon.jpg) 서촌·독립문 | ![강남](docs/preview/south.jpg) 강남 대로·중앙 버스차로 | ![부산](docs/preview/busan.jpg) 감천마을·부산항·광안리 |
| ![골목](docs/preview/street.jpg) 1인칭 높이 골목 | ![아파트](docs/preview/market.jpg) 시장·아파트 단지 | ![위에서](docs/preview/top.jpg) 위에서 본 지도 |

## 한눈에 보기

| 항목 | 값 |
|---|---|
| 크기 | 플레이 구역 약 2,500 × 2,370 studs (약 750 m × 710 m, 1 stud ≈ 0.3 m) |
| 파트 수 | 70,306 개 (모두 Anchored) |
| 파일 | `build/HanbitCity.rbxm` (맵 모델, 1.0 MB), `build/HanbitCity.rbxl` (테스트 플레이스) |
| 스폰 지점 | 22 곳 (`HanbitCity/SpawnPoints`, 속성 `Zone`) |
| 경계 | 플레이 구역 둘레에 보이지 않는 벽 (`HanbitCity/Terrain/Boundary`) |

```
                 북쪽 산 + 한양도성
  ┌──────┬──────────────┬──────────────┬─────┐
  │서촌   │   경복궁      │  북촌 한옥마을  │해변 │
  │독립문 │  (광화문)     │  흥인지문      │제주 │
화├──────┴─── 한빛대로 ─┴───────────────┤     │
성│ 도심 (청계천)  광장/숭례문 │  남산 + 서울타워 │광안 │
  ├───────────── 한강 (63빌딩 섬) ─────────────┤대교 │
  │경주 역사공원  │ 아파트·시장 │ 강남·롯데타워    │감천 │
  │첨성대·대릉원  │ 먹자골목    │ 석촌호수        │부산항│
  │불국사         │             │                  │     │
  └───────────── 남쪽 산 ──────────────────────┴─────┘
         북쪽 = -Z, 동쪽 = +X
```

## 1. 가장 쉬운 방법: 파일 넣기 (Rojo 없이)

1. 이 저장소에서 `build/HanbitCity.rbxm` 을 내려받습니다 (GitHub 에서 파일 → Download raw file).
2. Roblox Studio 에서 FPS 게임 플레이스를 엽니다.
3. 탐색기(Explorer)에서 **Workspace 우클릭 → Insert from File…** → `HanbitCity.rbxm` 선택.
4. **Workspace 속성에서 `StreamingEnabled` 를 켜 두는 것을 권장합니다** (파트가 7만 개라 모바일·저사양에서 큰 차이가 납니다).

맵만 먼저 보고 싶다면 `build/HanbitCity.rbxl` 을 Studio 로 바로 열면 됩니다. 조명·대기·테스트 스폰이 설정되어 있습니다.

## 2. 컴퓨터와 연동하기 (Rojo)

이 저장소에는 필요한 도구가 [rokit.toml](rokit.toml) 에 버전까지 고정되어 있습니다.

| 도구 | 하는 일 |
|---|---|
| Rojo 7.7.1 | 저장소 파일 ↔ Roblox Studio 동기화 (Studio 플러그인 포함) |
| Lune 0.11.2 | Studio 없이 맵 파일을 다시 만들기 |
| Selene 0.33.0 / StyLua 2.6.0 | 코드 검사 / 정리 |

```bash
# 1) 저장소 받기
git clone https://github.com/nam-0909/Roblox_map.git
cd Roblox_map

# 2) Rokit 설치 (한 번만): https://github.com/rojo-rbx/rokit#installation
#    Windows: PowerShell 에서 안내된 설치 명령 실행, macOS/Linux: 설치 스크립트 실행

# 3) 도구 설치 + Studio 용 Rojo 플러그인 설치
rokit install
rojo plugin install

# 4) 동기화 서버 켜기
rojo serve
```

5. Studio 에서 게임 플레이스를 열고 **플러그인 탭 → Rojo → Connect** 를 누릅니다.
6. 다음 두 가지가 들어옵니다.
   - `Workspace.HanbitCity` : 완성된 맵 (build/HanbitCity.rbxm)
   - `ServerStorage.HanbitCity` : 맵 생성기 소스 (src/HanbitCity)
7. 들어온 것을 확인했으면 Disconnect 해도 맵은 플레이스에 남습니다. **파일 → 저장/게시** 하세요.

> Rojo 는 이 프로젝트에 적힌 두 곳만 관리합니다. Workspace 의 다른 물건(무기, 스크립트 등)은 건드리지 않습니다.
> 단, `Workspace.HanbitCity` 안을 Studio 에서 직접 고친 내용은 다시 Connect 할 때 파일 내용으로 덮어써집니다.
> 맵을 손으로 고칠 계획이라면 연결을 끊은 뒤 고치거나, 코드(src)를 고치고 다시 빌드하세요.

이미 자신의 Rojo 프로젝트가 있다면, 그 프로젝트의 `*.project.json` 에 맵 파일만 연결해도 됩니다.

```json
"Workspace": {
  "$className": "Workspace",
  "HanbitCity": { "$path": "경로/Roblox_map/build/HanbitCity.rbxm" }
}
```

생성기 소스만 따로 쓰려면 [source.project.json](source.project.json) 을 `"$path"` 로 가리키면 됩니다.

## 3. FPS 게임에 맞추기

### 스폰 지점

`Workspace.HanbitCity.SpawnPoints` 안에 보이지 않는 파트 22 개가 있고, 각각 `Zone` 속성
(Palace, Seochon, Bukchon, Downtown, Namsan, River, West, Gyeongju, South, Busan, Coast)이 붙어 있습니다.
기본 SpawnLocation 이 아니라서 게임의 팀·라운드 규칙과 부딪히지 않습니다. 예를 들어 무작위 스폰은 이렇게 쓸 수 있습니다.

```lua
-- ServerScriptService 의 Script
local Players = game:GetService("Players")
local points = workspace:WaitForChild("HanbitCity"):WaitForChild("SpawnPoints"):GetChildren()

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		character:WaitForChild("HumanoidRootPart")
		local p = points[math.random(#points)]
		task.defer(function()
			character:PivotTo(p.CFrame + Vector3.new(0, 4, 0))
		end)
	end)
end)
```

특정 구역만 쓰려면 `p:GetAttribute("Zone") == "Downtown"` 처럼 걸러서 쓰세요.

### 구역별로 지우거나 옮기기

맵은 구역별 모델로 나뉘어 있어서 필요 없는 곳은 통째로 지울 수 있습니다.
`Terrain`(지면·산·물·경계) · `Palace` · `Gates` · `Walls` · `Towers` · `GwanganBridge` · `Gyeongju` · `North`(서촌·북촌·대로) ·
`Downtown` · `Riverside` · `South` · `Busan` · `SpawnPoints`

### 성능 팁

- `StreamingEnabled` 켜기 (가장 효과가 큼).
- 모든 파트는 Anchored 입니다. 물은 충돌을 꺼 두었고, 경계 벽은 투명하며 그림자를 만들지 않습니다.
- 더 가볍게 하려면 `North` 의 한옥 마을이나 `South` 의 아파트 일부를 지우는 것이 효과적입니다 (가장 파트가 많은 구역).

## 4. 맵을 다시 만들기 · 고치기

### Studio 안에서 (시드를 바꿔 다른 배치 만들기)

```lua
-- 명령줄(Command Bar)에서 실행. ServerStorage.HanbitCity 가 있어야 합니다.
local HanbitCity = require(game.ServerStorage.HanbitCity)
HanbitCity.Build(workspace, { seed = 12345, onStep = function() task.wait() end })
```

### 컴퓨터에서 (Lune)

```bash
lune run lune/build.luau                 # build/HanbitCity.rbxm, .rbxl, CREDITS.md 다시 만들기
HANBIT_SEED=12345 lune run lune/build.luau   # 다른 시드
stylua src lune/build.luau lune/lib      # 코드 정리
selene src                               # 코드 검사
```

같은 시드면 항상 같은 도시가 나옵니다. 구역 좌표는 모두 [src/HanbitCity/World/Layout.luau](src/HanbitCity/World/Layout.luau) 한 파일에 있습니다.

### 미리보기 이미지 (선택)

```bash
cd tools/preview
npm install                                                   # three.js
npm install --no-save playwright && npx playwright install chromium   # 처음 한 번
node render.cjs ../../build/preview.json ../../docs/preview overview palace
```

카메라 위치는 `tools/preview/views.json` 에 있습니다. (PNG 로 저장되며, 이 저장소의 docs/preview 는 JPG 로 줄여 둔 것입니다.)

## 5. 폴더 구조

```
src/HanbitCity/          맵 생성기 (Studio 와 Lune 에서 같은 코드가 돈다)
  init.luau              HanbitCity.Build(parent, options)
  Core/                  파트 만들기, 색, 난수, 지붕, 글자(SurfaceGui)
  Kit/                   한옥, 성곽, 자연, 소품, 현대 건물 부품
  Landmarks/             경복궁, 숭례문·흥인지문, 성곽, 타워들, 광안대교, 경주
  Districts/             서촌·북촌, 도심, 한강변, 강남, 부산
  World/                 도시 계획(Layout), 지형, 도로, 블록 채우기
  Data/Credits.luau      명소별 출처 (안내판과 CREDITS.md 의 원본)
lune/                    오프라인 빌드 스크립트
build/                   완성된 맵 파일 (.rbxm/.rbxl)
tools/preview/           three.js 미리보기 렌더러
docs/preview/            미리보기 이미지
.claude/skills/          Claude Code 로 맵을 고칠 때 쓰는 스킬
```

## 6. 출처와 라이선스

- 명소별 출처(위키백과, 국가유산청 국가유산포털)와 원래 위치·건립 연도: **[CREDITS.md](CREDITS.md)**, 그리고 게임 속 갈색 안내판.
- **OpenStreetMap, 공공누리 자료 파일, DEM, Creator Store·Sketchfab 모델, Google 3D 타일은 쓰지 않았습니다.**
  나중에 이런 자료를 직접 추가할 때 지켜야 할 표기 방법도 CREDITS.md 에 정리해 두었습니다.
- 남산서울타워·롯데월드타워·63빌딩·광안대교는 실루엣만 참고해 크게 단순화한 **오마주**입니다.
  간판의 회사·상점 이름은 모두 가상입니다. 수익화 전에 한 번 더 확인하세요.
- 문화유산(경복궁, 숭례문, 불국사 등)은 오래된 공공의 유산이라 형태를 재현하는 데 문제가 없고, 크기와 세부는 게임에 맞게 줄였습니다.
- 사용한 개발 도구(Rojo, Lune, Selene, StyLua, Rokit: MPL-2.0 / three.js: MIT / Playwright: Apache-2.0)는 저장소에 설치 설정만 들어 있고, 도구 자체의 코드는 포함하지 않습니다.
