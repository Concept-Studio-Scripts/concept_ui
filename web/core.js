// Pure helpers shared by app.js and the tests (no DOM here).
(function (root, factory) {
  const api = factory();
  if (typeof module === "object" && module.exports) module.exports = api;
  else root.CNCore = api;
})(typeof self !== "undefined" ? self : this, function () {
  const TYPES = ["success", "error", "warning", "info", "primary"];
  const ALIASES = { inform: "info", information: "info", danger: "error", fail: "error", warn: "warning" };
  const POSITIONS = [
    "top-right", "top-left", "top", "bottom-right", "bottom-left", "bottom", "center-right", "center-left",
  ];
  const TEXTUI_POSITIONS = ["left-center", "right-center", "top", "bottom"];

  function type(t) {
    t = typeof t === "string" ? t.toLowerCase() : "";
    t = ALIASES[t] || t;
    return TYPES.includes(t) ? t : "info";
  }

  function position(p, fallback) {
    return POSITIONS.includes(p) ? p : fallback || "top-right";
  }

  function textuiPosition(p, fallback) {
    return TEXTUI_POSITIONS.includes(p) ? p : fallback || "left-center";
  }

  function duration(d) {
    d = Number(d);
    if (!Number.isFinite(d)) return 5000;
    return Math.min(60000, Math.max(1000, Math.round(d)));
  }

  /** Identity used to merge repeats into one card with a counter. */
  function stackKey(n) {
    if (n.id) return "id:" + n.id;
    return [n.type, n.title || "", n.message || ""].join("|");
  }

  /** Which side a card slides in from. */
  function enterOffset(pos) {
    if (pos.endsWith("left")) return { x: -48, y: 0 };
    if (pos.endsWith("right")) return { x: 48, y: 0 };
    if (pos === "top") return { x: 0, y: -24 };
    return { x: 0, y: 24 };
  }

  /** "#3ddc84" -> "61, 220, 132"; anything else -> null (CSS keeps the type colour). */
  function rgb(hex) {
    if (typeof hex !== "string") return null;
    const m = hex.trim().match(/^#([0-9a-f]{3}|[0-9a-f]{6})$/i);
    if (!m) return null;
    let h = m[1];
    if (h.length === 3) h = h.split("").map((c) => c + c).join("");
    const n = parseInt(h, 16);
    return [(n >> 16) & 255, (n >> 8) & 255, n & 255].join(", ");
  }

  function percent(elapsed, total) {
    if (!(total > 0)) return 100;
    return Math.max(0, Math.min(100, Math.floor((elapsed / total) * 100)));
  }

  return { TYPES, POSITIONS, type, position, textuiPosition, duration, stackKey, enterOffset, rgb, percent };
});
