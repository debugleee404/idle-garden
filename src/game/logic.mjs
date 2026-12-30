// Snow duck castle game core logic. Pure functions, no UI. Muse owns this layer.

export const NATIONS = {
  duck:    { id: "duck",    name: "오리국",   color: "#F5C542", craftSpeed: 1.2,  durability: 1.0, accuracy: 1.0,  rareChance: 1.0,  meltRate: 1.0, spraySpeed: 1.3 },
  bear:    { id: "bear",    name: "곰국",     color: "#A9744F", craftSpeed: 1.0,  durability: 1.3, accuracy: 1.0,  rareChance: 1.0,  meltRate: 1.0, spraySpeed: 1.0 },
  cat:     { id: "cat",     name: "고양이국", color: "#9B7ED9", craftSpeed: 1.0,  durability: 1.0, accuracy: 1.15, rareChance: 1.0,  meltRate: 1.0, spraySpeed: 1.0 },
  penguin: { id: "penguin", name: "펭귄국",   color: "#6FB7E9", craftSpeed: 1.0,  durability: 1.0, accuracy: 1.0,  rareChance: 1.1,  meltRate: 0.6, spraySpeed: 1.0 },
};

export const MOLDS = [
  { id: "duck",       name: "오리 틀",     tier: "basic", craftMs: 10 * 60 * 1000,       cost: 10,   power: 10 },
  { id: "rabbit",     name: "토끼 틀",     tier: "basic", craftMs: 30 * 60 * 1000,       cost: 25,   power: 16 },
  { id: "bear",       name: "곰 틀",       tier: "mid",   craftMs: 60 * 60 * 1000,       cost: 60,   power: 30 },
  { id: "cat",        name: "고양이 틀",   tier: "mid",   craftMs: 60 * 60 * 1000,       cost: 60,   power: 28 },
  { id: "penguin",    name: "펭귄 틀",     tier: "mid",   craftMs: 2 * 60 * 60 * 1000,   cost: 120,  power: 45 },
  { id: "snowman",    name: "눈사람 틀",   tier: "high",  craftMs: 4 * 60 * 60 * 1000,   cost: 300,  power: 90 },
  { id: "gold-duck",  name: "황금 오리 틀", tier: "rare", craftMs: 12 * 60 * 60 * 1000,  cost: 1200, power: 260 },
];

export const START_SLOTS = 4;
export const MAX_SLOTS = 12;
export const START_SNOWFLAKES = 50;
export const OFFLINE_CAP_MS = 12 * 60 * 60 * 1000;
export const CASTLE_COLS = 6;
export const CASTLE_ROWS = 4;

// Ice reinforcement: level 0-3, melts one level per MELT_MS (nation meltRate applies).
export const MAX_ICE = 3;
export const MELT_MS = 24 * 60 * 60 * 1000;
export const ICE_BONUS = [1, 1.5, 2.2, 3.2]; // durability multiplier per ice level

export function newGame(nationId = "duck", now = Date.now()) {
  return {
    nationId,
    snowflakes: START_SNOWFLAKES,
    starShards: 0,
    slots: Array.from({ length: START_SLOTS }, () => null), // crafting slots
    ducks: [],        // { moldId, design: {color, accessory}, craftedAt }
    castle: {},       // "col,row" -> { duckIndex, ice, icedAt }
    collection: {},   // moldId -> count crafted
    lastSeenAt: now,
  };
}

export function craftDuration(moldId, nationId) {
  const mold = MOLDS.find((m) => m.id === moldId);
  return mold.craftMs / NATIONS[nationId].craftSpeed;
}

export function startCraft(state, slotIndex, moldId, now = Date.now()) {
  const mold = MOLDS.find((m) => m.id === moldId);
  if (!mold || state.slots[slotIndex] || state.snowflakes < mold.cost) return state;
  const slots = [...state.slots];
  slots[slotIndex] = { moldId, startedAt: now };
  return { ...state, snowflakes: state.snowflakes - mold.cost, slots };
}

export function craftDone(state, slotIndex, now = Date.now()) {
  const slot = state.slots[slotIndex];
  if (!slot) return false;
  return now - slot.startedAt >= craftDuration(slot.moldId, state.nationId);
}

export function collectCraft(state, slotIndex, now = Date.now()) {
  if (!craftDone(state, slotIndex, now)) return state;
  const slot = state.slots[slotIndex];
  const slots = [...state.slots];
  slots[slotIndex] = null;
  const ducks = [...state.ducks, { moldId: slot.moldId, design: { color: "white", accessory: null }, craftedAt: now }];
  const collection = { ...state.collection, [slot.moldId]: (state.collection[slot.moldId] || 0) + 1 };
  // Crafting returns snowflakes so the loop sustains itself.
  const mold = MOLDS.find((m) => m.id === slot.moldId);
  return { ...state, slots, ducks, collection, snowflakes: state.snowflakes + Math.round(mold.cost * 1.8) };
}

export function placeDuck(state, duckIndex, col, row) {
  const key = `${col},${row}`;
  if (state.castle[key] || !state.ducks[duckIndex]) return state;
  if (col < 0 || col >= CASTLE_COLS || row < 0 || row >= CASTLE_ROWS) return state;
  return { ...state, castle: { ...state.castle, [key]: { duckIndex, ice: 0, icedAt: null } } };
}

// Spray water: raise ice level by 1 (max MAX_ICE), refresh melt timer.
export function sprayWater(state, col, row, now = Date.now()) {
  const key = `${col},${row}`;
  const cell = state.castle[key];
  if (!cell || cell.ice >= MAX_ICE) return state;
  return { ...state, castle: { ...state.castle, [key]: { ...cell, ice: cell.ice + 1, icedAt: now } } };
}

export function currentIce(state, col, row, now = Date.now()) {
  const cell = state.castle[`${col},${row}`];
  if (!cell || cell.icedAt == null) return 0;
  const meltMs = MELT_MS / NATIONS[state.nationId].meltRate;
  const melted = Math.floor((now - cell.icedAt) / meltMs);
  return Math.max(0, cell.ice - melted);
}

export function castlePower(state, now = Date.now()) {
  let total = 0;
  for (const [key, cell] of Object.entries(state.castle)) {
    const [col, row] = key.split(",").map(Number);
    const duck = state.ducks[cell.duckIndex];
    const mold = MOLDS.find((m) => m.id === duck.moldId);
    total += mold.power * ICE_BONUS[currentIce(state, col, row, now)];
  }
  return Math.round(total * NATIONS[state.nationId].durability);
}

// Weekly cycle: Mon-Thu build, Fri preview, Sat-Sun war. KST-naive local time.
export function seasonPhase(date = new Date()) {
  const day = date.getDay(); // 0 Sun ... 6 Sat
  if (day === 5) return "preview";
  if (day === 6 || day === 0) return "war";
  return "build";
}

// Async battle: attacker throws snowballs at defender castle.
// Returns ducks knocked down; castle itself is never destroyed permanently.
export function simulateBattle(attacker, defender, snowballs = 10, rng = Math.random, now = Date.now()) {
  const accuracy = NATIONS[attacker.nationId].accuracy;
  const cells = Object.entries(defender.castle);
  let knocked = 0;
  for (let i = 0; i < snowballs && cells.length; i++) {
    if (rng() > 0.7 * accuracy) continue; // miss
    const [key, cell] = cells[Math.floor(rng() * cells.length)];
    const [col, row] = key.split(",").map(Number);
    const ice = currentIce(defender, col, row, now);
    if (rng() < 0.8 / ICE_BONUS[ice]) knocked++;
  }
  return { knocked, score: knocked * 10 };
}
