import React, { useState } from "react";
import { ScrollView, StyleSheet, Text, TouchableOpacity, View } from "react-native";
// @ts-ignore plain JS logic layer
import { NATIONS } from "../game/logic.mjs";
import { COLORS, NATION_THEMES, NationId, QUIZ_QUESTIONS } from "./theme";

interface Props {
  onSelectNation: (nationId: NationId) => void;
}

const NATION_ORDER: NationId[] = ["duck", "bear", "cat", "penguin"];

export function NationSelectScreen({ onSelectNation }: Props) {
  const [step, setStep] = useState<"quiz" | "pick">("quiz");
  const [qIndex, setQIndex] = useState(0);
  const [scores, setScores] = useState<Record<NationId, number>>({
    duck: 0,
    bear: 0,
    cat: 0,
    penguin: 0,
  });
  const [recommended, setRecommended] = useState<NationId | null>(null);
  const [selected, setSelected] = useState<NationId>("duck");

  const handleAnswer = (nation: NationId) => {
    const nextScores = { ...scores, [nation]: scores[nation] + 1 };
    setScores(nextScores);
    if (qIndex + 1 < QUIZ_QUESTIONS.length) {
      setQIndex(qIndex + 1);
    } else {
      const best = NATION_ORDER.reduce((a, b) => (nextScores[b] > nextScores[a] ? b : a), "duck");
      setRecommended(best);
      setSelected(best);
      setStep("pick");
    }
  };

  if (step === "quiz") {
    const q = QUIZ_QUESTIONS[qIndex];
    return (
      <ScrollView contentContainerStyle={styles.container}>
        <Text style={styles.kicker}>❄️ 눈오리 성 입국 심사 ({qIndex + 1}/{QUIZ_QUESTIONS.length})</Text>
        <Text style={styles.title}>나에게 어울리는{"\n"}겨울 나라 찾기</Text>
        <View style={styles.progressTrack}>
          <View style={[styles.progressFill, { width: `${((qIndex + 1) / QUIZ_QUESTIONS.length) * 100}%` }]} />
        </View>

        <View style={styles.quizCard}>
          <Text style={styles.question}>{q.question}</Text>
          <View style={styles.optionList}>
            {q.options.map((opt, idx) => (
              <TouchableOpacity
                key={idx}
                style={styles.optionBtn}
                activeOpacity={0.8}
                onPress={() => handleAnswer(opt.nation)}
              >
                <Text style={styles.optionText}>{opt.label}</Text>
              </TouchableOpacity>
            ))}
          </View>
        </View>

        <TouchableOpacity style={styles.skipBtn} onPress={() => setStep("pick")}>
          <Text style={styles.skipText}>질문 건너뛰고 나라 바로 고르기 →</Text>
        </TouchableOpacity>
      </ScrollView>
    );
  }

  const activeTheme = NATION_THEMES[selected];
  const activeNation = NATIONS[selected];

  return (
    <ScrollView contentContainerStyle={styles.container}>
      <Text style={styles.kicker}>🏰 소속 나라 선택</Text>
      <Text style={styles.title}>어느 나라에{"\n"}성을 세울까요?</Text>
      {recommended && (
        <View style={[styles.recommendBanner, { backgroundColor: NATION_THEMES[recommended].softBg, borderColor: NATION_THEMES[recommended].border }]}>
          <Text style={[styles.recommendText, { color: NATION_THEMES[recommended].primary }]}>
            ✨ 성격 질문 결과: {NATION_THEMES[recommended].emoji} {NATIONS[recommended].name}을 추천해요!
          </Text>
        </View>
      )}

      <View style={styles.nationList}>
        {NATION_ORDER.map((id) => {
          const theme = NATION_THEMES[id];
          const nation = NATIONS[id];
          const isSelected = selected === id;
          const isRec = recommended === id;
          return (
            <TouchableOpacity
              key={id}
              activeOpacity={0.85}
              onPress={() => setSelected(id)}
              style={[
                styles.nationCard,
                {
                  backgroundColor: isSelected ? theme.softBg : COLORS.card,
                  borderColor: isSelected ? theme.border : COLORS.line,
                  borderWidth: isSelected ? 2 : 1,
                },
              ]}
            >
              <View style={styles.nationHeader}>
                <View style={[styles.avatar, { backgroundColor: theme.accentBg }]}>
                  <Text style={styles.avatarEmoji}>{theme.emoji}</Text>
                </View>
                <View style={styles.nationMeta}>
                  <View style={styles.nameRow}>
                    <Text style={styles.nationName}>{nation.name}</Text>
                    {isRec && (
                      <View style={[styles.recChip, { backgroundColor: theme.border }]}>
                        <Text style={styles.recChipText}>추천</Text>
                      </View>
                    )}
                  </View>
                  <Text style={[styles.nationRole, { color: theme.primary }]}>{theme.role}</Text>
                </View>
              </View>
              <Text style={styles.mascotLine}>“{theme.mascotLine}”</Text>
              <View style={styles.bonusPill}>
                <Text style={styles.bonusText}>🎁 {theme.bonusText}</Text>
              </View>
            </TouchableOpacity>
          );
        })}
      </View>

      <TouchableOpacity
        style={[styles.confirmBtn, { backgroundColor: activeTheme.primary }]}
        activeOpacity={0.85}
        onPress={() => onSelectNation(selected)}
      >
        <Text style={styles.confirmText}>
          {activeTheme.emoji} {activeNation.name}으로 시작하기
        </Text>
      </TouchableOpacity>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    paddingHorizontal: 20,
    paddingTop: 56,
    paddingBottom: 40,
  },
  kicker: {
    fontSize: 13,
    fontWeight: "700",
    color: COLORS.iceBlue,
    marginBottom: 8,
  },
  title: {
    fontSize: 28,
    fontWeight: "800",
    color: COLORS.ink,
    lineHeight: 36,
    marginBottom: 16,
  },
  progressTrack: {
    height: 8,
    borderRadius: 99,
    backgroundColor: "#DCE7F5",
    overflow: "hidden",
    marginBottom: 20,
  },
  progressFill: {
    height: "100%",
    backgroundColor: COLORS.iceBlue,
    borderRadius: 99,
  },
  quizCard: {
    backgroundColor: COLORS.card,
    borderRadius: 24,
    padding: 20,
    shadowColor: "#4A6FA5",
    shadowOpacity: 0.08,
    shadowRadius: 16,
    elevation: 3,
  },
  question: {
    fontSize: 18,
    fontWeight: "700",
    color: COLORS.ink,
    lineHeight: 26,
    marginBottom: 18,
  },
  optionList: {
    gap: 10,
  },
  optionBtn: {
    backgroundColor: "#F5F9FF",
    borderWidth: 1,
    borderColor: "#DCE7F5",
    borderRadius: 16,
    paddingVertical: 14,
    paddingHorizontal: 16,
  },
  optionText: {
    fontSize: 15,
    fontWeight: "600",
    color: COLORS.ink,
  },
  skipBtn: {
    marginTop: 20,
    alignItems: "center",
    padding: 10,
  },
  skipText: {
    fontSize: 14,
    fontWeight: "600",
    color: COLORS.muted,
  },
  recommendBanner: {
    borderWidth: 1,
    borderRadius: 14,
    paddingVertical: 10,
    paddingHorizontal: 14,
    marginBottom: 14,
  },
  recommendText: {
    fontSize: 13,
    fontWeight: "700",
  },
  nationList: {
    gap: 12,
    marginBottom: 20,
  },
  nationCard: {
    borderRadius: 20,
    padding: 16,
    shadowColor: "#4A6FA5",
    shadowOpacity: 0.06,
    shadowRadius: 10,
    elevation: 2,
  },
  nationHeader: {
    flexDirection: "row",
    alignItems: "center",
    marginBottom: 10,
  },
  avatar: {
    width: 48,
    height: 48,
    borderRadius: 16,
    alignItems: "center",
    justifyContent: "center",
    marginRight: 12,
  },
  avatarEmoji: {
    fontSize: 26,
  },
  nationMeta: {
    flex: 1,
  },
  nameRow: {
    flexDirection: "row",
    alignItems: "center",
    gap: 8,
  },
  nationName: {
    fontSize: 18,
    fontWeight: "800",
    color: COLORS.ink,
  },
  recChip: {
    borderRadius: 99,
    paddingHorizontal: 8,
    paddingVertical: 2,
  },
  recChipText: {
    color: "#FFFFFF",
    fontSize: 11,
    fontWeight: "800",
  },
  nationRole: {
    fontSize: 13,
    fontWeight: "700",
    marginTop: 2,
  },
  mascotLine: {
    fontSize: 13,
    color: COLORS.muted,
    lineHeight: 19,
    marginBottom: 10,
  },
  bonusPill: {
    backgroundColor: "rgba(255,255,255,0.8)",
    borderRadius: 10,
    paddingVertical: 6,
    paddingHorizontal: 10,
  },
  bonusText: {
    fontSize: 12,
    fontWeight: "700",
    color: COLORS.ink,
  },
  confirmBtn: {
    borderRadius: 18,
    paddingVertical: 16,
    alignItems: "center",
    shadowColor: "#1A2742",
    shadowOpacity: 0.14,
    shadowRadius: 12,
    elevation: 4,
  },
  confirmText: {
    color: "#FFFFFF",
    fontSize: 16,
    fontWeight: "800",
  },
});
