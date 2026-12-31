# 눈오리 성 Roblox 개발 진행 현황

브랜치: `roblox/main`  
기준 문서: `docs/ROBLOX-ANTIGRAVITY-PLAN.md`

| 단계 | 작업 내용 | 상태 | 비고 |
|---|---|---|---|
| **0** | Roblox 공식 Studio MCP 서버 연결 및 읽기 테스트 | ✅ 완료 | `Place1` 연결 확인 (`Baseplate`, `SpawnLocation`, `Terrain`, `Camera` 읽기 성공) |
| **1** | 성 그리드 놓기 (4줄 × 6칸, 직접 걸어다니며 충돌 확인) | ✅ 완료 | 눈 평원 + 계단형 4줄×6칸(24슬롯) 성 + 양옆 탑 구축. Play 모드 전 둘레 보행 테스트 통과, `SpawnLocation` 단차 제거 |
| **2** | 캐릭터 제작 (틀 채우기 → 프레스 → 팝아웃, 10분/오프라인, 자동 배치) | ✅ 완료 | `CraftStation` + `SnowCharacterFactory` + `CraftSystem` 구축. Play 모드 실시간 제작→`Slot_R1_C1` 착지 및 20분 오프라인(+2마리) 자동 배치 검증 완료, `PivotTo` 착지 높이 보정 |
| **3** | 물 뿌리기 얼음 강화 (0~3단계, 하루 1단계 녹음, 반짝임) | ✅ 완료 | `IceReinforcementSystem` 구현 — 클릭 시 물방울 파티클 + Lv.1~3 유리/얼음 껍질·반짝임·광채·림 하이라이트 단계별 구분 Play 스크린샷 확인, 24시간 녹음(오리국 3→2, 펭귄국 0.6배 유지) 검증 |
| **4** | 당겨서 쏘기 전투 (점선 궤적, 얼음→넘어짐, 별/HIT, 서버 거리 검증) | ✅ 완료 | `SnowballCombatSystem` + `FastActionController`(WalkSpeed 22, Shift 질주 30, Q 대시, 좌클릭 점선 궤적 사격). Play 모드 얼음 깨짐(`IceCrack` +5) → 넘어짐(`Knockdown` +10) → 300스 stud 원거리 치트 차단(`OutOfRangeRejected`) 검증 완료 |
| **5** | DataStore 안전 저장 (로드 실패 시 0 초기화 금지, 재접속 안내) | ✅ 완료 | `PlayerDataManager` + `DataErrorNotice` 구현 — 나라·틀·성 배치(얼음 단계 포함)·점수·오프라인 시간 저장, 로드 실패 시 `SaveBlocked=true` 및 재접속 안내 모달 Play 검증 완료 |
| **6** | 나라 배정(성격 질문 3개) & 나라 점수 + 상단 양쪽 체력바 | ✅ 완료 | `NationQuizUI`(성격 질문 3개 → 나라 입국/이동), `CastleCompletionHUD`(우리·상대 양쪽 성벽 바 + 나라 점수), 전쟁 120초 조정, `BALANCE-REPORT.md` 작성 |
| **7** | 밸런스 확인 표 (슬롯 확장 100로벅스 × 1.5배, 하루 10분 기준) | ✅ 완료 | `roblox/docs/BALANCE-REPORT.md` — 4개 나라 비대칭 밸런스 표 + 슬롯 4개 확장(813 R$ / 무료 약 20~24일) 일수 산출 완료 |
| **8** | 성능 프로파일링 (10분 방치 후 증가 요소 원인 쉬운 설명) | ✅ 완료 | `roblox/docs/PERF-AND-DISTANCE-REPORT.md` — 실측 증가 원인(`Highlight` 31개 상한·`PointLight` 병목, 자동 제작 96마리 상한) 및 성 간 거리(본진 저격 가능 문제) 진단 보고 완료 |

## 변경 로그
* **2026-12-31**: `roblox/main` 브랜치 생성, Antigravity 글로벌 MCP 설정(`roblox-studio`) 등록 완료.
* **2026-12-31**: 0단계 완료 — Roblox Studio(`Place1`) MCP 실시간 연결 및 `Workspace` 읽기 테스트 성공.
* **2026-12-31**: 1단계 완료 — 눈 평원 + 4줄×6칸(24슬롯) 계단형 눈오리 성 생성, Play 모드 둘레 보행·충돌 검증 통과 및 `BuildStage1Castle.luau` 백업 커밋.
* **2026-12-31**: 2단계 완료 — `CraftStation`·`SnowCharacterFactory`·`CraftSystem`(기본 10분 서버 타이머, 첫 제작 2초 튜토리얼, 12시간 오프라인 자동 누적) 구현 및 Play 모드 자동 배치 검증 완료.
* **2026-12-31**: 피드백 반영 — 성 전체 2배 확대(`68×38` 성벽, `44` 탑) + 성벽·탑·선반·24개 슬롯에 연한 파란색 테두리(`#84B6E6` / `#5B7DB1`) 추가, 근접 스크린샷 및 1.5배 눈오리 자동 배치 재검증 완료.
* **2026-12-31**: 아레나 눈싸움 확장 기획 확정 (`roblox/docs/ARENA-DESIGN.md`) — 전쟁 시작 가림벽 해제, 본진 눈 보급, 고속 액션 컨트롤, 4진영 미니맵(개인전)/8진영 확장맵(개인전·팀전), 자동 1 + 수동 1 모션 제작.
* **2026-12-31**: A단계 완료 — 미니맵 4진영(오리·곰·고양이·펭귄) 아레나, 전쟁 시작 시 가림벽(`PrivacyWall`) 해제 연출, 본진 눈 보급 구역(`SnowRefillZone`) 구현 및 Play 모드(`Prep → War`, 본진 리필 `2→10`) 검증 완료.
* **2026-12-31**: Muse 아트 검수 반영 — 4개 나라 성벽·탑 지붕·두꺼운 테두리·바닥 영토 원에 나라 고유색(노랑·갈색·보라·하늘) 적용, 중앙 대형 눈사람 랜드마크 추가, 각 성 선반에 종별 캐릭터 6마리 배치 및 원경·근접 스크린샷 확인 완료.
* **2026-12-31**: `origin/main` 신규 문서(`ROBLOX-MONETIZATION.md`, `CASTLE-DECOR-IDEAS.md`) 병합 + 3단계 완료 — 물 뿌리기 얼음 강화(`IceReinforcementSystem`, Lv.0~3 시각 대비 및 24시간 녹음·펭귄국 보너스·반짝이 물 속성 지원) Play 검증 완료.
* **2026-12-31**: B단계 완료 — 4개 본진에 수동 틀(1) + 자동 틀(1) 배치, 개방형 선반 구조로 본진 안에서 성벽 쌓이는 모습 실시간 가시화, 상단 성벽 완성도 바 HUD(`성벽 완성도 XX% (N/24)`) 구현 및 Play 검증 완료.
* **2026-12-31**: 4단계/C단계 완료 — 고속 컨트롤(`FastActionController`) + 서버 권위 눈덩이 전투(`SnowballCombatSystem`, `Spherecast` 투사체·얼음 우선 파괴·물리 넘어짐·별 파티클·HIT 피드백·220스 stud 사거리 안티치트) 및 전쟁 시 `PrivacyWall.CanQuery=false` 버그 수정·검증 완료.
* **2026-12-31**: UI 개선 — 우하단 원형 `공격`·`대시 Q` 버튼(스케일 애니메이션), 좌하단 `전쟁 시작` 토글 버튼, 접속 시 1회 표시 후 닫히는 `조작 안내` 오버레이 추가.
* **2026-12-31**: 매치 카운트다운 추가 — 준비 30초 → 전쟁 90초 자동 순환 타이머(`ArenaPhaseManager`), 상단 HUD 남은 시간 실시간 표시 및 종료 5초 전 중앙 카운트다운 배너(`전쟁 시작 N초 전` → `전쟁 시작!`) 구현.
* **2026-12-31**: 5단계 완료 — `PlayerDataManager`(나라·틀·성 배치·점수·오프라인 시간 DataStore 저장 + 로드 실패 시 0 초기화/덮어쓰기 완전 차단) 및 `DataErrorNotice` 재접속 안내 UI 구현·Play 검증 완료.
* **2026-12-31**: 재미 요소(일일 퀘스트 3개·수집 도감 7종·사진 모드·밤/낮 전환) + 6단계(성격 질문 3개 나라 배정·양쪽 성벽 바·나라 점수·전쟁 120초) + 7단계(밸런스 표 `BALANCE-REPORT.md`) 구현·Play 검증 완료.
* **2026-12-31**: 8단계 완료 — Play 모드 성능 실측 및 성 간 거리 검증 보고서(`roblox/docs/PERF-AND-DISTANCE-REPORT.md`) 작성 완료 (코드 수정 없이 원인 우선 보고).
* **2026-12-31**: 최종 개선 적용 — 진영 반경 `135 studs` 확장 + 눈덩이 사거리 `120 studs` 단축(본진 저격 차단 검증), Lv.3 한정 `Highlight`/`PointLight` 최적화, 충격파 링+성벽 흔들림+별 파티클 피격 강화, 키보드 `F` 공격, 점수제, `ROBLOX-UI-BENCHMARK.md` 고대비 남색(`#1C2138`) 페이즈별 HUD 리디자인 및 Play 스크린샷 검증 완료.
* **2026-12-31**: 성벽·눈 배낭 업그레이드 및 황금 무기(기관총·저격총) 기획서(`roblox/docs/UPGRADE-AND-WEAPONS-PLAN.md`) 작성 및 커밋.
* **2026-12-31**: 속도감 업그레이드 — 낮은 자세 눈 슬라이딩 모션(`Q`/`Ctrl`, 발밑 눈가루 스프레이·카메라 드롭·FOV 펀치) + `NORMAL` / `FAST` 속도 난이도 토글 구현 및 푸시.
* **2026-12-31**: 성 확장 & 내부 놀이터 구축 — 4개 나라 성 바닥(`74×66`)·영토 원(`116`)·전면 탑 확대 및 나라색 성곽 안뜰(`CastleInterior`) 조성, 눈 미끄럼틀(`IceSlideChute`)·눈 트램펄린(`BouncySnowPad`, `CastlePlaygroundSystem`)·따뜻한 랜턴·벤치 2개 배치 및 시각 검증 완료.
* **2026-12-31**: 승리 기준 기간별 리더보드 구현 — `LeaderboardSystem`(KST 기준 일간·주간·월간·연간 `OrderedDataStore` 버킷 + `leaderstats.Wins` + 전쟁 종료 시 승리 진영 자동 `+1승` 집계 + 미게시 로컬 미리보기 폴백) 및 `LeaderboardHUD`(일간/주간/월간/연간 4탭 TOP 10 & 내 순위) Play 검증 완료.
* **2026-12-31**: 성벽 밀폐 및 좌우 팀 전용 출입구 구축 — 4개 나라 성 전면 모서리 완전 밀폐 + 상단·선반 투명 탈출 방지 방벽(`PerimeterBarrier`, `CanQuery=false`) + 좌우 대칭 전용 출입구(`OO국 전용 출입구` 양면 간판, `TeamGateBarrier_L`/`R`) 및 `CastleGateSystem`(`PhysicsService` 충돌 그룹 기반 본인·팀원만 통과, 적군 차단 및 가장 가까운 출입구 자동 퇴출) 검증 완료.
* **2026-12-31**: 지하 땅굴 통로 & 지상 타워 4동 추가 — 대각선 중원 감시 타워 4동(`SurfaceWatchtowers`, 나무 계단·엄폐 성가퀴·점프 런치 패드) + 지하 얼음 땅굴 십자 네트워크(`UndergroundTunnels`, 4방향 입출구 해치·중앙 눈 보급 크리스탈·이동속도 가속 패드) 및 `ArenaExtrasSystem` 구축·시각 검증 완료.
* **2026-12-31**: 자동 방어 타워 업그레이드 & 과금 연동 구현 — `DefenseTowerSystem`(성벽 좌·우 포탑 슬롯, Lv.1 기본 저속 2.2초 / Lv.2 중간 중속 1.2초 / Lv.3 고급 황금 고속 0.55초 자동 조준·발사·둔화) 및 `TowerUpgradeHUD`(눈송이 무료 강화 + Robux 즉시 강화 `MarketplaceService` 연동) Play 검증 완료.
* **2026-12-31**: 타워 간 공중 사다리 라인 연결 & 타워 좌우 이중 계단 구축 — 4개 지상 감시 타워 전망대(`Y = 16`)를 잇는 목재·얼음 공중 사다리 다리(`TowerBridgeLines`) + 각 타워 좌·우 대칭 계단 2개(`TowerStep_L`/`R`, 투명 경사면 보행 콜라이더 `StairRamp_L`/`R`, 중앙 런치 패드 정렬) 검증 완료.
* **2026-12-31**: 눈 배낭 확장(10→30) & 황금 무기(기관총·저격총) 구현 — `EquipmentShopSystem` + `EquipmentShopHUD`(Lv.1~5 배낭 확장 10→30발, 황금 눈 기관총 0.10초 연사, 황금 서리 저격총 155 사거리·얼음 2단 파괴, 단축키 1/2/3, 눈송이 무료 + Robux 즉시 해금) 및 무기별 `SnowballCombatSystem` 연동 Play 검증 완료.
* **2026-12-31**: Muse 1주차 체감 퀄리티 팩(`ANTIGRAVITY-ORDERS-FULL.md` 1~3단계) 완료 — Roblox 공식 내장 음원 4종 + 겹침 제한 + 소리 ON/OFF(`SoundAndJuiceController`), 착탄 미세 흔들림(`0.22 studs / 0.14s`)·피격 히트스톱(`0.05s`)·제작 완성 줌(`0.85s`), 4개 나라 캐릭터 3종 표정(평소/어지러운 X눈/반짝이는 별눈, `1.6~1.8s` 복귀) 구현 및 보고서(`roblox/docs/WEEK1-JUICE-REPORT.md`) 작성 완료.
* **2026-12-31**: 3D 황금 무기 모델링 & 바닥 전시·구매대 구축 — `GoldenWeaponFactory`(6연장 황금 눈 기관총 · 스코프 황금 서리 저격총 3D 모델) + 4개 성 안뜰 바닥 전시대 8기(`WeaponDisplayStands`, 회전 전시 + 눈송이/Robux 바닥 구매 패드 + `E`키 프롬프트) + `FloorWeaponStandSystem`(장착 시 캐릭터 오른손에 실제 3D 무기 부착) 구현 완료.
* **2026-12-31**: 지하 중앙 허브 눈부심(블룸 백화) 해결 & 좌·우 HUD 버튼 겹침 정리 — 지하 바닥·벽·천장을 차분한 빙하 슬레이트 블루 톤(`Slate`/`Ice`)으로 교체하고 `TunnelSpeedPad`·`UndergroundRefillCrystal`·`TunnelLamp`의 과도한 `Neon`/광량(`Brightness 0.5~0.65`)을 낮춰 시인성 확보; 우상단·좌하단 겹치던 버튼(`소리`, `승리 랭킹`, `타워 상점`, `배낭·무기`)을 우측 전용 열로 깔끔하게 재정렬.
* **2026-12-31**: 성벽 100% 만석 시 자동 제작 대기 & 달리기(Shift) 버그 수정 — `ArenaCraftSystem`에서 24/24 가득 차면 자동 제작 즉시 중지(`자동 틀 · 성벽 가득 참 (대기)`) 후 빈칸 발생 시 자동 재개 + 수동 제작 멈춤(`triggerPlayer` 오타) 수정; `FastActionController`에서 ShiftLock/UI 입력 가로채기 및 서버 속도 변경으로 달리기가 풀리던 문제를 `LeftShift`/`RightShift` 우선 처리 + `Heartbeat` 실시간 동기화로 완전 해결.
* **2026-12-31**: 실총형 3D 무기 리모델링 & 성 건축·PBR 재질 대폭 업그레이드 — `GoldenWeaponFactory`를 M134형 6연장 회전 기관총(모터 하우징·측면 탄통·급탄 슈트·클램프 링 3개·전기톱 손잡이)과 AWM형 전술 서리 저격총(스켈레톤 개머리판·볼트 손잡이·피카티니 레일·머즐 브레이크·고배율 스코프·양각대) 30+ 파츠로 고도화; 4개 성에 측면 성가퀴·석조 버트레스·탑 기단/코벨/따뜻한 조명 창문·출입구 벽등·안뜰 석재 보행로를 추가하고 `Brick`·`Cobblestone`·`ClayRoofTiles`·`Limestone`·`WoodPlanks` PBR 재질 전면 적용.
* **2026-12-31**: Muse 미비 부분 명령서(`docs/GAP-ORDERS.md` 명령 1~6) 반영 — 무료 vs Robux 전투 밸런스 격차 보고서(`roblox/docs/BALANCE-GAP-REPORT.md`), 일일 퀘스트 3종 초록 `받기` 보상 + 7일 출석 유예 보호(`DailyQuestSystem`), 수집 도감 실루엣·퍼센트 진행도·상세 크게 보기 + 오프라인 팝아웃 배너 + 전체 HUD 숨김 사진 모드(`RetentionPanelsHUD`), 첫 30초 3단계 온보딩(`First30sOnboardingUI`, 건너뛰기 포함), 모바일 실기 점검 목록 보고서(`roblox/docs/MOBILE-AUDIT-REPORT.md`) 작성 및 Studio 반영 완료.
* **2026-12-31**: 눈오리 제작대 8기 고급 3D 리모델링(`UpgradeCraftStations.luau`) — 석조 기단·황동 테두리 원목 작업대·하단 눈덩이 보관 선반·쌍기둥 아치 프레스·압력 게이지·유압 피스톤 적용(수동 틀: 황동 핸드 휠 & 왕관 오브 / 자동 틀: 반투명 유리 눈 호퍼 & 네온 서리 동력 코어), 기존 제작 모션 100% 호환 유지.
* **2026-12-31**: Muse 명령 8 깃발 업그레이드 시스템(`FlagUpgradeSystem` + `FlagUpgradeHUD`) 구현 — 5단계 진화(나라→금테두리→별→빛나는 오로라→3D 왕관), 바람 흔들림 애니메이션, 전쟁 승리 영구 리본 누적(패배 시 유지), 개인 문양·디자인 콘테스트 우승 문양 선택, 무료 눈송이 100% 도달 가능 및 보고서(`roblox/docs/FLAG-UPGRADE-REPORT.md`) 작성 완료.
* **2026-12-31**: 글로벌 다국어(전 세계 공용) 대응 적용 — `Localization.luau`(`RobloxLocaleId` 자동 감지: 해외 영문 기본 + 한국어 `ko-kr` 자동 전환, Roblox 공식 자동 번역 호환), 전장 3D 간판(출입구·지하 땅굴·허브·눈 보급·무기 전시대) 글로벌 영문 공용화, 리더보드 초기화 기준을 전 세계 공정 **UTC 00:00**으로 전환.
* **2026-12-31**: 출시 전 단기 로드맵(1~6번) 최종 마무리 완료 — 모바일 44px 미만 버튼·12px 미만 글자(`Fonts<12 count = 0`)·모달 대비(`#4A5573`) 일괄 수정 및 재점검 통과(`MOBILE-AUDIT-REPORT.md`), 일본어(`ja`) 다국어 추가(`EN`/`KO`/`JA`), 글로벌 썸네일·아이콘 시안 3종 제작 및 비교 보고서(`THUMBNAIL-ICON-CONCEPTS.md`, `roblox/docs/assets/thumb_concept_a~c.jpg`) 완료.
* **2026-12-31**: 드래그 조준·힘 조절 & 캐릭터 체력(100 HP)·빙결 KO 구현 — `CharacterHealthSystem` + `CharacterHealthHUD`(100 HP, PvP/타워 대미지, 3초 얼음 큐브 빙결 KO & 본진 리스폰, 벤치 `+25/s`·랜턴 `+15/s`·지하 허브 `+10/s`·자연 `+6/s` 회복) + `FastActionController` 드래그 패드 링·취소 영역(`24px`)·3D 착탄 예상 링(`LandingRing`)·기관총 드래그 연사·저격총 줌·밀기/슬링샷 전환 구현 완료.
* **2026-12-31**: 눈 재장전 상호작용 키(`R`) & 버튼 추가 — `SnowReloadSystem` + 보급존/지하 허브 `[R] ProximityPrompt` + 우하단 원형 `재장전 R` 버튼(`FastActionController`). 본진/지하 허브에서는 `0.35초` 풀 재장전, 일반 전장에서는 `1.0초` 눈 뭉치기(`+5발`) 지원.
* **2026-12-31**: 중앙 하단 탄약 바 · 본진 전용 회복 · 상대 처치 점수 강화 — `CharacterHealthHUD`에 HP 바 바로 아래 `SNOW N / M` 탄약 바(부족 시 `[R] RELOAD` 강조) 통합, `CharacterHealthSystem` 체력 회복을 **자기 본진 성 안뜰 전용**(`+15/s`, 벤치 `+25/s`)으로 제한, 적 플레이어 처치 시 **`+20점`(개인+나라 점수) + `+15 눈송이` + `leaderstats.KO +1`** 부여.
* **2026-12-31**: 달리면서 고속 파워 슬라이딩 액션 고도화(`FastActionController`) — `Shift` 질주 중 `Q`/`Ctrl`/`C` 입력 시 `1.45배` 고속 파워 슬라이딩(`NORMAL 98` / `FAST 124 studs/s`), 슬라이딩 중 `WASD` 방향 커브 조향, 빙결 스피드 링+눈 스프레이 강화, 슬라이딩 도중 `Space` **슬라이드 점프** 추진력 연계 구현.
* **2026-12-31**: 성곽 외곽 방어 타워 시인성 대폭 강화(`DefenseTowerSystem`) — 포탑 위치를 성벽 전면 최외곽 코너(`±36.5, -22`)로 전진 배치하고 벽돌 보루 기둥(`+4.8 studs` 상승) + `1.6배` 대형 포탑(측면 장갑 방패·긴 원통 포신·Lv.3 황금 링/비콘·빈 슬롯 `TOWER SLOT` 표시)으로 업그레이드.
* **2026-12-31**: 성 외곽 보행 가능 순찰로 & 4코너 외곽 보루 타워 구축(`BuildCastleRamparts.luau`) — 4개 성 좌·우·후면 성벽 상단(`Y = 14.2`, 폭 `5.2~5.4`) 전체를 걸어다닐 수 있는 포석 순찰로 + 4모서리 대형 보루 타워(전면 `11.6×11.6`·후면 `10.8×10.8`) + 성 안뜰 좌·우 목재 계단(투명 경사면 콜라이더 포함) 구축, 외곽 탈출 방지 방벽은 바깥쪽 끝(`±39.2`)으로 정렬 유지.
* **2026-12-31**: 불필요 UI 대폭 정리 & 고속 슬라이딩(`LinearVelocity`) 버그 수정 — 중복 기본 체력 바(`CoreGuiType.Health`)·하단 온보딩·조준/속도/전환/사진/밤/나라/무기배지 등 군더더기 버튼을 제거해 3D 전장 시야 확보; 고속 슬라이딩을 구형 `BodyVelocity`에서 최신 **`LinearVelocity(Plane, MaxForce 250,000)` + `AutoRotate=false` + `Q`/`Ctrl`/`C` 입력 우선 처리**로 교체해 질주 중 104 studs/s 고속 슬라이딩 및 슬라이드 점프 완전 정상화.
* **2026-12-31**: 방어 타워 내구도(HP) · 파괴 점수 · 25초 자동 수리 구현(`DefenseTowerSystem` + `SnowballCombatSystem`) — 타워 단계별 내구도(`Lv.1 120 / Lv.2 220 / Lv.3 350 HP`) & 상단 실시간 체력 바, 피격 `+3점`, 파괴 시 폭발 연출 + **`+25/+40/+60점`(개인+나라 점수) + `+20/+35/+50 눈송이`** 지급 후 25초 수리 카운트다운 적용.
* **2026-12-31**: 달리기 모션·이동·슬라이딩 로직 전면 안정화 — `SoundAndJuiceController`에서 `Animator` 트랙을 `0.05x`로 멈추며 다리 모션이 굳던 버그 제거, 서버(`ArenaExtrasSystem`·`DefenseTowerSystem`)의 `WalkSpeed` 직접 덮어쓰기를 `SpeedMod` 속성으로 단일화해 클라-서버 충돌 제거, `FastActionController`에 초기 `Root.C0` 캐싱 + 슬라이딩 중 보행 정지/복구 + `LinearVelocity` 적용 및 4개 스크립트 문법 검증 완료.
* **2026-12-31**: 성곽 외곽 방어 타워 시인성 대폭 강화(`DefenseTowerSystem`) — 포탑 위치를 성벽 전면 최외곽 코너(`±36.5, -22`)로 전진 배치하고 벽돌 보루 기둥(`+4.8 studs` 상승) + `1.6배` 대형 포탑(측면 장갑 방패·긴 원통 포신·Lv.3 황금 링/비콘·빈 슬롯 `TOWER SLOT` 표시)으로 업그레이드.
* **2026-12-31**: 성 외곽 보행 가능 순찰로 & 4코너 외곽 보루 타워 구축(`BuildCastleRamparts.luau`) — 4개 성 좌·우·후면 성벽 상단(`Y = 14.2`, 폭 `5.2~5.4`) 전체를 걸어다닐 수 있는 포석 순찰로 + 4모서리 대형 보루 타워(전면 `11.6×11.6`·후면 `10.8×10.8`) + 성 안뜰 좌·우 목재 계단(투명 경사면 콜라이더 포함) 구축, 외곽 탈출 방지 방벽은 바깥쪽 끝(`±39.2`)으로 정렬 유지.
* **2026-12-31**: 불필요 UI 대폭 정리 & 고속 슬라이딩(`LinearVelocity`) 버그 수정 — 중복 기본 체력 바(`CoreGuiType.Health`)·하단 온보딩·조준/속도/전환/사진/밤/나라/무기배지 등 군더더기 버튼을 제거해 3D 전장 시야 확보; 고속 슬라이딩을 구형 `BodyVelocity`에서 최신 **`LinearVelocity(Plane, MaxForce 250,000)` + `AutoRotate=false` + `Q`/`Ctrl`/`C` 입력 우선 처리**로 교체해 질주 중 104 studs/s 고속 슬라이딩 및 슬라이드 점프 완전 정상화.
* **2026-12-31**: 방어 타워 내구도(HP) · 파괴 점수 · 25초 자동 수리 구현(`DefenseTowerSystem` + `SnowballCombatSystem`) — 타워 단계별 내구도(`Lv.1 120 / Lv.2 220 / Lv.3 350 HP`) & 상단 실시간 체력 바, 피격 `+3점`, 파괴 시 폭발 연출 + **`+25/+40/+60점`(개인+나라 점수) + `+20/+35/+50 눈송이`** 지급 후 25초 수리 카운트다운 적용.
* **2026-12-31**: 달리기 모션·이동·슬라이딩 로직 전면 안정화 — `SoundAndJuiceController`에서 `Animator` 트랙을 `0.05x`로 멈추며 다리 모션이 굳던 버그 제거, 서버(`ArenaExtrasSystem`·`DefenseTowerSystem`)의 `WalkSpeed` 직접 덮어쓰기를 `SpeedMod` 속성으로 단일화해 클라-서버 충돌 제거, `FastActionController`에 초기 `Root.C0` 캐싱 + 슬라이딩 중 보행 정지/복구 + `LinearVelocity` 적용 및 4개 스크립트 문법 검증 완료.
