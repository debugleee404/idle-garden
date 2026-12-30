import React, { useMemo, useState } from "react";
import { ScrollView, StyleSheet, Text, TouchableOpacity, View } from "react-native";
// @ts-ignore plain JS logic layer
import { CASTLE_COLS, CASTLE_ROWS, ICE_BONUS, MAX_ICE, MOLDS, castlePower, currentIce } from "../game/logic.mjs";
import { COLORS, ICE_STAGES, MOLD_VISUALS, NationTheme } from "./theme";
import { SnowCharacter } from "./SnowCharacter";
import { CastleScene } from "./CastleScene";

interface Props {
  state: any;
  now: number;
  nationTheme: NationTheme;
  onPlaceDuck: (duckIndex: number, col: number, row: number) => void;
  onSprayWater: (col: number, row: number) => void;
}

export function CastleTab({ state, now, nationTheme, onPlaceDuck, onSprayWater }: Props) {
  const placedIndices = useMemo(() => {
    const set = new Set<number>();
    Object.values(state.castle).forEach((c: any) => set.add(c.duckIndex));
    return set;
  }, [state.castle]);

  const unplacedDucks = useMemo(() => {
    return state.ducks
      .map((duck: any, index: number) => ({ duck, index }))
      .filter((item: any) => !placedIndices.has(item.index));
  }, [state.ducks, placedIndices]);

  const [selectedDuckIdx, setSelectedDuckIdx] = useState<number | null>(null);
  const activeDuckIdx =
    selectedDuckIdx !== null && !placedIndices.has(selectedDuckIdx)
      ? selectedDuckIdx
      : unplacedDucks.length > 0
      ? unplacedDucks[0].index
      : null;

  const placedCount = Object.keys(state.castle).length;
  const power = castlePower(state, now);

  return (
    <ScrollView contentContainerStyle={styles.container}>
      {/* Nation Castle Banner */}
      <View style={[styles.banner, { backgroundColor: nationTheme.softBg, borderColor: nationTheme.border }]}>
        <View>
          <Text style={[styles.bannerTitle, { color: nationTheme.primary }]}>
            {nationTheme.emoji} {nationTheme.castleTitle}
          </Text>
          <Text style={styles.bannerSub}>
            배치 {placedCount}/{CASTLE_COLS * CASTLE_ROWS}마리 · 성 전투력 {power}
          </Text>
        </View>
        <View style={[styles.powerPill, { backgroundColor: nationTheme.primary }]}>
          <Text style={styles.powerText}>🏰 {power}</Text>
        </View>
      </View>

      {/* Ice Legend */}
      <View style={styles.legendRow}>
        {ICE_STAGES.map((st) => (
          <View key={st.level} style={[styles.legendChip, { backgroundColor: st.bg, borderColor: st.border }]}>
            <Text style={styles.legendText}>
              {st.badge ? st.badge : "❄️"} {st.label} ({ICE_BONUS[st.level]}x)
            </Text>
          </View>
        ))}
      </View>

      {/* 6x4 Castle Grid */}
      <CastleScene accent={nationTheme.primary}>
        {Array.from({ length: CASTLE_ROWS }, (_, row) => (
          <View key={row} style={styles.gridRow}>
            {Array.from({ length: CASTLE_COLS }, (_, col) => {
              const key = `${col},${row}`;
              const cell = state.castle[key];
              const ice = currentIce(state, col, row, now);
              const iceStage = ICE_STAGES[Math.min(ice, MAX_ICE)];
              const duck = cell ? state.ducks[cell.duckIndex] : null;
              const vis = duck ? MOLD_VISUALS[duck.moldId] || MOLD_VISUALS.duck : null;

              return (
                <TouchableOpacity
                  key={key}
                  activeOpacity={0.8}
                  style={[
                    styles.cell,
                    cell
                      ? {
                          backgroundColor: iceStage.bg,
                          borderColor: iceStage.border,
                          borderWidth: ice > 0 ? 2 : 1.5,
                        }
                      : styles.emptyCell,
                  ]}
                  onPress={() => {
                    if (cell) {
                      onSprayWater(col, row);
                    } else if (activeDuckIdx !== null) {
                      onPlaceDuck(activeDuckIdx, col, row);
                    }
                  }}
                >
                  {cell && vis ? (
                    <>
                      <SnowCharacter moldId={duck.moldId} size={52} scarf={nationTheme.primary} ice={ice} />
                      {iceStage.badge && (
                        <View style={styles.iceTag}>
                          <Text style={styles.iceTagText}>{iceStage.badge}</Text>
                        </View>
                      )}
                    </>
                  ) : (
                    <Text style={styles.emptyDot}>{activeDuckIdx !== null ? "+" : "·"}</Text>
                  )}
                </TouchableOpacity>
              );
            })}
          </View>
        ))}
      </CastleScene>

      {/* Unplaced Ducks Tray */}
      <Text style={styles.trayTitle}>
        대기 중인 눈오리 ({unplacedDucks.length}마리)
      </Text>
      {unplacedDucks.length === 0 ? (
        <View style={styles.emptyTray}>
          <Text style={styles.emptyTrayText}>
            배치할 눈오리가 없어요. [제작소]에서 눈오리를 더 만들어 보세요!
          </Text>
        </View>
      ) : (
        <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={styles.trayRow}>
          {unplacedDucks.map(({ duck, index }: any) => {
            const mold = MOLDS.find((m: any) => m.id === duck.moldId) || MOLDS[0];
            const vis = MOLD_VISUALS[mold.id] || MOLD_VISUALS.duck;
            const isActive = activeDuckIdx === index;
            return (
              <TouchableOpacity
                key={index}
                style={[
                  styles.duckChip,
                  isActive && { borderColor: nationTheme.primary, backgroundColor: nationTheme.softBg, borderWidth: 2 },
                ]}
                onPress={() => setSelectedDuckIdx(index)}
              >
                <SnowCharacter moldId={duck.moldId} size={44} scarf={nationTheme.primary} />
                <Text style={styles.duckChipName}>{mold.name.replace(" 틀", "")}</Text>
                <Text style={styles.duckChipPower}>⚡{mold.power}</Text>
              </TouchableOpacity>
            );
          })}
        </ScrollView>
      )}

      <View style={styles.hintBox}>
        <Text style={styles.hintText}>
          💧 성에 배치된 눈오리를 누르면 물을 뿌려 얼음 코팅(최대 Lv.3)을 강화합니다. 얼음은 하루에 한 단계씩 서서히 녹아요!
        </Text>
      </View>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    padding: 16,
    paddingBottom: 28,
  },
  banner: {
    flexDirection: "row",
    justifyContent: "space-between",
    alignItems: "center",
    borderRadius: 18,
    borderWidth: 1.5,
    padding: 14,
    marginBottom: 12,
  },
  bannerTitle: {
    fontSize: 16,
    fontWeight: "800",
  },
  bannerSub: {
    fontSize: 12,
    color: COLORS.muted,
    marginTop: 3,
    fontWeight: "600",
  },
  powerPill: {
    borderRadius: 12,
    paddingHorizontal: 12,
    paddingVertical: 7,
  },
  powerText: {
    color: "#FFFFFF",
    fontWeight: "800",
    fontSize: 14,
  },
  legendRow: {
    flexDirection: "row",
    flexWrap: "wrap",
    gap: 6,
    marginBottom: 12,
  },
  legendChip: {
    borderWidth: 1,
    borderRadius: 99,
    paddingHorizontal: 8,
    paddingVertical: 4,
  },
  legendText: {
    fontSize: 11,
    fontWeight: "700",
    color: COLORS.ink,
  },
  gridFrame: {
    backgroundColor: "rgba(255,255,255,0.85)",
    borderRadius: 22,
    borderWidth: 1.5,
    padding: 10,
    gap: 8,
    marginBottom: 16,
  },
  gridRow: {
    flexDirection: "row",
    justifyContent: "space-between",
    gap: 6,
  },
  cell: {
    flex: 1,
    aspectRatio: 1,
    borderRadius: 14,
    alignItems: "center",
    justifyContent: "center",
    position: "relative",
  },
  emptyCell: {
    backgroundColor: "#F3F8FE",
    borderWidth: 1,
    borderColor: "#DCE7F5",
    borderStyle: "dashed",
  },
  cellEmoji: {
    fontSize: 22,
  },
  iceTag: {
    position: "absolute",
    bottom: 2,
    right: 2,
    backgroundColor: "rgba(255,255,255,0.92)",
    borderRadius: 6,
    paddingHorizontal: 3,
    paddingVertical: 1,
  },
  iceTagText: {
    fontSize: 9,
    fontWeight: "800",
    color: "#1B66A8",
  },
  emptyDot: {
    fontSize: 16,
    color: "#9BB2CE",
    fontWeight: "700",
  },
  trayTitle: {
    fontSize: 14,
    fontWeight: "800",
    color: COLORS.ink,
    marginBottom: 8,
  },
  trayRow: {
    gap: 8,
    paddingBottom: 6,
  },
  duckChip: {
    width: 74,
    backgroundColor: COLORS.card,
    borderRadius: 16,
    borderWidth: 1,
    borderColor: COLORS.line,
    paddingVertical: 10,
    alignItems: "center",
  },
  duckChipEmoji: {
    fontSize: 24,
  },
  duckChipName: {
    fontSize: 11,
    fontWeight: "700",
    color: COLORS.ink,
    marginTop: 4,
  },
  duckChipPower: {
    fontSize: 10,
    fontWeight: "700",
    color: COLORS.muted,
    marginTop: 2,
  },
  emptyTray: {
    backgroundColor: "rgba(255,255,255,0.75)",
    borderRadius: 14,
    padding: 14,
    borderWidth: 1,
    borderColor: COLORS.line,
  },
  emptyTrayText: {
    fontSize: 12,
    color: COLORS.muted,
    textAlign: "center",
  },
  hintBox: {
    marginTop: 14,
    backgroundColor: "#EBF5FF",
    borderRadius: 14,
    padding: 12,
  },
  hintText: {
    fontSize: 12,
    color: "#2C5985",
    lineHeight: 18,
  },
});
