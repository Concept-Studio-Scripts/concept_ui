// node --test test/core.test.mjs
import { test } from "node:test";
import assert from "node:assert/strict";
import { createRequire } from "node:module";
import { readFileSync, existsSync, readdirSync } from "node:fs";
import { loadPage } from "./support/page.mjs";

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

test("a skill check started right after a cancelled one keeps its own rounds", () => {
  const page = loadPage("skill.js");
  page.emit("skill", { show: true, id: 1, difficulty: ["easy", "easy"], inputs: ["e"] });
  const zone = page.created[0].querySelector(".cn-s-zone");
  const start = (-Number(zone.attrs["stroke-dashoffset"]) / (2 * Math.PI * 44)) * 360;
  page.frame(((start + 10) / 360) * 1900); // one turn takes 1900 ms
  page.press("e"); // the next round is due in a moment
  page.emit("skill", { show: false });
  page.emit("skill", { show: true, id: 2, difficulty: ["easy"], inputs: ["e"] });
  const before = zone.attrs["stroke-dashoffset"];
  page.runTimers();
  assert.equal(zone.attrs["stroke-dashoffset"], before);
});

test("rgb takes arrays", () => {
  assert.equal(C.rgb([255, 90, 106]), "255, 90, 106");
  assert.equal(C.rgb([300, -5, "x"]), null);
});

test("layout places", () => {
  assert.equal(C.place("textui", "top-center"), "top");
  assert.equal(C.place("menu", "nope", "bottom-right"), "bottom-right");
  assert.equal(C.place("notify", undefined), "top-right");
});

test("Lua and JS agree on the layout choices", () => {
  const lua = readFileSync(new URL("../shared/sanitize.lua", import.meta.url), "utf8");
  const start = lua.indexOf("local LAYOUT_CHOICES");
  const block = lua.slice(lua.indexOf("{", start) + 1, lua.indexOf("\n}", start));
  const fromLua = {};
  for (const m of block.matchAll(/(\w+) = \{([^}]*)\}/g)) fromLua[m[1]] = [...m[2].matchAll(/'([^']+)'/g)].map((x) => x[1]);
  assert.deepEqual(fromLua, C.LAYOUT);
});

test("every file the manifest lists exists", () => {
  const root = new URL("../", import.meta.url);
  const manifest = readFileSync(new URL("fxmanifest.lua", root), "utf8");
  const files = [...manifest.matchAll(/'([^']+\.(?:lua|html|css|js))'/g)].map((m) => m[1]);
  assert.ok(files.length > 10);
  for (const f of files) {
    if (f.includes("*")) {
      // a glob like web/css/*.css must match at least one file
      const dir = f.slice(0, f.lastIndexOf("/") + 1);
      const ext = f.slice(f.lastIndexOf("."));
      assert.ok(readdirSync(new URL(dir, root)).some((n) => n.endsWith(ext)), f + " matches nothing");
    } else {
      assert.ok(existsSync(new URL(f, root)), f + " is missing");
    }
  }
  const html = readFileSync(new URL("web/index.html", root), "utf8");
  for (const m of html.matchAll(/(?:src|href)="([^"]+)"/g)) assert.ok(existsSync(new URL("web/" + m[1], root)), m[1] + " is missing");
});

test("theme table matches the Lua one, and panels come out the same", () => {
  const lua = readFileSync(new URL("../shared/sanitize.lua", import.meta.url), "utf8");
  const block = lua.match(/CUI\.THEME_LOOK = \{([\s\S]*?)\n\}/)[1];
  const fromLua = {};
  for (const m of block.matchAll(/(\w+) = \{ bg = \{ (\d+), (\d+), (\d+) \}, opacity = ([\d.]+), radius = (\d+) \}/g)) {
    fromLua[m[1]] = { bg: [+m[2], +m[3], +m[4]], opacity: +m[5], radius: +m[6] };
  }
  assert.deepEqual(fromLua, C.THEMES);
  // the same cases as test/sanitize_spec.lua
  const p = C.themePanel({ preset: "light", background: "#000", opacity: 0.5 });
  assert.equal(p.bg, "rgba(0, 0, 0, 0.5)");
  assert.equal(p.bg2, "rgba(18, 18, 18, 0.53)");
  assert.equal(p.radius, 12);
  assert.equal(p.light, false);
  assert.equal(C.themePanel({ preset: "midnight" }).radius, 0);
  assert.equal(C.themePanel({ preset: "light" }).bg2, "rgba(242, 242, 242, 1)");
  assert.equal(C.themePanel({ preset: "light" }).light, true);
  assert.equal(C.themePanel({ preset: "glass" }).bg, C.themePanel({}).bg);
});

test("alert markdown is escaped first", () => {
  assert.equal(C.miniMarkdown("**Sell** the *car*?\n`$500`"), "<b>Sell</b> the <i>car</i>?<br><code>$500</code>");
  assert.equal(C.miniMarkdown("<img src=x onerror=alert(1)> **x**"), "&lt;img src=x onerror=alert(1)&gt; <b>x</b>");
});


const MIXED = "Árvíztűrő tükörfúrógép ő ű ñ ß ł ş Привет Γειά مرحبا שלום 你好世界 สวัสดี 👍 👨‍👩‍👧 e\u0301 " + "a".repeat(300);

test("escaping keeps every non-ASCII character", () => {
  assert.equal(C.escapeHtml(MIXED), MIXED);
  assert.equal(C.escapeHtml(`<b>x</b> & "q" 's'`), "&lt;b&gt;x&lt;/b&gt; &amp; &quot;q&quot; &#39;s&#39;");
  assert.equal(C.miniMarkdown("**ő** " + MIXED), "<b>ő</b> " + MIXED);
});

test("keydown handlers ignore IME composition", () => {
  for (const f of ["alert", "context", "input", "menu", "radial", "editor"]) {
    const src = readFileSync(new URL(`../web/js/${f}.js`, import.meta.url), "utf8");
    const handlers = src.split('addEventListener("keydown"').length - 1;
    const guards = src.split("e.isComposing || e.keyCode === 229").length - 1;
    assert.equal(guards, handlers, f);
  }
});

test("every page script parses", () => {
  const dir = new URL("../web/js/", import.meta.url);
  for (const f of readdirSync(dir).filter((n) => n.endsWith(".js"))) {
    assert.doesNotThrow(() => new Function(readFileSync(new URL(f, dir), "utf8")), f);
  }
});

test("text stays readable: ink from the real panel colour, readable main colour, text on fills", () => {
  assert.equal(C.themePanel({ preset: "default", background: "#f2f2f2" }).light, true);
  assert.equal(C.themePanel({ preset: "light", background: "#20242c" }).light, false);
  assert.equal(C.themePanel({ preset: "default", background: "#8a8a8a" }).light, true);
  const dark = [16, 18, 22], white = [255, 255, 255];
  for (const panel of [dark, white, [0, 0, 0]]) {
    for (const accent of ["0, 85, 196", "245, 197, 24", "235, 64, 82", "46, 204, 113"]) {
      const t = C.readableOn(accent, panel).split(",").map(Number);
      assert.ok(C.contrast(t, panel) >= 4.5, `${accent} on ${panel}`);
    }
  }
  assert.equal(C.onColour("0, 85, 196"), "255, 255, 255");
  assert.equal(C.onColour("245, 197, 24"), "17, 19, 27");
  for (const [ink, panel] of [[[236, 238, 241], dark], [[27, 30, 37], white], [[27, 30, 37], [138, 138, 138]]]) {
    const a = C.dimAlpha(ink, panel);
    const m = ink.map((v, i) => v * a + panel[i] * (1 - a));
    assert.ok(a === 1 || C.contrast(m, panel) >= 4.6, `dim on ${panel}`);
  }
});
