import React from "react";
import { ScrollView, StyleSheet, Text, TouchableOpacity, View } from "react-native";
// @ts-ignore plain JS logic layer
import { MOLDS } from "../game/logic.mjs";
import { COLORS, MOLD_VISUALS, NationTheme } from "./theme";

interface Props {
  state: any;
  nationTheme: NationTheme;
  onResetGame: () => void;
}

export function CollectionTab({ state, nationTheme, onResetGame }: Props) {
  const discovered = MOLDS.filter((m: any) => (state.collection[m.id] || 0) > 0).length;

  return (
    <ScrollView contentContainerStyle={styles.container}>
      <View style={[styles.summaryCard, { backgroundColor: nationTheme.softBg, borderColor: nationTheme.border }]}>
        <Text style={styles.summaryTitle}>📖 눈오리 도감 ({discovered} / {MOLDS.length})</Text>
        <View style={styles.track}>
          <View
            style={[
              styles.fill,
              { width: `${Math.round((discovered / MOLDS.length) * 100)}%`, backgroundColor: nationTheme.primary },
            ]}
          />
        </View>
        <Text style={styles.summarySub}>총 제작한 눈오리 {state.ducks.length}마리</Text>
      </View>

      <View style={styles.grid}>
        {MOLDS.map((mold: any) => {
          const count = state.collection[mold.id] || 0;
          const vis = MOLD_VISUALS[mold.id] || MOLD_VISUALS.duck;
          const unlocked = count > 0;
          return (
            <View key={mold.id} style={[styles.card, !unlocked && styles.lockedCard]}>
              <Text style={[styles.emoji, !unlocked && { opacity: 0.3 }]}>{vis.emoji}</Text>
              <Text style={styles.name}>{mold.name.replace(" 틀", "")}</Text>
              <View style={[styles.tierPill, { backgroundColor: vis.tierBg }]}>
                <Text style={[styles.tierText, { color: vis.tierColor }]}>{vis.tierLabel}</Text>
              </View>
              <Text style={styles.count}>{unlocked ? `${count}마리 수집` : "미발견"}</Text>
            </View>
          );
        })}
      </View>

      <View style={styles.settingsBox}>
        <Text style={styles.settingsTitle}>⚙️ 테스트 & 설정</Text>
        <TouchableOpacity style={styles.resetBtn} onPress={onResetGame}>
          <Text style={styles.resetBtnText}>나라 다시 고르기 (게임 초기화)</Text>
        </TouchableOpacity>
      </View>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    padding: 16,
    paddingBottom: 28,
  },
  summaryCard: {
    borderRadius: 20,
    borderWidth: 1.5,
    padding: 16,
    marginBottom: 16,
  },
  summaryTitle: {
    fontSize: 16,
    fontWeight: "800",
    color: COLORS.ink,
    marginBottom: 10,
  },
  track: {
    height: 8,
    borderRadius: 99,
    backgroundColor: "rgba(255,255,255,0.8)",
    overflow: "hidden",
    marginBottom: 8,
  },
  fill: {
    height: "100%",
    borderRadius: 99,
  },
  summarySub: {
    fontSize: 12,
    fontWeight: "600",
    color: COLORS.muted,
  },
  grid: {
    flexDirection: "row",
    flexWrap: "wrap",
    gap: 10,
  },
  card: {
    width: "31%",
    backgroundColor: COLORS.card,
    borderRadius: 18,
    paddingVertical: 14,
    paddingHorizontal: 8,
    alignItems: "center",
    borderWidth: 1,
    borderColor: COLORS.line,
  },
  lockedCard: {
    backgroundColor: "#F4F7FC",
  },
  emoji: {
    fontSize: 30,
    marginBottom: 6,
  },
  name: {
    fontSize: 13,
    fontWeight: "800",
    color: COLORS.ink,
    marginBottom: 4,
  },
  tierPill: {
    borderRadius: 99,
    paddingHorizontal: 7,
    paddingVertical: 2,
    marginBottom: 6,
  },
  tierText: {
    fontSize: 10,
    fontWeight: "700",
  },
  count: {
    fontSize: 11,
    fontWeight: "700",
    color: COLORS.muted,
  },
  settingsBox: {
    marginTop: 22,
    backgroundColor: COLORS.card,
    borderRadius: 18,
    padding: 16,
    borderWidth: 1,
    borderColor: COLORS.line,
  },
  settingsTitle: {
    fontSize: 14,
    fontWeight: "800",
    color: COLORS.ink,
    marginBottom: 10,
  },
  resetBtn: {
    backgroundColor: "#FDECEC",
    borderRadius: 12,
    paddingVertical: 12,
    alignItems: "center",
  },
  resetBtnText: {
    color: "#C44545",
    fontSize: 13,
    fontWeight: "800",
  },
});
