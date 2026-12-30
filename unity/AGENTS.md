# Snow Duck Castle - Agent Instructions

이 파일은 Antigravity, Cursor 등 코딩 에이전트가 읽는 프로젝트 규칙이다.

## 프로젝트
- Unity 6000.7.1f1, URP, 실시간 3D 눈오리 성 만들기 게임
- 모든 장면과 오브젝트는 코드로 생성한다. 씬에 수동 배치하지 않는다
- 진입점: Assets/Scripts/World/Bootstrap.cs

## 역할 경계
- Muse 담당: Assets/Scripts 전체 C# 코드, 게임 로직, 이펙트
- Antigravity 담당: UI 레이아웃 시안, 폰트, 아트 검수, 문서
- Antigravity가 C#을 수정할 때는 Muse 담당 파일과 충돌하지 않게
  브랜치 ui/antigravity 에서 작업한다

## 아트 규칙
- 로우폴리 클레이 스타일, 파스텔 색, 이모지 금지
- 재질은 Materials.cs 공장만 사용한다
- UI는 docs/UI-GUIDELINE.md 원칙을 따른다

## 금지
- AI 생성 이미지를 검수 없이 추가하지 않는다
- 카드형 UI와 상시 안내 박스를 만들지 않는다
- 패키지 버전을 임의로 바꾸지 않는다 (URP 17.7.0 고정)
