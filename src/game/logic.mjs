// idle-garden core logic: pure functions, no UI. Muse owns this layer.

export const SEEDS = [
  { id: "basic", name: "기본 씨앗", growMs: 10 * 60 * 1000, cost: 10, reward: 18 },
  { id: "mid", name: "중급 씨앗", growMs: 60 * 60 * 1000, cost: 60, reward: 130 },
  { id: "high", name: "고급 씨앗", growMs: 4 * 60 * 60 * 1000, cost: 300, reward: 750 },
  { id: "rare", name: "희귀 씨앗", growMs: 12 * 60 * 60 * 1000, cost: 1200, reward: 3600 },
];

export const OFFLINE_CAP_MS = 12 * 60 * 60 * 1000;
export const MAX_POTS = 12;
export const START_POTS = 4;
export const START_DEW = 50;

export function newGame(now = Date.now()) {
  return {
    dew: START_DEW,
    starShards: 0,
    pots: Array.from({ length: START_POTS }, () => null),
    collection: {},
    lastSeenAt: now,
  };
}

export function growthStage(pot, now = Date.now()) {
  if (!pot) return "empty";
  const seed = SEEDS.find((s) => s.id === pot.seedId);
  const ratio = (now - pot.plantedAt) / seed.growMs;
  if (ratio >= 1) return "bloom";
  if (ratio >= 0.5) return "growing";
  return "sprout";
}

export function plant(state, potIndex, seedId, now = Date.now()) {
  const seed = SEEDS.find((s) => s.id === seedId);
  if (!seed || state.pots[potIndex] || state.dew < seed.cost) return state;
  const pots = [...state.pots];
  pots[potIndex] = { seedId, plantedAt: now };
  return { ...state, dew: state.dew - seed.cost, pots };
}

export function harvest(state, potIndex, now = Date.now()) {
  const pot = state.pots[potIndex];
  if (!pot || growthStage(pot, now) !== "bloom") return state;
  const seed = SEEDS.find((s) => s.id === pot.seedId);
  const pots = [...state.pots];
  pots[potIndex] = null;
  const collection = { ...state.collection, [seed.id]: (state.collection[seed.id] || 0) + 1 };
  return { ...state, dew: state.dew + seed.reward, pots, collection };
}

export function potCost(currentPots) {
  return Math.round(100 * Math.pow(1.15, currentPots - START_POTS));
}

export function buyPot(state) {
  if (state.pots.length >= MAX_POTS) return state;
  const cost = potCost(state.pots.length);
  if (state.dew < cost) return state;
  return { ...state, dew: state.dew - cost, pots: [...state.pots, null] };
}

// Offline progress is just time passing; growth uses plantedAt, so nothing to
// simulate. This reports how many pots bloomed while away, capped for display.
export function offlineReport(state, now = Date.now()) {
  const awayMs = Math.min(now - state.lastSeenAt, OFFLINE_CAP_MS);
  const bloomed = state.pots.filter((p) => p && growthStage(p, now) === "bloom").length;
  return { awayMs, bloomed };
}
