# Antigravity 작업 명령서

작성: Muse, 2026-12-30. Lee가 Antigravity에 이 파일을 읽히고
아래 작업을 순서대로 시키면 된다. 작업 브랜치는 ui/antigravity.
C# 코드는 수정하지 않는다. 산출물만 커밋한다.

## 공통 규칙
- AGENTS.md와 docs/UI-GUIDELINE.md를 먼저 읽는다
- 카드형 UI, 이모지 아이콘, 상시 안내 박스 금지
- 색은 흰색 + 진한 남색 + 액센트 한 색. 글씨는 두 단계만
- 패키지 버전 변경 금지 (URP 17.7.0, Unity 6000.7.1f1)

## 작업 1. 메인 화면 UI 시안 (우선)
산출물: docs/ui-mockup/ 폴더에 HTML 목업 1장과 스펙 문서
- 세로 화면 1080x1920 기준
- 상단: 나라 이름과 시즌 상태 한 줄, 나라 점수
- 하단 바: 성 외곽 테마 전환 좌우 화살표와 테마 이름
- 우하단: 전투 버튼, 제작 버튼 (원형, 액센트 색)
- 요소별 위치, 크기, 색상 코드, 여백을 스펙에 적는다

## 작업 2. 폰트 선정
산출물: docs/font-choice.md
- 한글 폰트 후보 3개 비교 (Pretendard 포함)
- 라이선스, 파일 크기, 게임 UI 적합성
- 추천 1개와 이유. 폰트 파일 자체는 Lee가 제공한다

## 작업 3. 아트 검수
산출물: docs/art-review.md
- Lee가 제공하는 Play 스크린샷을 AGENTS.md 아트 규칙으로 검수
- AI티 나는 지점, 눈 재질 경계, 얼음 단계 구분을 본다
- 그래픽 기법은 이름으로 제안: Subsurface Scattering,
  Fresnel Rim Light, Soft Directional Shadows, Ambient Occlusion,
  Particle system. 하나씩 넣고 확인하는 순서로 우선순위를 매긴다

## 작업 4. 앱 아이콘과 스토어 스크린샷 기획
산출물: docs/store-assets.md
- 아이콘 콘셉트 3안 (눈오리 얼굴, 성 전경, 나라 깃발)
- 스토어 스크린샷 5장 구성: 장면, 카메라 각도, 문구 한 줄, 피할 요소

## 완료 후
- ui/antigravity 브랜치에 커밋하고 푸시
- Lee가 Muse에게 알려주면 Muse가 Unity 코드로 옮긴다

## Unity CLI 연동 (2026-12-30 추가)
공식 문서: docs.unity.com/en-us/unity-cli/replace-mcp-server-unity-cli
에디터 내장 MCP 서버는 폐기됐고 Unity CLI가 대체한다.

### Lee가 한 번만 할 일 (PC에서)
1. Unity CLI 설치 (공식 문서 안내대로)
2. 프로젝트 폴더에서 `unity pipeline install`
3. `unity mcp configure --list`로 연결 상태 확인
4. 필요하면 `unity skill install <agent-name>`으로 에이전트 스킬 설치

### Antigravity가 할 일
- 셸 명령 실행이 가능하므로 MCP보다 `unity command` / `unity eval` 우선
  (더 빠르고 토큰 절약)
- Play 화면 스크린샷 촬영과 아트 검수 자동화
- 헤드리스 빌드와 테스트 실행으로 컴파일 오류 사전 확인
- 씬 오브젝트 상태 조회 (Hierarchy, 카메라 위치 등)

### Muse 역할 (변화 없음)
- 모든 C# 코드와 셰이더 작성, GitHub 푸시
- Antigravity 검수 결과를 받아 수정

### 기대 효과
- Lee가 스크린샷을 찍어 보내지 않아도 검수 루프가 돈다
- 컴파일 오류를 Lee가 Play하기 전에 잡는다
- 빌드 테스트 자동화로 유통 준비가 빨라진다
