// Pure helpers shared by the components and the tests (no DOM here).
(function (root, factory) {
  const api = factory();
  if (typeof module === "object" && module.exports) module.exports = api;
  else root.CNCore = api;
})(typeof self !== "undefined" ? self : this, function () {
  const TYPES = ["success", "error", "warning", "info", "primary"];
  const ALIASES = { inform: "info", information: "info", danger: "error", fail: "error", warn: "warning" };
  // Valid places per part; the first is the fallback. Same table as shared/sanitize.lua.
  const LAYOUT = {
    notify: ["top-right", "top-left", "top", "bottom-right", "bottom-left", "bottom", "center-right", "center-left"],
    textui: ["left-center", "right-center", "top", "bottom"],
    progress: ["bottom", "top"],
    circle: ["middle", "bottom"],
    context: ["right", "left"],
    skill: ["bottom", "middle"],
    menu: ["top-left", "top-right", "bottom-left", "bottom-right"],
  };
  const LAYOUT_ALIASES = { "top-center": "top", "bottom-center": "bottom", center: "middle" };

  function type(t) {
    t = typeof t === "string" ? t.toLowerCase() : "";
    t = ALIASES[t] || t;
    return TYPES.includes(t) ? t : "info";
  }

  /** A valid place for one part, or the fallback, or the part's default. */
  function place(part, value, fallback) {
    const choices = LAYOUT[part] || [];
    if (typeof value === "string") {
      const v = LAYOUT_ALIASES[value.toLowerCase()] || value.toLowerCase();
      if (choices.includes(v)) return v;
    }
    return choices.includes(fallback) ? fallback : choices[0];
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

  /** "#3ddc84" -> "61, 220, 132"; [61,220,132] works too; anything else -> null. */
  function rgb(c) {
    if (Array.isArray(c) && c.length >= 3 && c.slice(0, 3).every((v) => Number.isFinite(Number(v)))) {
      return c.slice(0, 3).map((v) => Math.max(0, Math.min(255, Math.round(Number(v))))).join(", ");
    }
    if (typeof c !== "string") return null;
    const m = c.trim().match(/^#([0-9a-f]{3}|[0-9a-f]{6})$/i);
    if (!m) return null;
    let h = m[1];
    if (h.length === 3) h = h.split("").map((x) => x + x).join("");
    const n = parseInt(h, 16);
    return [(n >> 16) & 255, (n >> 8) & 255, n & 255].join(", ");
  }

  // Panel colour, opacity and corners of each theme. Same table as CUI.THEME_LOOK in shared/sanitize.lua.
  const THEMES = {
    default: { bg: [16, 18, 22], opacity: 0.95, radius: 6 },
    midnight: { bg: [0, 0, 0], opacity: 0.92, radius: 0 },
    light: { bg: [255, 255, 255], opacity: 0.97, radius: 12 },
  };
  const round2 = (v) => Math.round(v * 100) / 100;

  /** A theme's panel colours and corners as CSS values: { bg, bg2, radius, light }. Same as CUI.ThemePanel. */
  function themePanel(t) {
    t = t || {};
    const look = THEMES[t.preset] || THEMES.default;
    const own = rgb(t.background);
    const [r, g, b] = own ? own.split(",").map(Number) : look.bg;
    const op = t.opacity > 0 ? Math.max(0.3, Math.min(1, t.opacity)) : look.opacity;
    // light: dark text reads better on it than white (luminance above 0.179, where both read the same).
    // Judged on what the player sees: the panel over a dark game scene at its opacity (as in sanitize.lua).
    const SCENE = [24, 26, 30];
    const light = luminance([r, g, b].map((v, i) => v * op + SCENE[i] * (1 - op))) > 0.179;
    const lift = (v) => Math.round(light ? v * 0.95 : v + (255 - v) * 0.07);
    return {
      bg: `rgba(${r}, ${g}, ${b}, ${round2(op)})`,
      bg2: `rgba(${lift(r)}, ${lift(g)}, ${lift(b)}, ${round2(Math.min(1, op + 0.03))})`,
      radius: Number.isFinite(t.radius) ? Math.max(0, Math.min(20, t.radius)) : look.radius,
      light,
      rgb: [r, g, b],
    };
  }

  function luminance([r, g, b]) {
    const f = (v) => ((v /= 255) <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4));
    return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b);
  }

  /** Contrast of two colours, 1 to 21 (4.5 is the usual minimum for text). */
  function contrast(a, b) {
    const x = luminance(a), y = luminance(b);
    return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
  }

  /** Text on a fill of this colour: white, or near-black when the fill is light (a yellow main colour). */
  function onColour(colour) {
    const c = String(colour || "").split(",").map(Number);
    if (c.length < 3 || c.some((v) => !Number.isFinite(v))) return "255, 255, 255";
    return luminance(c.slice(0, 3)) > 0.179 ? "17, 19, 27" : "255, 255, 255";
  }

  /** How opaque secondary text must be on a panel to stay readable (contrast 4.6): 0.66 on most panels,
   *  more on mid-tones. ink and panel are [r, g, b]. */
  function dimAlpha(ink, panel) {
    for (let a = 0.66; a < 1; a += 0.02) {
      const m = ink.map((v, i) => v * a + panel[i] * (1 - a));
      if (contrast(m, panel) >= 4.6) return Math.round(a * 100) / 100;
    }
    return 1;
  }

  /** A colour as text on a panel: the same colour, moved toward white (dark panel) or black (light panel)
   *  just far enough to read (contrast 5.5). "r, g, b" in, "r, g, b" out. A dark blue stays blue, only lighter. */
  function readableOn(colour, panel) {
    const c = String(colour || "").split(",").map(Number);
    if (c.length < 3 || c.some((v) => !Number.isFinite(v))) return colour;
    const to = luminance(panel) > 0.4 ? 0 : 255;
    for (let i = 0; i <= 10; i++) {
      const m = c.slice(0, 3).map((v) => Math.round(v + (to - v) * (i / 10)));
      if (contrast(m, panel) >= 5.5 || i === 10) return m.join(", "); // (5.5: room for lighter rows and a see-through panel)
    }
    return colour;
  }

  /** Escaped text with **bold**, *italic*, `code` and line breaks (alert texts from ox_lib use these). */
  function miniMarkdown(s) {
    return escapeHtml(s)
      .replace(/\*\*(.+?)\*\*/g, "<b>$1</b>")
      .replace(/\*(.+?)\*/g, "<i>$1</i>")
      .replace(/`(.+?)`/g, "<code>$1</code>")
      .replace(/\n/g, "<br>");
  }

  function percent(elapsed, total) {
    if (!(total > 0)) return 100;
    return Math.max(0, Math.min(100, Math.floor((elapsed / total) * 100)));
  }

  function escapeHtml(s) {
    return String(s ?? "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");
  }

  // skill check

  const SKILL_PRESETS = {
    easy: { areaSize: 50, speedMultiplier: 1 },
    medium: { areaSize: 40, speedMultiplier: 1.5 },
    hard: { areaSize: 25, speedMultiplier: 1.75 },
  };

  /** 'easy' | 'medium' | 'hard' | { areaSize (degrees), speedMultiplier } */
  function skillDifficulty(d) {
    if (typeof d === "string" && SKILL_PRESETS[d]) return { ...SKILL_PRESETS[d] };
    if (d && typeof d === "object") {
      const area = Number(d.areaSize);
      const speed = Number(d.speedMultiplier);
      return {
        areaSize: Number.isFinite(area) ? Math.min(180, Math.max(8, area)) : 40,
        speedMultiplier: Number.isFinite(speed) ? Math.min(5, Math.max(0.2, speed)) : 1,
      };
    }
    return { ...SKILL_PRESETS.easy };
  }

  /** Is the needle (degrees, 0 = top, clockwise) inside the zone? */
  function skillHit(angle, zoneStart, zoneSize) {
    return angle >= zoneStart && angle <= zoneStart + zoneSize;
  }

  /** Zone start that leaves the needle at least a quarter turn to travel. */
  function skillZoneStart(areaSize, rand) {
    const min = 100;
    const max = 360 - areaSize - 15;
    return Math.round(min + (max - min) * rand);
  }

  return {
    TYPES, LAYOUT, THEMES, themePanel, contrast, readableOn, onColour, dimAlpha, type, place, duration, stackKey, enterOffset, rgb, percent,
    escapeHtml, miniMarkdown,
    skillDifficulty, skillHit, skillZoneStart,
  };
});
