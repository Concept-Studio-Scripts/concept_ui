// Runs one of the page scripts without a browser: just enough DOM to open a part and press keys.
import { createRequire } from "node:module";
import { readFileSync } from "node:fs";

const CNCore = createRequire(import.meta.url)("../../web/js/core.js");

export function loadPage(file) {
  const page = { posts: [], timers: [], frames: [], now: 0, created: [] };
  const document = { activeElement: null };
  function node() {
    const found = {};
    const n = {
      children: [], dataset: {}, attrs: {}, hidden: false, style: { setProperty() {}, removeProperty() {} },
      classList: { add() {}, remove() {}, toggle() {}, contains: () => false },
      setAttribute(name, value) { n.attrs[name] = value; },
      addEventListener() {}, getAnimations: () => [], animate: () => ({ cancel() {} }),
      appendChild(c) { n.children.push(c); return c; },
      focus() { document.activeElement = n; },
      querySelector: (s) => (found[s] ||= node()),
    };
    return n;
  }
  document.body = node();
  const handlers = {};
  const keydown = [];
  const CUI = {
    cfg: { text: {} }, sfx() {}, popIn() {}, popOut() {},
    el() { const n = node(); page.created.push(n); return n; },
    on(action, fn) { handlers[action] = fn; },
    post(name, data) { page.posts.push({ name, ...data }); },
  };
  const src = readFileSync(new URL(`../../web/js/${file}`, import.meta.url), "utf8");
  new Function("window", "document", "CUI", "CNCore", "performance", "requestAnimationFrame", "cancelAnimationFrame", "setTimeout", src)(
    { addEventListener: (type, fn) => type === "keydown" && keydown.push(fn) },
    document, CUI, CNCore, { now: () => page.now },
    (fn) => { page.frames = [fn]; return 1; }, () => { page.frames = []; },
    (fn) => page.timers.push(fn),
  );
  page.emit = (action, msg) => handlers[action](msg);
  page.press = (key) => keydown.forEach((fn) => fn({ key, preventDefault() {} }));
  page.frame = (now) => { page.now = now; page.frames.splice(0).forEach((fn) => fn(now)); };
  page.runTimers = () => page.timers.splice(0).forEach((fn) => fn());
  return page;
}
