# 눈오리 성 Unity 프로젝트

실시간 3D 버전. 모든 장면과 오브젝트를 코드로 생성하므로
에디터에서 손으로 배치할 것이 없다. Muse가 스크립트를 푸시하면
그대로 게임이 바뀐다.

## 여는 법
1. Unity Hub에서 이 폴더를 프로젝트로 열기 (Unity 6000.0.x)
2. 메뉴 SnowDuck > Setup Project 실행 (Main 씬 자동 생성)
3. Play 버튼

## 구조
- Assets/Scripts/Core: 나라, 틀, 시즌 데이터
- Assets/Scripts/World: Bootstrap(장면 생성), 캐릭터 공장, 성, 이펙트, 눈 내리기
- Assets/Scripts/Battle: 전투 연출 (눈덩이 궤적, 피격, 넘어짐)
- Assets/Editor: 씬 자동 생성과 빌드 스크립트

## 자동화
- Muse: C# 스크립트 작성과 푸시, 로직 테스트
- GitHub Actions: 푸시마다 Android 빌드 (game-ci)
  - 필요한 시크릿: UNITY_LICENSE, UNITY_EMAIL, UNITY_PASSWORD
  - 라이선스 파일은 Unity 개인 라이선스 활성화로 발급
- Lee: Unity에서 Play 확인, 아트 방향 피드백, 스토어 출시
