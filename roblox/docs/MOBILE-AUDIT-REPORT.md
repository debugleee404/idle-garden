# 모바일 실기 점검 목록 보고서 (명령 6 — 수정 전 점검)

작성일: 2026-12-31  
원칙: 명령 6 지시에 따라 **바로 수정하지 않고 점검 목록을 먼저 보고**합니다.

---

## 1. 터치 영역 44px 미만 버튼 목록
| 스크립트 | 버튼 이름 | 현재 크기 | 권장 수정 |
|---|---|---|---|
| `EquipmentShopHUD` | `bagSnowBtn` / `bagRobuxBtn` | 높이 `42px` | 높이 `44px` 이상 |
| `EquipmentShopHUD` | `btnA` / `btnB` (무기 해금·장착) | `96×42px`, `94×42px` | `96×44px` 이상 |
| `First30sOnboardingUI` | `skipBtn` (`건너뛰기`) | `82×32px` | `88×44px` |
| `RetentionPanelsHUD` | 퀘스트/출석 탭 버튼 | 높이 `34px` | 탭 바 `52px` (버튼 `44px`) |

## 2. 작은 글자 (`12px` 미만) & 흰 배경 가독성 점검
| 스크립트 | 위치 | 현재 상태 | 권장 수정 |
|---|---|---|---|
| `CastleCompletionHUD` | 성벽 완성도 보조 라벨 | `TextSize = 11` | `12~13px` |
| `EquipmentShopHUD` | `weaponBadge` / 무기 설명 | `TextSize = 11` | `12px` 이상 |
| `LeaderboardHUD` | 하단 동기화 상태 문구 | `TextSize = 11` | `12px` |
| `RetentionPanelsHUD` | 출석 상태 / 도감 부제 | `TextSize = 11` | `12px` |
| 모달 공통 (`MUTED` 색) | 흰 모달 위 보조 설명 (`#6C7690`) | 야외 밝은 화면 대비 약간 약함 | 진한 슬레이트 `#4A5573`으로 명도 대비 강화 |

## 3. 모바일 프레임 · 발열 리소스 실측
| 항목 | 실측치 | 모바일 안전 기준 | 판정 |
|---|---:|---|---|
| `Workspace` 총 `BasePart` 수 | `2,460개` | `5,000개` 이하 권장 | ✅ 양호 |
| 상시 `PointLight` 수 | `13개` | `20개` 이하 권장 | ✅ 양호 |
| 상시 `Highlight` 수 | `0개` (Lv.3 얼음 한정 부착) | Roblox 상한 `31개` | ✅ 양호 |

> 승인해 주시면 위 1·2번 항목을 일괄 수정하고 재점검하겠습니다.
