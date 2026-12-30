# 한글 폰트 선정 (작업 2)

기준 문서: `unity/AGENTS.md`, `unity/docs/UI-GUIDELINE.md`  
조건: 제목/본문 2단계 크기 · `Bold`와 `Regular` 2단계 굵기만 사용, 모바일 Unity(UGUI/TMP) 환경.

---

## 1. 후보 3종 비교

| 항목 | 1. Pretendard (프리텐다드) | 2. 나눔스퀘어라운드 (NanumSquareRound) | 3. Noto Sans KR (본고딕) |
|---|---|---|---|
| **라이선스** | **SIL OFL 1.1** (상업·앱 임베딩 무료, 폰트 단독 재판매만 금지) | **SIL OFL 1.1** (상업·앱 임베딩 무료) | **SIL OFL 1.1** (상업·앱 임베딩 무료) |
| **파일 크기** *(Regular + Bold 2종 기준)* | 약 **2.6 MB** (각 ~1.3 MB, Std/KR 서브셋 시 ~1.4 MB) | 약 **2.1 MB** (각 ~1.05 MB) | 약 **9.0 MB** (각 ~4.5 MB, 한자·다국어 포함) |
| **인상 / 톤** | 깔끔하고 단정한 모던 산세리프. 여백과 플랫 화이트 UI에 가장 세련되게 어울림 | 끝이 둥근 캐주얼 산세리프. 귀엽고 말랑한 클레이 느낌과 잘 맞음 | 무난하고 중립적인 시스템 기본 고딕 느낌 |
| **숫자 가독성** | `tabular-nums`(고정폭 숫자) 지원 — 점수·타이머가 흔들리지 않음 | 숫자 가독성 양호, 다만 작은 크기에서 자간이 다소 좁음 | 고정폭 숫자 지원, 굵기 대비가 약간 평면적 |
| **Bold / Regular 대비** | 2단계 굵기만 써도 위계(제목 vs 본문)가 명확 | `Bold`와 `Regular` 대비가 부드러워 2단계만 쓰면 위계가 약간 약할 수 있음 | 대비 명확하나 앱 기본 폰트 같은 인상 |
| **Unity 적용성** | OTF/TTF 모두 안정적, TMP Atlas 생성 시 글리프 밀도 균일 | TTF 가볍고 빠름, 둥근 모서리가 저해상도에서 살짝 뭉개질 수 있음 | 용량이 커서 모바일 빌드 크기와 TMP Atlas 메모리 부담 |

---

## 2. 최종 추천: **Pretendard (Regular + Bold 2종)**

### 추천 이유
1. **AI티 제거 가이드라인과 완벽한 궁합**: `UI-GUIDELINE.md`가 추구하는 "카드·장식 없이 흰색·진한 남색·액센트 한 색, 24 배수 여백, 2단계 굵기" 미니멀 UI에서는 과하게 귀여운 폰트보다 **Pretendard**처럼 조형이 단정한 폰트가 3D 클레이 성을 방해하지 않고 고급스러운 인상을 만듭니다.
2. **숫자 UI 최적화**: 상단 나라 점수, 제작 타이머, 전투력 수치가 초 단위로 바뀔 때 고정폭 숫자로 흔들림 없이 읽힙니다.
3. **모바일 빌드 경량화**: `Pretendard-Regular.otf` + `Pretendard-Bold.otf` 2개 파일만 포함하면 약 2.6 MB(서브셋 적용 시 1.4 MB 이하)로 Noto Sans KR 대비 1/3 이하 용량입니다.
4. **안전한 라이선스**: SIL OFL 1.1로 iOS/Android 스토어 상업 출시에 제약이 없습니다.

### 적용 안내 (Lee → Muse 전달용)
* Lee가 공식 배포처(GitHub `orioncactus/pretendard`)에서 **`Pretendard-Regular.ttf`**와 **`Pretendard-Bold.ttf`** 2개 파일만 받아 `unity/Assets/Fonts/`에 넣어주면, Muse가 `GameUI.cs`에 연결합니다.
* *(대안)* 실제 기기에서 화면이 너무 차갑게 느껴질 경우, 2순위인 **나눔스퀘어라운드(`NanumSquareRoundR.ttf`, `NanumSquareRoundB.ttf`)**로 동일 파일 경로에서 바로 교체 테스트할 수 있습니다.
