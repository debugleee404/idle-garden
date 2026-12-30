import React, { useEffect, useState } from "react";
import { View, Text, TouchableOpacity, StyleSheet } from "react-native";
import AsyncStorage from "@react-native-async-storage/async-storage";
import { StatusBar } from "expo-status-bar";
// @ts-ignore plain JS logic layer
import { newGame, plant, harvest, growthStage, buyPot, potCost, SEEDS } from "./src/game/logic.mjs";

const STAGE_LABEL: Record<string, string> = {
  empty: "빈 화분", sprout: "새싹", growing: "성장 중", bloom: "수확 가능",
};

export default function App() {
  const [state, setState] = useState<any>(null);
  const [, setTick] = useState(0);

  useEffect(() => {
    AsyncStorage.getItem("idle-garden").then((raw) => {
      setState(raw ? JSON.parse(raw) : newGame());
    });
    const t = setInterval(() => setTick((x) => x + 1), 1000);
    return () => clearInterval(t);
  }, []);

  useEffect(() => {
    if (state) AsyncStorage.setItem("idle-garden", JSON.stringify(state));
  }, [state]);

  if (!state) return <View style={styles.root} />;
  const now = Date.now();

  return (
    <View style={styles.root}>
      <StatusBar style="dark" />
      <Text style={styles.title}>idle-garden</Text>
      <Text style={styles.dew}>이슬 {state.dew}</Text>
      <View style={styles.grid}>
        {state.pots.map((pot: any, i: number) => {
          const stage = growthStage(pot, now);
          return (
            <TouchableOpacity
              key={i}
              style={styles.pot}
              onPress={() =>
                setState(stage === "bloom" ? harvest(state, i) : plant(state, i, "basic"))
              }
            >
              <Text style={styles.potText}>{STAGE_LABEL[stage]}</Text>
              {pot && <Text style={styles.potSub}>{SEEDS.find((s: any) => s.id === pot.seedId)?.name}</Text>}
            </TouchableOpacity>
          );
        })}
      </View>
      <TouchableOpacity style={styles.button} onPress={() => setState(buyPot(state))}>
        <Text style={styles.buttonText}>화분 추가 ({potCost(state.pots.length)} 이슬)</Text>
      </TouchableOpacity>
      <Text style={styles.hint}>빈 화분을 누르면 기본 씨앗을 심어요. 다 자라면 눌러서 수확하세요.</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: "#F7F8FB", alignItems: "center", paddingTop: 80 },
  title: { fontSize: 32, fontWeight: "800", color: "#1B2238" },
  dew: { fontSize: 18, color: "#5B7DB1", marginVertical: 12, fontWeight: "700" },
  grid: { flexDirection: "row", flexWrap: "wrap", justifyContent: "center", gap: 16, padding: 16 },
  pot: {
    width: 140, height: 140, borderRadius: 28, backgroundColor: "#FFFFFF",
    alignItems: "center", justifyContent: "center",
    shadowColor: "#5B7DB1", shadowOpacity: 0.12, shadowRadius: 12, elevation: 3,
  },
  potText: { fontSize: 18, fontWeight: "700", color: "#1B2238" },
  potSub: { fontSize: 13, color: "#606E8C", marginTop: 6 },
  button: { backgroundColor: "#5B7DB1", borderRadius: 999, paddingVertical: 14, paddingHorizontal: 28, marginTop: 12 },
  buttonText: { color: "#FFFFFF", fontWeight: "700", fontSize: 16 },
  hint: { color: "#8290A8", marginTop: 20, paddingHorizontal: 32, textAlign: "center" },
});
