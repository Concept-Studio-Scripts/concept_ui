// node --test test/core.test.mjs
import { test } from "node:test";
import assert from "node:assert/strict";
import { createRequire } from "node:module";

const C = createRequire(import.meta.url)("../web/js/core.js");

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

test("colour codes become spans, text is escaped", () => {
  assert.equal(C.colorHtml("^1red^r plain"), '<span class="c1">red</span> plain');
  assert.equal(C.colorHtml("<img src=x onerror=alert(1)>"), "&lt;img src=x onerror=alert(1)&gt;");
  assert.equal(C.colorHtml("^*bold"), '<span class="b">bold</span>');
  assert.equal(C.colorHtml("50^ off"), "50^ off");
});

test("templates fill args escaped", () => {
  assert.equal(C.formatTemplate("<b>{0}</b>: {1}", ["Bob", "<script>"]), "<b>Bob</b>: &lt;script&gt;");
  assert.equal(C.formatTemplate("{0} {3}", ["a"]), "a ");
});

test("command suggestions", () => {
  const list = [{ name: "/givecash", params: [{ name: "id" }, { name: "amount" }] }, { name: "/give", params: [] }, { name: "/me", params: [] }];
  assert.deepEqual(C.matchSuggestions("/gi", list).list.map((s) => s.name), ["/give", "/givecash"]);
  assert.deepEqual(C.matchSuggestions("hello", list).list, []);
  const typing = C.matchSuggestions("/givecash 12 ", list);
  assert.equal(typing.list[0].name, "/givecash");
  assert.equal(typing.param, 1);
});

test("skill check difficulty and hits", () => {
  assert.deepEqual(C.skillDifficulty("hard"), { areaSize: 25, speedMultiplier: 1.75 });
  assert.deepEqual(C.skillDifficulty({ areaSize: 1, speedMultiplier: 99 }), { areaSize: 8, speedMultiplier: 5 });
  assert.equal(C.skillHit(110, 100, 20), true);
  assert.equal(C.skillHit(95, 100, 20), false);
  for (const r of [0, 0.5, 1]) {
    const s = C.skillZoneStart(50, r);
    assert.ok(s >= 100 && s + 50 <= 360);
  }
});

test("rgb takes arrays from chat colours", () => {
  assert.equal(C.rgb([255, 90, 106]), "255, 90, 106");
  assert.equal(C.rgb([300, -5, "x"]), null);
});
