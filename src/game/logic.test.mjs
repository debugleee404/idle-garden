import { test } from "node:test";
import assert from "node:assert";
import { newGame, plant, harvest, growthStage, buyPot, SEEDS } from "./logic.mjs";

test("plant and harvest basic seed", () => {
  let s = newGame(0);
  s = plant(s, 0, "basic", 0);
  assert.equal(s.dew, 40);
  assert.equal(growthStage(s.pots[0], 0), "sprout");
  const done = SEEDS[0].growMs;
  assert.equal(growthStage(s.pots[0], done), "bloom");
  s = harvest(s, 0, done);
  assert.equal(s.dew, 58);
  assert.equal(s.collection.basic, 1);
});

test("cannot plant without dew or on occupied pot", () => {
  let s = { ...newGame(0), dew: 5 };
  assert.equal(plant(s, 0, "basic", 0).pots[0], null);
  s = plant(newGame(0), 0, "basic", 0);
  assert.equal(plant(s, 0, "basic", 0).dew, 40);
});

test("buy pot costs scale", () => {
  let s = { ...newGame(0), dew: 1000 };
  s = buyPot(s);
  assert.equal(s.pots.length, 5);
  assert.equal(s.dew, 900);
});
