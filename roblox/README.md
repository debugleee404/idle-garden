# 눈오리 성 — Roblox 프로젝트

기획서: [`../docs/ROBLOX-PLAN.md`](../docs/ROBLOX-PLAN.md)  
개발 지시문: [`../docs/ROBLOX-ANTIGRAVITY-PLAN.md`](../docs/ROBLOX-ANTIGRAVITY-PLAN.md)

## 개발 방식
* **Roblox 공식 Studio MCP 서버**(`%LOCALAPPDATA%\Roblox\mcp.bat` → `StudioMCP.exe`)를 Antigravity(`~/.gemini/config/mcp_config.json`)에 연결해 Roblox Studio 씬을 직접 읽고 조작·플레이테스트합니다.
* 각 단계의 Luau 스크립트 백업과 진행 기록은 이 `roblox/` 폴더 아래에 커밋해 Muse와 공유합니다.

## 폴더 구조 (예정)
* `roblox/PROGRESS.md` — 0~8단계 진행 현황 및 검증 로그
* `roblox/src/ServerScriptService/` — 서버 검증, 성 그리드, 제작 타이머, 전투 판정, DataStore
* `roblox/src/ReplicatedStorage/` — 공용 데이터(나라·틀·밸런스) 및 RemoteEvent 정의
* `roblox/src/StarterPlayerScripts/` — 클라이언트 새총 조준, UI, 파티클/이펙트

## Studio MCP 연결 체크리스트
1. **Roblox Studio** 실행 후 프로젝트(Baseplate 또는 눈오리 성 place) 열기
2. **Assistant** 패널 → **`...` (Settings)** → **MCP Servers** → **Enable Studio as MCP server** 켜기
3. Antigravity에서 **Plugins > Installed > MCP Servers**에서 `roblox-studio` 서버 연결 확인(필요 시 새로고침 또는 재시작)
4. 읽기 테스트: *"Workspace에 무엇이 있는지 목록을 보여줘"*
