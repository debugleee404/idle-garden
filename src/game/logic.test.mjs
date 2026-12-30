import { test } from "node:test";
import assert from "node:assert";
import { newGame, startCraft, collectCraft, placeDuck, sprayWater, currentIce, castlePower, seasonPhase, simulateBattle, MOLDS } from "./logic.mjs";

test("craft, collect, place, spray", () => {
  let s = newGame("duck", 0);
  s = startCraft(s, 0, "duck", 0);
  assert.equal(s.snowflakes, 40);
  const doneAt = MOLDS[0].craftMs / 1.2; // duck nation speed bonus
  s = collectCraft(s, 0, doneAt);
  assert.equal(s.ducks.length, 1);
  assert.equal(s.snowflakes, 58);
  s = placeDuck(s, 0, 0, 0);
  const before = castlePower(s, doneAt);
  s = sprayWater(s, 0, 0, doneAt);
  assert.equal(currentIce(s, 0, 0, doneAt), 1);
  assert.ok(castlePower(s, doneAt) > before);
});

test("ice melts, penguin nation melts slower", () => {
  let s = newGame("penguin", 0);
  s = { ...s, ducks: [{ moldId: "duck", design: {}, craftedAt: 0 }] };
  s = placeDuck(s, 0, 0, 0);
  s = sprayWater(s, 0, 0, 0);
  const day = 24 * 60 * 60 * 1000;
  assert.equal(currentIce(s, 0, 0, day), 1); // not yet melted
  assert.equal(currentIce(s, 0, 0, day * 2), 0);
});

test("season phases", () => {
  assert.equal(seasonPhase(new Date("2026-12-28T12:00:00")), "build");   // Mon
  assert.equal(seasonPhase(new Date("2027-01-01T12:00:00")), "preview"); // Fri
  assert.equal(seasonPhase(new Date("2027-01-02T12:00:00")), "war");     // Sat
});

test("battle knocks ducks, ice protects", () => {
  const mk = (ice) => {
    let s = newGame("bear", 0);
    s = { ...s, ducks: Array.from({ length: 6 }, () => ({ moldId: "duck", design: {}, craftedAt: 0 })) };
    for (let i = 0; i < 6; i++) s = placeDuck(s, i, i, 0);
    if (ice) for (let i = 0; i < 6; i++) { s = sprayWater(s, i, 0, 0); s = sprayWater(s, i, 0, 0); s = sprayWater(s, i, 0, 0); }
    return s;
  };
  const attacker = newGame("cat", 0);
  const rng = () => 0.5; // always hit, always knock unless ice saves
  assert.ok(simulateBattle(attacker, mk(false), 10, rng, 0).knocked > 0);
  assert.equal(simulateBattle(attacker, mk(true), 10, rng, 0).knocked, 0);
});
