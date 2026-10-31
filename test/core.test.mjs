// node --test test/core.test.mjs
import { test } from "node:test";
import assert from "node:assert/strict";
import { createRequire } from "node:module";

const C = createRequire(import.meta.url)("../web/core.js");

test("type aliases and fallback", () => {
  assert.equal(C.type("inform"), "info");
  assert.equal(C.type("ERROR"), "error");
  assert.equal(C.type("nope"), "info");
  assert.equal(C.type(undefined), "info");
});

test("duration is clamped", () => {
  assert.equal(C.duration(10), 1000);
  assert.equal(C.duration(1e9), 60000);
  assert.equal(C.duration("abc"), 5000);
});

test("repeats share a key, ids win", () => {
  const a = { type: "error", title: "A", message: "B" };
  assert.equal(C.stackKey(a), C.stackKey({ ...a }));
  assert.notEqual(C.stackKey(a), C.stackKey({ ...a, message: "C" }));
  assert.equal(C.stackKey({ ...a, id: "x" }), C.stackKey({ type: "info", id: "x" }));
});

test("cards slide in from their own edge", () => {
  assert.ok(C.enterOffset("top-right").x > 0);
  assert.ok(C.enterOffset("bottom-left").x < 0);
  assert.ok(C.enterOffset("top").y < 0);
  assert.ok(C.enterOffset("bottom").y > 0);
});

test("colours parse only as hex", () => {
  assert.equal(C.rgb("#3ddc84"), "61, 220, 132");
  assert.equal(C.rgb("#fff"), "255, 255, 255");
  assert.equal(C.rgb("red; background:url(x)"), null);
  assert.equal(C.rgb(undefined), null);
});

test("percent stays in range", () => {
  assert.equal(C.percent(-5, 100), 0);
  assert.equal(C.percent(50, 100), 50);
  assert.equal(C.percent(500, 100), 100);
  assert.equal(C.percent(1, 0), 100);
});
