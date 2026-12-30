import React, { useEffect, useState } from "react";
import { View, Text, TouchableOpacity, StyleSheet } from "react-native";
import AsyncStorage from "@react-native-async-storage/async-storage";
import { StatusBar } from "expo-status-bar";
// @ts-ignore plain JS logic layer
import { newGame, startCraft, collectCraft, craftDone, placeDuck, sprayWater, currentIce, castlePower, seasonPhase, NATIONS } from "./src/game/logic.mjs";

const PHASE_LABEL: Record<string, string> = { build: "건설 기간", preview: "전쟁 예고", war: "전쟁 기간" };

export default function App() {
  const [state, setState] = useState<any>(null);
  const [, setTick] = useState(0);

  useEffect(() => {
    AsyncStorage.getItem("snow-duck").then((raw) => setState(raw ? JSON.parse(raw) : newGame("duck")));
    const t = setInterval(() => setTick((x) => x + 1), 1000);
    return () => clearInterval(t);
  }, []);
  useEffect(() => { if (state) AsyncStorage.setItem("snow-duck", JSON.stringify(state)); }, [state]);

  if (!state) return <View style={styles.root} />;
  const now = Date.now();
  const nation = NATIONS[state.nationId];

  return (
    <View style={styles.root}>
      <StatusBar style="dark" />
      <Text style={styles.title}>눈오리 성</Text>
      <Text style={[styles.nation, { color: nation.color }]}>{nation.name} · {PHASE_LABEL[seasonPhase()]}</Text>
      <Text style={styles.stat}>눈송이 {state.snowflakes} · 오리 {state.ducks.length}마리 · 성 전투력 {castlePower(state, now)}</Text>

      <Text style={styles.section}>제작 틀</Text>
      <View style={styles.row}>
        {state.slots.map((slot: any, i: number) => (
          <TouchableOpacity key={i} style={styles.slot}
            onPress={() => setState(slot ? collectCraft(state, i) : startCraft(state, i, "duck"))}>
            <Text style={styles.slotText}>{!slot ? "오리 찍기" : craftDone(state, i, now) ? "완성! 수확" : "굳는 중"}</Text>
          </TouchableOpacity>
        ))}
      </View>

      <Text style={styles.section}>내 성 (누르면 물 뿌리기)</Text>
      <View style={styles.castle}>
        {Array.from({ length: 24 }, (_, idx) => {
          const col = idx % 6, row = Math.floor(idx / 6);
          const cell = state.castle[`${col},${row}`];
          const ice = currentIce(state, col, row, now);
          return (
            <TouchableOpacity key={idx} style={[styles.cell, ice > 0 && styles.iced]}
              onPress={() => {
                if (cell) setState(sprayWater(state, col, row));
                else {
                  const free = state.ducks.findIndex((_: any, di: number) =>
                    !Object.values(state.castle).some((c: any) => c.duckIndex === di));
                  if (free >= 0) setState(placeDuck(state, free, col, row));
                }
              }}>
              <Text>{cell ? (ice > 0 ? "🧊" : "🦆") : "·"}</Text>
            </TouchableOpacity>
          );
        })}
      </View>
      <Text style={styles.hint}>틀에서 오리를 찍고, 성 빈칸에 쌓고, 물을 뿌려 얼음벽으로 강화하세요.</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: "#F7F8FB", alignItems: "center", paddingTop: 70 },
  title: { fontSize: 32, fontWeight: "800", color: "#1B2238" },
  nation: { fontSize: 17, fontWeight: "700", marginTop: 6 },
  stat: { fontSize: 15, color: "#606E8C", marginVertical: 10 },
  section: { fontSize: 16, fontWeight: "700", color: "#1B2238", marginTop: 18, marginBottom: 10 },
  row: { flexDirection: "row", gap: 12 },
  slot: { width: 76, height: 76, borderRadius: 20, backgroundColor: "#FFFFFF", alignItems: "center", justifyContent: "center", shadowColor: "#5B7DB1", shadowOpacity: 0.12, shadowRadius: 10, elevation: 3 },
  slotText: { fontSize: 13, fontWeight: "700", color: "#1B2238" },
  castle: { flexDirection: "row", flexWrap: "wrap", width: 6 * 54, gap: 6, justifyContent: "center" },
  cell: { width: 48, height: 48, borderRadius: 14, backgroundColor: "#FFFFFF", alignItems: "center", justifyContent: "center" },
  iced: { backgroundColor: "#DCEEFF" },
  hint: { color: "#8290A8", marginTop: 20, paddingHorizontal: 32, textAlign: "center" },
});
