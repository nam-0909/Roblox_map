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
| ![상가](docs/preview/shopfront.jpg) 들어갈 수 있는 1층 상가 | ![도심 거리](docs/preview/downtownStreet.jpg) 도심 거리 (볼라드·점자블록) | ![강남 거리](docs/preview/southStreet.jpg) 강남 이면도로 |
| ![차량](docs/preview/cars.jpg) 택시·승용차·스쿠터 | ![유람선](docs/preview/boat.jpg) 한강 유람선 | ![빌라](docs/preview/villa.jpg) 빌라 골목 (창틀·방범창·셔터) |
| ![기와](docs/preview/roof.jpg) 기와골·서까래·막새 | ![자동차](docs/preview/carDetail.jpg) 휠·B필러·문틈 | ![전봇대](docs/preview/poles.jpg) 전봇대·애자·통신선 |

## 한눈에 보기

| 항목 | 값 |
|---|---|
| 크기 | 플레이 구역 약 2,500 × 2,370 studs (약 750 m × 710 m, 1 stud ≈ 0.3 m) |
| 파트 수 | 139,819 개 (모두 Anchored, 작은 장식 부재는 충돌·그림자 끔) |
| 파일 | `build/HanbitCity.rbxm` (맵 모델, 2.0 MB), `build/HanbitCity.rbxl` (테스트 플레이스) |
| 들어갈 수 있는 건물 | 304 채 (1층 상가·오피스 로비, 속성 `Enterable`) |
| 옥상 사다리 | 183 개 (기어오를 수 있는 TrussPart) |
| 숲 | 나무 2,414 그루 (`HanbitCity/Forest`) |
| 스폰 지점 | 22 곳 (`HanbitCity/SpawnPoints`, 속성 `Zone`) |
| 경계 | 플레이 구역 둘레에 보이지 않는 벽 (`HanbitCity/Terrain/Boundary`) |

### 1.2 버전에서 달라진 점 (요소별 세분화)

덩어리 하나였던 부재를 실제 건물·소품처럼 여러 부재로 나눴습니다.

- **한옥 지붕**: 경사면마다 수키와 줄(기와골), 처마 끝 막새, 처마 밑 서까래 끝. 궁궐은 촘촘하게(단청색 서까래), 살림집은 성기게.
- **상가**: 위층 창의 위 틀·가로살, 층마다 슬래브 띠, 정면 양옆 기둥, 빗물 홈통, 유리창 글씨(학원·사무실 시트지).
  닫힌 1층은 셔터(셔터 박스·골판 줄·손잡이 바)나 진열창(가로살·굽도리·문손잡이), 위층 계단 입구 옆 층별 안내판, 가끔 옥상 철골 광고판.
- **빌라**: 창마다 바깥 틀·미닫이 살·창턱, 필로티 바로 위층 방범창, 층 띠, 가스 계량기, 실외기 받침,
  공동현관(유리문·문틀·캐노피·계단·우편함·현관등), 필로티 천장등·카스토퍼, 옥상 물탱크 받침·계단실 문·낮은 벽돌 난간과 쇠 난간대,
  스티로폼 텃밭, 위성 안테나.
- **아파트·오피스**: 세대별 창 세로살과 실외기실 루버, 옥상 크라운, 공동현관(유리문·현관등·라인 번호). 오피스 유리벽은 층마다 띠.
- **거리**: 신호등(받침·가새·배면판·렌즈 차양·보행등 빨강/초록/잔여시간·보행 버튼), 가로등(받침·두 단 기둥·갓·발광면),
  전봇대(애자 3개·발판 볼트·번호판·통신 단자함·변압기 받침, 아래 굵은 통신선), 연석 옆 빗물받이.
- **차량**: 바퀴마다 은색 휠, B필러, 문틈, 손잡이. 버스는 창 기둥·문·사이드미러·휠.
- **실내**: 냉장고 문틀, 진열대 3단 상품 줄, 카페 메뉴판·펜던트 조명, 식당 메뉴판, 고깃집 테이블마다 천장 배기 덕트, 사무실 모니터·의자.
- **먼 거리 표시**: 오피스·아파트·남산타워·초고층·숭례문·흥인지문은 `LevelOfDetail = SLIM` 이라
  StreamingEnabled 에서 스트리밍 반경 밖에서도 저해상도 모형으로 보입니다 (게시한 플레이스에서만 동작).

### 1.1 버전에서 달라진 점 (디테일 강화)

- **들어갈 수 있는 1층**: 상가의 약 절반은 유리문으로 들어갈 수 있고, 안에 편의점(계산대·냉장고·진열대),
  카페(테이블·소파), 식당(주방·테이블), 사무실(책상·책장)이 간판 이름에 맞춰 놓입니다. 고층 오피스는 모두 로비
  (안내 데스크·엘리베이터 문·화분)로 들어갈 수 있습니다. 천장에는 조명(PointLight)이 있습니다.
- **수직 이동**: 상가 건물 뒤쪽 TrussPart 사다리로 옥상에 올라갈 수 있습니다. 빌라 옥상에는 난간이 있습니다.
- **건물 외관**: 오피스 유리 커튼월·세로 핀·옥상 기계실·냉각탑·헬기장, 아파트 발코니 유리 난간과 세대 구분 벽,
  상가 차양·실외기·노란 가스관·세로 간판, 빌라 이름판.
- **차량**: 승용차·해치백·SUV·1톤 트럭·택시(전조등·후미등·범퍼·번호판·사이드미러), 배달 스쿠터, 한강 유람선 3 척.
- **거리 소품**: 노란 점자블록, 볼라드(한옥 마을은 돌), 소화전, 우체통, 분전함, 쓰레기봉투, 교통 표지판
  (30·50·횡단보도·주차금지·어린이보호·일방통행), 가로수 보호판, 맨홀, 카페 테라스.
- **자연**: 산 지형을 더 촘촘한 메시로 바꾸고 소나무·느티나무 위주의 숲을 심었습니다 (한양도성 성곽길은 비워 둠).
  은행나무 가로수 모양도 다시 만들었습니다.
- **조명 프리셋**: `HanbitCity.ApplyLighting(game.Lighting)` 한 줄로 Future 조명, 대기, 블룸, 색 보정, 햇살 효과를 켭니다.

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
4. **Workspace 속성에서 `StreamingEnabled` 를 꼭 켜 두세요** (파트가 약 14만 개라 모바일·저사양에서 큰 차이가 납니다).
5. 테스트 플레이스와 같은 조명을 쓰려면 아래 "조명 프리셋" 을 참고하세요.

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

### 조명 프리셋

`.rbxm` 파일에는 조명이 들어 있지 않습니다. 생성기 소스(`ServerStorage.HanbitCity`)가 있다면 명령줄에서 한 번 실행하세요.

```lua
require(game.ServerStorage.HanbitCity).ApplyLighting(game.Lighting)
-- 시간만 바꾸려면: .ApplyLighting(game.Lighting, { clockTime = 18 })
```

Lighting 에 `HanbitAtmosphere`, `HanbitBloom`, `HanbitColor`, `HanbitSunRays` 가 생깁니다. 이미 쓰는 효과가 있다면 겹치지 않게 하나만 남기세요.

### 들어갈 수 있는 건물

속성 `Enterable` 이 붙은 모델이 내부가 있는 건물입니다. 실내 교전 구역이나 상점 위치를 고를 때 쓸 수 있습니다.

```lua
for _, m in workspace.HanbitCity:GetDescendants() do
	if m:IsA("Model") and m:GetAttribute("Enterable") then
		local cf, size = m:GetBoundingBox() -- 건물 위치와 크기
	end
end
```

### 구역별로 지우거나 옮기기

맵은 구역별 모델로 나뉘어 있어서 필요 없는 곳은 통째로 지울 수 있습니다.
`Terrain`(지면·산·물·경계) · `Palace` · `Gates` · `Walls` · `Towers` · `GwanganBridge` · `Gyeongju` · `North`(서촌·북촌·대로) ·
`Downtown` · `Riverside` · `South` · `Busan` · `Forest`(산의 숲) · `SpawnPoints`

### 성능 팁

- `StreamingEnabled` 켜기 (가장 효과가 큼).
- 모든 파트는 Anchored 입니다. 물은 충돌을 꺼 두었고, 경계 벽은 투명하며 그림자를 만들지 않습니다.
- 실내 조명(PointLight 약 400 개)은 그림자를 끄고 범위를 작게 잡았습니다.
- 창틀·문살·기와골·빗물받이 같은 작은 장식 부재는 `CanCollide`·`CanTouch`·`CastShadow` 를 꺼서 물리와 그림자 비용을 줄였습니다.
- 더 가볍게 하려면 `Forest`(약 7,200 파트)를 지우거나, `North` 의 한옥 마을이나 `South` 의 아파트 일부를 지우는 것이 효과적입니다 (가장 파트가 많은 구역).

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
  Kit/                   한옥, 성곽, 자연, 소품, 현대 건물, 실내(Interior) 부품
  Landmarks/             경복궁, 숭례문·흥인지문, 성곽, 타워들, 광안대교, 경주
  Districts/             서촌·북촌, 도심, 한강변, 강남, 부산
  World/                 도시 계획(Layout), 지형, 도로·거리 소품, 블록 채우기, 조명 프리셋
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
