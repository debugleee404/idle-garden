export type NationId = "duck" | "bear" | "cat" | "penguin";

export interface NationTheme {
  id: NationId;
  emoji: string;
  primary: string;
  softBg: string;
  accentBg: string;
  border: string;
  castleTitle: string;
  role: string;
  bonusText: string;
  mascotLine: string;
}

export const NATION_THEMES: Record<NationId, NationTheme> = {
  duck: {
    id: "duck",
    emoji: "🐥",
    primary: "#D99B00",
    softBg: "#FFF9E6",
    accentBg: "#FFE89E",
    border: "#F5C542",
    castleTitle: "연못과 다리의 밝은 성",
    role: "물량전 · 빠른 제작",
    bonusText: "제작 속도 +20% · 물 뿌리기 +30%",
    mascotLine: "부지런히 눈오리를 찍어 황금빛 연못 성을 가득 채워요!",
  },
  bear: {
    id: "bear",
    emoji: "🐻",
    primary: "#8C5835",
    softBg: "#FAF2EB",
    accentBg: "#EAD5C3",
    border: "#A9744F",
    castleTitle: "통나무와 돌의 산장 성",
    role: "방어전 · 튼튼한 성벽",
    bonusText: "성 내구도 +30% · 눈싸움 방어 특화",
    mascotLine: "어떤 눈덩이도 끄떡없는 포근하고 단단한 산장 성을 지어요.",
  },
  cat: {
    id: "cat",
    emoji: "🐱",
    primary: "#7454B8",
    softBg: "#F4F0FD",
    accentBg: "#DFD3FA",
    border: "#9B7ED9",
    castleTitle: "지붕과 골목의 아기자기한 성",
    role: "기습전 · 높은 명중률",
    bonusText: "명중률·회피 +15% · 기습 공격 특화",
    mascotLine: "지붕 위에서 톡! 한 방에 상대 눈오리를 날려버리자냥.",
  },
  penguin: {
    id: "penguin",
    emoji: "🐧",
    primary: "#2F86C1",
    softBg: "#EAF6FF",
    accentBg: "#C9E8FD",
    border: "#6FB7E9",
    castleTitle: "얼음과 오로라의 극지 성",
    role: "수집·특수전 · 오래가는 얼음",
    bonusText: "희귀 확률 +10% · 얼음 녹는 속도 40% 감소",
    mascotLine: "오로라 아래 반짝이는 얼음 성은 쉽게 녹지 않아요!",
  },
};

export interface MoldVisual {
  emoji: string;
  tierLabel: string;
  tierColor: string;
  tierBg: string;
  desc: string;
}

export const MOLD_VISUALS: Record<string, MoldVisual> = {
  duck: {
    emoji: "🦆",
    tierLabel: "기본",
    tierColor: "#3D6B99",
    tierBg: "#E6F1FC",
    desc: "겨울의 정석! 동글동글 기본 눈오리",
  },
  rabbit: {
    emoji: "🐰",
    tierLabel: "기본",
    tierColor: "#3D6B99",
    tierBg: "#E6F1FC",
    desc: "쫑긋한 귀가 매력적인 눈토끼",
  },
  bear: {
    emoji: "🧸",
    tierLabel: "중급",
    tierColor: "#8C5835",
    tierBg: "#F7EAE0",
    desc: "듬직하게 성벽을 지키는 눈곰",
  },
  cat: {
    emoji: "🐱",
    tierLabel: "중급",
    tierColor: "#7454B8",
    tierBg: "#EFE8FC",
    desc: "새침한 표정의 눈고양이",
  },
  penguin: {
    emoji: "🐧",
    tierLabel: "중급",
    tierColor: "#2F86C1",
    tierBg: "#E1F3FF",
    desc: "추울수록 신나는 극지 눈펭귄",
  },
  snowman: {
    emoji: "⛄",
    tierLabel: "고급",
    tierColor: "#0F7B6C",
    tierBg: "#DEF7F2",
    desc: "목도리를 두른 든든한 왕 눈사람",
  },
  "gold-duck": {
    emoji: "🌟",
    tierLabel: "희귀",
    tierColor: "#B77900",
    tierBg: "#FFF3CC",
    desc: "눈밭에서 빛나는 전설의 황금 오리",
  },
};

export const ICE_STAGES = [
  { level: 0, label: "눈", bg: "#FFFFFF", border: "#DCE7F5", badge: null },
  { level: 1, label: "얇은 얼음", bg: "#E7F4FF", border: "#9AD0F5", badge: "💧1" },
  { level: 2, label: "얼음벽", bg: "#CFEAFF", border: "#5AAEEB", badge: "🧊2" },
  { level: 3, label: "두꺼운 얼음", bg: "#B2DCFF", border: "#2684D6", badge: "💎3" },
];

export interface QuizQuestion {
  question: string;
  options: { label: string; nation: NationId }[];
}

export const QUIZ_QUESTIONS: QuizQuestion[] = [
  {
    question: "눈이 펑펑 내리는 아침, 가장 먼저 하고 싶은 일은?",
    options: [
      { label: "눈오리 집게 들고 나가 잔뜩 찍어두기", nation: "duck" },
      { label: "따뜻한 코코아와 함께 튼튼한 눈성 쌓기", nation: "bear" },
      { label: "친구 몰래 눈덩이 만들어 깜짝 기습!", nation: "cat" },
      { label: "반짝이는 고드름과 예쁜 눈결정 모으기", nation: "penguin" },
    ],
  },
  {
    question: "내가 꿈꾸는 겨울 성의 분위기는?",
    options: [
      { label: "햇살이 비치는 밝고 활기찬 연못 성", nation: "duck" },
      { label: "벽난로가 떠오르는 포근한 통나무 산장 성", nation: "bear" },
      { label: "비밀 통로와 지붕이 많은 아기자기한 성", nation: "cat" },
      { label: "밤하늘 오로라가 펼쳐지는 신비한 얼음 성", nation: "penguin" },
    ],
  },
  {
    question: "주말 눈싸움 전쟁에서 나의 스타일은?",
    options: [
      { label: "압도적인 물량으로 밀어붙이기", nation: "duck" },
      { label: "단단한 얼음벽으로 끝까지 버티기", nation: "bear" },
      { label: "정확한 한 방으로 핵심만 노리기", nation: "cat" },
      { label: "희귀 눈오리와 얼음 버프로 우아하게 승리", nation: "penguin" },
    ],
  },
];

export function formatDuration(ms: number): string {
  const sec = Math.max(0, Math.ceil(ms / 1000));
  const h = Math.floor(sec / 3600);
  const m = Math.floor((sec % 3600) / 60);
  const s = sec % 60;
  if (h > 0) return `${h}시간 ${m}분`;
  if (m > 0) return `${m}분 ${s.toString().padStart(2, "0")}초`;
  return `${s}초`;
}

export const COLORS = {
  skyBg: "#EEF4FB",
  card: "#FFFFFF",
  ink: "#1A2742",
  muted: "#607294",
  line: "#DDE7F5",
  iceBlue: "#4AA3E8",
  success: "#2BA878",
  warn: "#E89B2D",
};
