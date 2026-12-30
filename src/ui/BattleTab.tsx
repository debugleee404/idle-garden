import React, { useMemo, useState } from "react";
import { ScrollView, StyleSheet, Text, TouchableOpacity, View } from "react-native";
// @ts-ignore plain JS logic layer
import { NATIONS, castlePower, newGame, placeDuck, seasonPhase, simulateBattle, sprayWater } from "../game/logic.mjs";
import { COLORS, NATION_THEMES, NationId, NationTheme } from "./theme";
import { BattleScene } from "./BattleScene";

interface Props {
  state: any;
  now: number;
  nationTheme: NationTheme;
  onBattleWin?: (score: number) => void;
}

const PHASE_INFO: Record<string, { title: string; desc: string; bg: string; color: string }> = {
  build: {
    title: "🏗️ 월~목: 건설 기간",
    desc: "오리를 제작하고 성벽에 물을 뿌려 주말 눈싸움을 준비하세요!",
    bg: "#EAF6FF",
    color: "#246FA6",
  },
  preview: {
    title: "📢 금요일: 전쟁 예고",
    desc: "상대 나라가 공개되었습니다. 마지막 얼음 강화를 잊지 마세요!",
    bg: "#FFF5E0",
    color: "#B77900",
  },
  war: {
    title: "⛄ 토~일: 눈싸움 전쟁 기간",
    desc: "상대 성에 눈덩이를 던져 나라 점수를 쌓아보세요!",
    bg: "#FDECEC",
    color: "#C44545",
  },
};

const DAYS = ["월", "화", "수", "목", "금", "토", "일"];

function buildMockOpponent(nationId: NationId, duckCount: number, iceLevel: number, now: number) {
  let opp: any = newGame(nationId, now);
  opp = {
    ...opp,
    ducks: Array.from({ length: duckCount }, () => ({ moldId: "duck", design: {}, craftedAt: now })),
  };
  for (let i = 0; i < duckCount; i++) {
    const col = i % 6;
    const row = Math.floor(i / 6);
    opp = placeDuck(opp, i, col, row);
    for (let lv = 0; lv < iceLevel; lv++) {
      opp = sprayWater(opp, col, row, now);
    }
  }
  return opp;
}

export function BattleTab({ state, now, nationTheme, onBattleWin }: Props) {
  const phase = seasonPhase();
  const phaseInfo = PHASE_INFO[phase] || PHASE_INFO.build;
  const [lastResult, setLastResult] = useState<{
    opponentName: string;
    knocked: number;
    score: number;
  } | null>(null);
  const [totalScore, setTotalScore] = useState(0);
  const [battle, setBattle] = useState<{ rivalId: NationId; ducks: number; knocked: number; key: number } | null>(null);

  const rivals = useMemo(() => {
    const others = (["duck", "bear", "cat", "penguin"] as NationId[]).filter((n) => n !== state.nationId);
    return [
      { id: others[0], label: "초보 성채", ducks: 6, ice: 0 },
      { id: others[1], label: "얼음 요새", ducks: 10, ice: 1 },
      { id: others[2], label: "단단한 왕성", ducks: 14, ice: 2 },
    ].map((cfg) => ({
      ...cfg,
      state: buildMockOpponent(cfg.id, cfg.ducks, cfg.ice, now),
    }));
  }, [state.nationId, now]);

  const handleAttack = (rival: { id: NationId; label: string; ducks: number; ice: number; state: any }) => {
    const res = simulateBattle(state, rival.state, 10, Math.random, now);
    setLastResult({
      opponentName: `${NATIONS[rival.id].name} · ${rival.label}`,
      knocked: res.knocked,
      score: res.score,
    });
    setTotalScore((prev) => prev + res.score);
    setBattle({ rivalId: rival.id, ducks: rival.ducks, knocked: res.knocked, key: Date.now() });
    onBattleWin?.(res.score);
  };

  const myNation = NATIONS[nationTheme.id];

  return (
    <ScrollView contentContainerStyle={styles.container}>
      {/* Season Cycle Card */}
      <View style={[styles.phaseCard, { backgroundColor: phaseInfo.bg }]}>
        <Text style={[styles.phaseTitle, { color: phaseInfo.color }]}>{phaseInfo.title}</Text>
        <Text style={styles.phaseDesc}>{phaseInfo.desc}</Text>
        <View style={styles.weekRow}>
          {DAYS.map((d, idx) => {
            const isWar = idx >= 5;
            const isPre = idx === 4;
            return (
              <View
                key={d}
                style={[
                  styles.dayPill,
                  isWar ? styles.dayWar : isPre ? styles.dayPreview : styles.dayBuild,
                ]}
              >
                <Text style={styles.dayText}>{d}</Text>
              </View>
            );
          })}
        </View>
      </View>

      {/* My Nation War Summary */}
      <View style={[styles.myWarCard, { borderColor: nationTheme.border }]}>
        <Text style={styles.myWarTitle}>
          {nationTheme.emoji} {myNation.name} 기여 점수: {totalScore}점
        </Text>
        <Text style={styles.myWarSub}>
          내 성 전투력 {castlePower(state, now)} · 명중 보정 {Math.round(myNation.accuracy * 100)}%
        </Text>
      </View>

      {/* Battle Result Banner */}
      {lastResult && (
        <View style={styles.resultCard}>
          <Text style={styles.resultTitle}>🎯 눈싸움 결과 ({lastResult.opponentName})</Text>
          <Text style={styles.resultBody}>
            눈덩이 10개를 던져 눈오리 <Text style={styles.resultHighlight}>{lastResult.knocked}마리</Text>를 무너뜨렸어요!
          </Text>
          <Text style={styles.resultScore}>나라 점수 +{lastResult.score}점 획득 ✨</Text>
        </View>
      )}

      {battle && (
        <BattleScene
          attackerMold={state.ducks[0]?.moldId || "duck"}
          attackerScarf={nationTheme.primary}
          defenderMold="duck"
          defenderScarf={NATION_THEMES[battle.rivalId].primary}
          defenderCount={battle.ducks}
          knocked={battle.knocked}
          playKey={battle.key}
        />
      )}

      {/* Opponent List */}
      <Text style={styles.sectionTitle}>
        {phase === "war" ? "⚔️ 상대 나라 성 공격" : "⛄ 비동기 눈싸움 연습전"}
      </Text>
      <View style={styles.rivalList}>
        {rivals.map((rival) => {
          const rTheme = NATION_THEMES[rival.id];
          const rPower = castlePower(rival.state, now);
          return (
            <View key={rival.id} style={styles.rivalCard}>
              <View style={styles.rivalLeft}>
                <View style={[styles.rivalBadge, { backgroundColor: rTheme.accentBg }]}>
                  <Text style={styles.rivalEmoji}>{rTheme.emoji}</Text>
                </View>
                <View>
                  <Text style={styles.rivalName}>
                    {NATIONS[rival.id].name} · {rival.label}
                  </Text>
                  <Text style={styles.rivalMeta}>
                    오리 {rival.ducks}마리 · 얼음 Lv.{rival.ice} · 전투력 {rPower}
                  </Text>
                </View>
              </View>
              <TouchableOpacity
                style={[styles.attackBtn, { backgroundColor: nationTheme.primary }]}
                onPress={() => handleAttack(rival)}
              >
                <Text style={styles.attackBtnText}>❄️ 던지기</Text>
              </TouchableOpacity>
            </View>
          );
        })}
      </View>

      <Text style={styles.peaceNote}>
        🛡️ 비동기 눈싸움이라 상대가 공격해도 내 성의 오리와 디자인은 영구적으로 사라지지 않아요.
      </Text>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    padding: 16,
    paddingBottom: 28,
  },
  phaseCard: {
    borderRadius: 20,
    padding: 16,
    marginBottom: 14,
  },
  phaseTitle: {
    fontSize: 16,
    fontWeight: "800",
    marginBottom: 4,
  },
  phaseDesc: {
    fontSize: 12,
    color: COLORS.ink,
    lineHeight: 18,
    marginBottom: 12,
  },
  weekRow: {
    flexDirection: "row",
    justifyContent: "space-between",
    gap: 6,
  },
  dayPill: {
    flex: 1,
    alignItems: "center",
    paddingVertical: 6,
    borderRadius: 10,
  },
  dayBuild: {
    backgroundColor: "rgba(74, 163, 232, 0.2)",
  },
  dayPreview: {
    backgroundColor: "rgba(232, 155, 45, 0.28)",
  },
  dayWar: {
    backgroundColor: "rgba(217, 83, 79, 0.22)",
  },
  dayText: {
    fontSize: 12,
    fontWeight: "800",
    color: COLORS.ink,
  },
  myWarCard: {
    backgroundColor: COLORS.card,
    borderRadius: 16,
    borderWidth: 1.5,
    padding: 14,
    marginBottom: 14,
  },
  myWarTitle: {
    fontSize: 15,
    fontWeight: "800",
    color: COLORS.ink,
  },
  myWarSub: {
    fontSize: 12,
    color: COLORS.muted,
    marginTop: 4,
    fontWeight: "600",
  },
  resultCard: {
    backgroundColor: "#F0FBF6",
    borderWidth: 1.5,
    borderColor: COLORS.success,
    borderRadius: 18,
    padding: 14,
    marginBottom: 16,
  },
  resultTitle: {
    fontSize: 14,
    fontWeight: "800",
    color: "#1B6E4F",
    marginBottom: 4,
  },
  resultBody: {
    fontSize: 13,
    color: COLORS.ink,
  },
  resultHighlight: {
    fontWeight: "800",
    color: "#1B6E4F",
  },
  resultScore: {
    fontSize: 13,
    fontWeight: "800",
    color: COLORS.success,
    marginTop: 6,
  },
  sectionTitle: {
    fontSize: 15,
    fontWeight: "800",
    color: COLORS.ink,
    marginBottom: 10,
  },
  rivalList: {
    gap: 10,
  },
  rivalCard: {
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "space-between",
    backgroundColor: COLORS.card,
    borderRadius: 18,
    padding: 12,
    borderWidth: 1,
    borderColor: COLORS.line,
  },
  rivalLeft: {
    flexDirection: "row",
    alignItems: "center",
    gap: 10,
    flex: 1,
  },
  rivalBadge: {
    width: 42,
    height: 42,
    borderRadius: 14,
    alignItems: "center",
    justifyContent: "center",
  },
  rivalEmoji: {
    fontSize: 22,
  },
  rivalName: {
    fontSize: 14,
    fontWeight: "800",
    color: COLORS.ink,
  },
  rivalMeta: {
    fontSize: 11,
    color: COLORS.muted,
    marginTop: 2,
    fontWeight: "600",
  },
  attackBtn: {
    borderRadius: 12,
    paddingHorizontal: 12,
    paddingVertical: 9,
  },
  attackBtnText: {
    color: "#FFFFFF",
    fontSize: 12,
    fontWeight: "800",
  },
  peaceNote: {
    marginTop: 16,
    fontSize: 12,
    color: COLORS.muted,
    textAlign: "center",
    lineHeight: 18,
  },
});
