// node --test test/core.test.mjs
import { test } from "node:test";
import assert from "node:assert/strict";
import { createRequire } from "node:module";
import { readFileSync, existsSync, readdirSync } from "node:fs";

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

test("layout places", () => {
  assert.equal(C.place("textui", "top-center"), "top");
  assert.equal(C.place("chat", "nope", "bottom-left"), "bottom-left");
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

test("chat codes: underline, strikethrough, reset", () => {
  assert.equal(C.colorHtml("^_under^r ^~gone^r ^=both"), '<span class="u">under</span> <span class="s">gone</span> <span class="u s">both</span>');
  assert.equal(C.colorHtml("^1^*red bold"), '<span class="c1 b">red bold</span>');
});

test("templates: args, params, @id and @default", () => {
  const templates = { default: "<i>{0}</i>: {1}", box: '<div class="box">{0}</div>' };
  assert.equal(C.formatTemplate("{who} paid {0}", ["$5"], { who: "<Bob>" }), "&lt;Bob&gt; paid $5");
  assert.equal(C.formatTemplate("{missing} {0}", ["a"], {}), "{missing} a");
  assert.equal(C.resolveTemplate({ template: "@box" }, templates), '<div class="box">{0}</div>');
  assert.equal(C.resolveTemplate({ template: '<b class="x">@default</b>' }, templates), '<b class="x"><i>{0}</i>: {1}</b>');
  assert.equal(C.resolveTemplate({ templateId: "box" }, templates), '<div class="box">{0}</div>');
  assert.equal(C.resolveTemplate({ templateId: "default" }, templates), null);
  assert.equal(C.resolveTemplate({}, templates), null);
});

test("extras/chat forwards only exports concept_ui has", () => {
  const root = new URL("../", import.meta.url);
  const read = (p) => readFileSync(new URL(p, root), "utf8");
  const exported = (src) => new Set([...src.matchAll(/exports\('([A-Za-z]+)'/g)].map((m) => m[1]));
  const client = exported(read("client/chat.lua"));
  const server = exported(read("server/chat.lua"));
  const shimClient = read("extras/chat/client.lua").match(/\{([^}]*)\}/)[1].match(/'([A-Za-z]+)'/g).map((x) => x.slice(1, -1));
  for (const name of shimClient) assert.ok(client.has(name), "client export " + name);
  for (const m of read("extras/chat/server.lua").matchAll(/exports\.concept_ui:([A-Za-z]+)/g)) assert.ok(server.has(m[1]), "server export " + m[1]);
  assert.match(read("extras/chat/fxmanifest.lua"), /concept_ui_shim 'yes'/);
  assert.match(read("fxmanifest.lua"), /provide 'chat'/);
});
