import React, { useEffect, useState } from "react";
import { SafeAreaView, StyleSheet, Text, TouchableOpacity, View } from "react-native";
import AsyncStorage from "@react-native-async-storage/async-storage";
import { StatusBar } from "expo-status-bar";
// @ts-ignore plain JS logic layer
import {
  MOLDS,
  NATIONS,
  castlePower,
  collectCraft,
  craftDone,
  currentIce,
  newGame,
  placeDuck,
  seasonPhase,
  sprayWater,
  startCraft,
} from "./src/game/logic.mjs";
import { BattleTab } from "./src/ui/BattleTab";
import { CastleTab } from "./src/ui/CastleTab";
import { CollectionTab } from "./src/ui/CollectionTab";
import { CraftTab } from "./src/ui/CraftTab";
import { NationSelectScreen } from "./src/ui/NationSelectScreen";
import { Snowfall } from "./src/ui/Snowfall";
import { COLORS, ICE_STAGES, NATION_THEMES, NationId } from "./src/ui/theme";

type TabId = "craft" | "castle" | "battle" | "collection";

const STORAGE_KEY = "snow-duck";
const PHASE_BADGE: Record<string, string> = {
  build: "건설 기간",
  preview: "전쟁 예고",
  war: "전쟁 기간",
};

const TABS: { id: TabId; icon: string; label: string }[] = [
  { id: "craft", icon: "🦆", label: "제작소" },
  { id: "castle", icon: "🏰", label: "내 성" },
  { id: "battle", icon: "⛄", label: "눈싸움" },
  { id: "collection", icon: "📖", label: "도감" },
];

export default function App() {
  const [loaded, setLoaded] = useState(false);
  const [state, setState] = useState<any>(null);
  const [tab, setTab] = useState<TabId>("craft");
  const [toast, setToast] = useState<string | null>(null);
  const [, setTick] = useState(0);

  useEffect(() => {
    AsyncStorage.getItem(STORAGE_KEY)
      .then((raw) => {
        if (raw) {
          try {
            setState(JSON.parse(raw));
          } catch {
            setState(null);
          }
        }
      })
      .finally(() => setLoaded(true));
    const t = setInterval(() => setTick((x) => x + 1), 1000);
    return () => clearInterval(t);
  }, []);

  useEffect(() => {
    if (loaded && state) {
      AsyncStorage.setItem(STORAGE_KEY, JSON.stringify(state));
    }
  }, [loaded, state]);

  const showToast = (msg: string) => {
    setToast(msg);
    setTimeout(() => {
      setToast((curr) => (curr === msg ? null : curr));
    }, 2200);
  };

  if (!loaded) {
    return <View style={styles.screen} />;
  }

  // Onboarding: Nation Select
  if (!state) {
    return (
      <SafeAreaView style={styles.screen}>
        <StatusBar style="dark" />
        <Snowfall />
        <View style={styles.shell}>
          <NationSelectScreen
            onSelectNation={(nationId: NationId) => {
              setState(newGame(nationId));
              setTab("craft");
              showToast(`${NATIONS[nationId].name}에 오신 것을 환영해요!`);
            }}
          />
        </View>
      </SafeAreaView>
    );
  }

  const now = Date.now();
  const nationId: NationId = state.nationId in NATION_THEMES ? state.nationId : "duck";
  const nationTheme = NATION_THEMES[nationId];
  const nation = NATIONS[nationId];
  const power = castlePower(state, now);
  const doneCount = state.slots.filter((_: any, i: number) => craftDone(state, i, now)).length;

  const handleStartCraft = (slotIndex: number, moldId: string) => {
    const mold = MOLDS.find((m: any) => m.id === moldId);
    if (mold && state.snowflakes < mold.cost) {
      showToast(`눈송이가 부족해요! (${mold.cost}개 필요)`);
      return;
    }
    const next = startCraft(state, slotIndex, moldId, now);
    if (next !== state) {
      setState(next);
      showToast(`${mold?.name || "눈오리"} 제작 시작!`);
    }
  };

  const handleCollectCraft = (slotIndex: number) => {
    const next = collectCraft(state, slotIndex, now);
    if (next !== state) {
      const gained = next.snowflakes - state.snowflakes;
      setState(next);
      showToast(`눈오리 완성! +${gained}❄️ 획득`);
    }
  };

  const handleCollectAll = () => {
    let next = state;
    let count = 0;
    for (let i = 0; i < next.slots.length; i++) {
      const updated = collectCraft(next, i, now);
      if (updated !== next) {
        next = updated;
        count++;
      }
    }
    if (count > 0) {
      const gained = next.snowflakes - state.snowflakes;
      setState(next);
      showToast(`${count}마리 수확 완료! +${gained}❄️`);
    }
  };

  const handleFillEmpty = (moldId: string) => {
    let next = state;
    let count = 0;
    for (let i = 0; i < next.slots.length; i++) {
      if (!next.slots[i]) {
        const updated = startCraft(next, i, moldId, now);
        if (updated !== next) {
          next = updated;
          count++;
        }
      }
    }
    if (count > 0) {
      setState(next);
      showToast(`빈 슬롯 ${count}칸에 제작을 시작했어요!`);
    } else {
      showToast("눈송이가 부족하거나 빈 슬롯이 없어요.");
    }
  };

  const handlePlaceDuck = (duckIndex: number, col: number, row: number) => {
    const next = placeDuck(state, duckIndex, col, row);
    if (next !== state) {
      setState(next);
      showToast("성에 눈오리를 쌓았어요! 눌러서 물을 뿌려보세요 💧");
    }
  };

  const handleSprayWater = (col: number, row: number) => {
    const beforeIce = currentIce(state, col, row, now);
    if (beforeIce >= 3) {
      showToast("이미 최대 단계(두꺼운 얼음벽 Lv.3)예요! 💎");
      return;
    }
    const next = sprayWater(state, col, row, now);
    if (next !== state) {
      const afterIce = currentIce(next, col, row, now);
      setState(next);
      showToast(`물 뿌리기 성공! ${ICE_STAGES[afterIce].label} (Lv.${afterIce}) 🧊`);
    }
  };

  const handleResetGame = () => {
    AsyncStorage.removeItem(STORAGE_KEY);
    setState(null);
  };

  return (
    <SafeAreaView style={styles.screen}>
      <StatusBar style="dark" />
      <Snowfall />
      <View style={styles.shell}>
        {/* Top HUD */}
        <View style={styles.hud}>
          <View style={styles.hudTopRow}>
            <View style={[styles.nationBadge, { backgroundColor: nationTheme.softBg, borderColor: nationTheme.border }]}>
              <Text style={[styles.nationBadgeText, { color: nationTheme.primary }]}>
                {nationTheme.emoji} {nation.name}
              </Text>
            </View>
            <View style={styles.phasePill}>
              <Text style={styles.phasePillText}>{PHASE_BADGE[seasonPhase()]}</Text>
            </View>
          </View>

          <View style={styles.statRow}>
            <View style={styles.statChip}>
              <Text style={styles.statText}>❄️ {state.snowflakes}</Text>
            </View>
            <View style={styles.statChip}>
              <Text style={styles.statText}>✨ {state.starShards}</Text>
            </View>
            <View style={styles.statChip}>
              <Text style={styles.statText}>🦆 {state.ducks.length}마리</Text>
            </View>
            <View style={styles.statChip}>
              <Text style={styles.statText}>🏰 {power}</Text>
            </View>
          </View>
        </View>

        {/* Main Content */}
        <View style={styles.body}>
          {tab === "craft" && (
            <CraftTab
              state={state}
              now={now}
              nationTheme={nationTheme}
              onStartCraft={handleStartCraft}
              onCollectCraft={handleCollectCraft}
              onCollectAll={handleCollectAll}
              onFillEmpty={handleFillEmpty}
            />
          )}
          {tab === "castle" && (
            <CastleTab
              state={state}
              now={now}
              nationTheme={nationTheme}
              onPlaceDuck={handlePlaceDuck}
              onSprayWater={handleSprayWater}
            />
          )}
          {tab === "battle" && (
            <BattleTab
              state={state}
              now={now}
              nationTheme={nationTheme}
              onBattleWin={(score) => showToast(`눈싸움 완료! 나라 점수 +${score}점`)}
            />
          )}
          {tab === "collection" && (
            <CollectionTab state={state} nationTheme={nationTheme} onResetGame={handleResetGame} />
          )}
        </View>

        {/* Floating Toast */}
        {toast && (
          <View style={styles.toastWrap} pointerEvents="none">
            <View style={styles.toast}>
              <Text style={styles.toastText}>{toast}</Text>
            </View>
          </View>
        )}

        {/* Bottom Tab Bar */}
        <View style={styles.tabBar}>
          {TABS.map((t) => {
            const active = tab === t.id;
            return (
              <TouchableOpacity
                key={t.id}
                style={[styles.tabItem, active && { backgroundColor: nationTheme.softBg }]}
                onPress={() => setTab(t.id)}
              >
                <View style={styles.tabIconWrap}>
                  <Text style={styles.tabIcon}>{t.icon}</Text>
                  {t.id === "craft" && doneCount > 0 && (
                    <View style={styles.badgeDot}>
                      <Text style={styles.badgeDotText}>{doneCount}</Text>
                    </View>
                  )}
                </View>
                <Text style={[styles.tabLabel, active && { color: nationTheme.primary, fontWeight: "800" }]}>
                  {t.label}
                </Text>
              </TouchableOpacity>
            );
          })}
        </View>
      </View>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  screen: {
    flex: 1,
    backgroundColor: COLORS.skyBg,
    alignItems: "center",
  },
  shell: {
    flex: 1,
    width: "100%",
    maxWidth: 460,
  },
  hud: {
    paddingTop: 14,
    paddingHorizontal: 16,
    paddingBottom: 12,
    backgroundColor: "rgba(255,255,255,0.88)",
    borderBottomWidth: 1,
    borderBottomColor: COLORS.line,
  },
  hudTopRow: {
    flexDirection: "row",
    justifyContent: "space-between",
    alignItems: "center",
    marginBottom: 10,
  },
  nationBadge: {
    borderWidth: 1.5,
    borderRadius: 99,
    paddingHorizontal: 12,
    paddingVertical: 5,
  },
  nationBadgeText: {
    fontSize: 13,
    fontWeight: "800",
  },
  phasePill: {
    backgroundColor: "#E8F1FC",
    borderRadius: 99,
    paddingHorizontal: 10,
    paddingVertical: 5,
  },
  phasePillText: {
    fontSize: 12,
    fontWeight: "700",
    color: "#3A5F8F",
  },
  statRow: {
    flexDirection: "row",
    justifyContent: "space-between",
    gap: 6,
  },
  statChip: {
    flex: 1,
    backgroundColor: "#F5F9FF",
    borderRadius: 12,
    paddingVertical: 7,
    alignItems: "center",
    borderWidth: 1,
    borderColor: COLORS.line,
  },
  statText: {
    fontSize: 12,
    fontWeight: "800",
    color: COLORS.ink,
  },
  body: {
    flex: 1,
  },
  toastWrap: {
    position: "absolute",
    bottom: 84,
    left: 16,
    right: 16,
    alignItems: "center",
  },
  toast: {
    backgroundColor: "rgba(26, 39, 66, 0.92)",
    borderRadius: 99,
    paddingHorizontal: 16,
    paddingVertical: 10,
  },
  toastText: {
    color: "#FFFFFF",
    fontSize: 13,
    fontWeight: "700",
  },
  tabBar: {
    flexDirection: "row",
    backgroundColor: "rgba(255,255,255,0.96)",
    borderTopWidth: 1,
    borderTopColor: COLORS.line,
    paddingHorizontal: 10,
    paddingVertical: 8,
    gap: 6,
  },
  tabItem: {
    flex: 1,
    alignItems: "center",
    justifyContent: "center",
    paddingVertical: 6,
    borderRadius: 14,
  },
  tabIconWrap: {
    position: "relative",
  },
  tabIcon: {
    fontSize: 20,
  },
  badgeDot: {
    position: "absolute",
    top: -4,
    right: -10,
    backgroundColor: COLORS.success,
    borderRadius: 99,
    minWidth: 16,
    height: 16,
    alignItems: "center",
    justifyContent: "center",
    paddingHorizontal: 3,
  },
  badgeDotText: {
    color: "#FFFFFF",
    fontSize: 10,
    fontWeight: "800",
  },
  tabLabel: {
    fontSize: 11,
    fontWeight: "600",
    color: COLORS.muted,
    marginTop: 2,
  },
});
