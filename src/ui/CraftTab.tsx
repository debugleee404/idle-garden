import React, { useState } from "react";
import { Modal, ScrollView, StyleSheet, Text, TouchableOpacity, View } from "react-native";
// @ts-ignore plain JS logic layer
import { MOLDS, craftDone, craftDuration } from "../game/logic.mjs";
import { COLORS, MOLD_VISUALS, NationTheme, formatDuration } from "./theme";

interface Props {
  state: any;
  now: number;
  nationTheme: NationTheme;
  onStartCraft: (slotIndex: number, moldId: string) => void;
  onCollectCraft: (slotIndex: number) => void;
  onCollectAll: () => void;
  onFillEmpty: (moldId: string) => void;
}

export function CraftTab({
  state,
  now,
  nationTheme,
  onStartCraft,
  onCollectCraft,
  onCollectAll,
  onFillEmpty,
}: Props) {
  const [selectedMoldId, setSelectedMoldId] = useState<string>("duck");
  const [pickerOpen, setPickerOpen] = useState(false);

  const selectedMold = MOLDS.find((m: any) => m.id === selectedMoldId) || MOLDS[0];
  const selectedVisual = MOLD_VISUALS[selectedMold.id] || MOLD_VISUALS.duck;
  const selectedDuration = craftDuration(selectedMold.id, state.nationId);

  const doneCount = state.slots.filter((_: any, i: number) => craftDone(state, i, now)).length;
  const emptyCount = state.slots.filter((s: any) => !s).length;

  return (
    <ScrollView contentContainerStyle={styles.container}>
      {/* Selected Mold Bar */}
      <TouchableOpacity
        style={[styles.moldSelector, { borderColor: nationTheme.border, backgroundColor: nationTheme.softBg }]}
        activeOpacity={0.85}
        onPress={() => setPickerOpen(true)}
      >
        <View style={styles.moldSelectorLeft}>
          <View style={[styles.moldIconBox, { backgroundColor: nationTheme.accentBg }]}>
            <Text style={styles.moldIcon}>{selectedVisual.emoji}</Text>
          </View>
          <View>
            <View style={styles.rowCenter}>
              <Text style={styles.moldName}>{selectedMold.name}</Text>
              <View style={[styles.tierPill, { backgroundColor: selectedVisual.tierBg }]}>
                <Text style={[styles.tierText, { color: selectedVisual.tierColor }]}>{selectedVisual.tierLabel}</Text>
              </View>
            </View>
            <Text style={styles.moldMeta}>
              ❄️ {selectedMold.cost} · ⏱ {formatDuration(selectedDuration)} · 전투력 {selectedMold.power}
            </Text>
          </View>
        </View>
        <View style={styles.changeBtn}>
          <Text style={[styles.changeBtnText, { color: nationTheme.primary }]}>틀 변경 ▾</Text>
        </View>
      </TouchableOpacity>

      {/* Quick Action Buttons */}
      <View style={styles.quickRow}>
        <TouchableOpacity
          style={[
            styles.quickBtn,
            { backgroundColor: emptyCount > 0 && state.snowflakes >= selectedMold.cost ? nationTheme.primary : "#C8D5E8" },
          ]}
          disabled={emptyCount === 0 || state.snowflakes < selectedMold.cost}
          onPress={() => onFillEmpty(selectedMold.id)}
        >
          <Text style={styles.quickBtnText}>❄️ 빈 슬롯 채우기 ({emptyCount})</Text>
        </TouchableOpacity>
        <TouchableOpacity
          style={[styles.quickBtn, { backgroundColor: doneCount > 0 ? COLORS.success : "#C8D5E8" }]}
          disabled={doneCount === 0}
          onPress={onCollectAll}
        >
          <Text style={styles.quickBtnText}>✨ 모두 수확 ({doneCount})</Text>
        </TouchableOpacity>
      </View>

      {/* Crafting Slots Grid */}
      <Text style={styles.sectionTitle}>눈오리 제작 틀 ({state.slots.length}칸)</Text>
      <View style={styles.slotGrid}>
        {state.slots.map((slot: any, idx: number) => {
          if (!slot) {
            const canAfford = state.snowflakes >= selectedMold.cost;
            return (
              <TouchableOpacity
                key={idx}
                style={[styles.slotCard, styles.slotEmpty]}
                activeOpacity={0.8}
                onPress={() => onStartCraft(idx, selectedMold.id)}
              >
                <Text style={styles.emptyPlus}>＋</Text>
                <Text style={styles.slotLabel}>{selectedVisual.emoji} 찍기</Text>
                <Text style={[styles.slotSub, !canAfford && { color: "#D9534F" }]}>
                  ❄️ {selectedMold.cost}
                </Text>
              </TouchableOpacity>
            );
          }

          const mold = MOLDS.find((m: any) => m.id === slot.moldId) || MOLDS[0];
          const vis = MOLD_VISUALS[mold.id] || MOLD_VISUALS.duck;
          const totalMs = craftDuration(mold.id, state.nationId);
          const elapsed = Math.max(0, now - slot.startedAt);
          const ratio = Math.min(1, elapsed / totalMs);
          const isDone = craftDone(state, idx, now);
          const remainMs = Math.max(0, totalMs - elapsed);
          const rewardSnow = Math.round(mold.cost * 1.8);

          return (
            <TouchableOpacity
              key={idx}
              activeOpacity={0.85}
              style={[
                styles.slotCard,
                isDone
                  ? { borderColor: COLORS.success, borderWidth: 2, backgroundColor: "#F0FBF6" }
                  : { borderColor: COLORS.line, borderWidth: 1, backgroundColor: COLORS.card },
              ]}
              onPress={() => isDone && onCollectCraft(idx)}
            >
              <Text style={styles.slotEmoji}>{vis.emoji}</Text>
              <Text style={styles.slotName}>{mold.name}</Text>
              {isDone ? (
                <View style={styles.doneBadge}>
                  <Text style={styles.doneBadgeText}>완성! +{rewardSnow}❄️</Text>
                </View>
              ) : (
                <>
                  <View style={styles.barTrack}>
                    <View style={[styles.barFill, { width: `${Math.round(ratio * 100)}%`, backgroundColor: nationTheme.border }]} />
                  </View>
                  <Text style={styles.timerText}>{formatDuration(remainMs)}</Text>
                </>
              )}
            </TouchableOpacity>
          );
        })}
      </View>

      <View style={styles.tipBox}>
        <Text style={styles.tipText}>
          💡 {nationTheme.emoji} 나라 보너스가 제작 시간에 자동 적용됩니다. 오리를 수확하면 눈송이가 1.8배로 돌아오고, [내 성] 탭에서 성벽에 쌓을 수 있어요!
        </Text>
      </View>

      {/* Mold Picker Modal */}
      <Modal visible={pickerOpen} transparent animationType="slide" onRequestClose={() => setPickerOpen(false)}>
        <View style={styles.modalOverlay}>
          <View style={styles.modalSheet}>
            <View style={styles.modalHeader}>
              <Text style={styles.modalTitle}>제작할 틀 선택</Text>
              <TouchableOpacity onPress={() => setPickerOpen(false)}>
                <Text style={styles.modalClose}>닫기 ✕</Text>
              </TouchableOpacity>
            </View>
            <ScrollView contentContainerStyle={styles.moldList}>
              {MOLDS.map((mold: any) => {
                const vis = MOLD_VISUALS[mold.id] || MOLD_VISUALS.duck;
                const dur = craftDuration(mold.id, state.nationId);
                const isSelected = mold.id === selectedMoldId;
                const affordable = state.snowflakes >= mold.cost;
                return (
                  <TouchableOpacity
                    key={mold.id}
                    style={[
                      styles.moldRow,
                      isSelected && { borderColor: nationTheme.border, backgroundColor: nationTheme.softBg, borderWidth: 2 },
                    ]}
                    onPress={() => {
                      setSelectedMoldId(mold.id);
                      setPickerOpen(false);
                    }}
                  >
                    <Text style={styles.moldRowEmoji}>{vis.emoji}</Text>
                    <View style={styles.moldRowInfo}>
                      <View style={styles.rowCenter}>
                        <Text style={styles.moldRowName}>{mold.name}</Text>
                        <View style={[styles.tierPill, { backgroundColor: vis.tierBg }]}>
                          <Text style={[styles.tierText, { color: vis.tierColor }]}>{vis.tierLabel}</Text>
                        </View>
                      </View>
                      <Text style={styles.moldRowDesc}>{vis.desc}</Text>
                      <Text style={styles.moldRowStats}>
                        ⏱ {formatDuration(dur)} · 🏰 전투력 {mold.power} · 수확 +{Math.round(mold.cost * 1.8)}❄️
                      </Text>
                    </View>
                    <View style={[styles.costBadge, !affordable && { backgroundColor: "#FBEAEA" }]}>
                      <Text style={[styles.costText, !affordable && { color: "#C94A4A" }]}>❄️ {mold.cost}</Text>
                    </View>
                  </TouchableOpacity>
                );
              })}
            </ScrollView>
          </View>
        </View>
      </Modal>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    padding: 16,
    paddingBottom: 28,
  },
  moldSelector: {
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "space-between",
    borderRadius: 20,
    borderWidth: 1.5,
    padding: 14,
    marginBottom: 12,
  },
  moldSelectorLeft: {
    flexDirection: "row",
    alignItems: "center",
    gap: 12,
    flex: 1,
  },
  moldIconBox: {
    width: 46,
    height: 46,
    borderRadius: 14,
    alignItems: "center",
    justifyContent: "center",
  },
  moldIcon: {
    fontSize: 24,
  },
  rowCenter: {
    flexDirection: "row",
    alignItems: "center",
    gap: 6,
  },
  moldName: {
    fontSize: 16,
    fontWeight: "800",
    color: COLORS.ink,
  },
  tierPill: {
    borderRadius: 99,
    paddingHorizontal: 7,
    paddingVertical: 2,
  },
  tierText: {
    fontSize: 11,
    fontWeight: "700",
  },
  moldMeta: {
    fontSize: 12,
    color: COLORS.muted,
    marginTop: 3,
    fontWeight: "600",
  },
  changeBtn: {
    paddingHorizontal: 10,
    paddingVertical: 6,
    borderRadius: 10,
    backgroundColor: "rgba(255,255,255,0.85)",
  },
  changeBtnText: {
    fontSize: 12,
    fontWeight: "800",
  },
  quickRow: {
    flexDirection: "row",
    gap: 10,
    marginBottom: 18,
  },
  quickBtn: {
    flex: 1,
    borderRadius: 14,
    paddingVertical: 11,
    alignItems: "center",
  },
  quickBtnText: {
    color: "#FFFFFF",
    fontSize: 13,
    fontWeight: "800",
  },
  sectionTitle: {
    fontSize: 15,
    fontWeight: "800",
    color: COLORS.ink,
    marginBottom: 10,
  },
  slotGrid: {
    flexDirection: "row",
    flexWrap: "wrap",
    gap: 12,
  },
  slotCard: {
    width: "48%",
    minHeight: 134,
    borderRadius: 22,
    padding: 14,
    alignItems: "center",
    justifyContent: "center",
    shadowColor: "#4A6FA5",
    shadowOpacity: 0.07,
    shadowRadius: 10,
    elevation: 2,
  },
  slotEmpty: {
    backgroundColor: "rgba(255,255,255,0.75)",
    borderWidth: 1.5,
    borderStyle: "dashed",
    borderColor: "#BBD0EA",
  },
  emptyPlus: {
    fontSize: 26,
    color: "#8BA5C7",
    marginBottom: 4,
  },
  slotLabel: {
    fontSize: 14,
    fontWeight: "700",
    color: COLORS.ink,
  },
  slotSub: {
    fontSize: 12,
    fontWeight: "700",
    color: COLORS.muted,
    marginTop: 4,
  },
  slotEmoji: {
    fontSize: 34,
    marginBottom: 6,
  },
  slotName: {
    fontSize: 13,
    fontWeight: "700",
    color: COLORS.ink,
    marginBottom: 8,
  },
  barTrack: {
    width: "100%",
    height: 7,
    borderRadius: 99,
    backgroundColor: "#E5EEF8",
    overflow: "hidden",
    marginBottom: 6,
  },
  barFill: {
    height: "100%",
    borderRadius: 99,
  },
  timerText: {
    fontSize: 12,
    fontWeight: "700",
    color: COLORS.muted,
  },
  doneBadge: {
    backgroundColor: COLORS.success,
    borderRadius: 99,
    paddingHorizontal: 10,
    paddingVertical: 4,
  },
  doneBadgeText: {
    color: "#FFFFFF",
    fontSize: 11,
    fontWeight: "800",
  },
  tipBox: {
    marginTop: 18,
    backgroundColor: "rgba(255,255,255,0.75)",
    borderRadius: 16,
    padding: 12,
    borderWidth: 1,
    borderColor: COLORS.line,
  },
  tipText: {
    fontSize: 12,
    color: COLORS.muted,
    lineHeight: 18,
  },
  modalOverlay: {
    flex: 1,
    backgroundColor: "rgba(20, 32, 56, 0.45)",
    justifyContent: "flex-end",
  },
  modalSheet: {
    backgroundColor: "#F6FAFF",
    borderTopLeftRadius: 28,
    borderTopRightRadius: 28,
    maxHeight: "78%",
    paddingTop: 18,
    paddingHorizontal: 18,
    paddingBottom: 28,
  },
  modalHeader: {
    flexDirection: "row",
    justifyContent: "space-between",
    alignItems: "center",
    marginBottom: 14,
  },
  modalTitle: {
    fontSize: 18,
    fontWeight: "800",
    color: COLORS.ink,
  },
  modalClose: {
    fontSize: 14,
    fontWeight: "700",
    color: COLORS.muted,
  },
  moldList: {
    gap: 10,
    paddingBottom: 12,
  },
  moldRow: {
    flexDirection: "row",
    alignItems: "center",
    backgroundColor: COLORS.card,
    borderRadius: 18,
    padding: 12,
    borderWidth: 1,
    borderColor: COLORS.line,
    gap: 12,
  },
  moldRowEmoji: {
    fontSize: 28,
  },
  moldRowInfo: {
    flex: 1,
  },
  moldRowName: {
    fontSize: 15,
    fontWeight: "800",
    color: COLORS.ink,
  },
  moldRowDesc: {
    fontSize: 12,
    color: COLORS.muted,
    marginTop: 2,
  },
  moldRowStats: {
    fontSize: 11,
    fontWeight: "700",
    color: COLORS.iceBlue,
    marginTop: 4,
  },
  costBadge: {
    backgroundColor: "#EAF4FF",
    borderRadius: 12,
    paddingHorizontal: 10,
    paddingVertical: 6,
  },
  costText: {
    fontSize: 12,
    fontWeight: "800",
    color: COLORS.ink,
  },
});
