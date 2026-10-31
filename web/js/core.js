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
    chat: ["top-left", "middle-left", "bottom-left"],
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
    const light = (r + g + b) / 3 > 150;
    const lift = (v) => Math.round(light ? v * 0.95 : v + (255 - v) * 0.07);
    return {
      bg: `rgba(${r}, ${g}, ${b}, ${round2(op)})`,
      bg2: `rgba(${lift(r)}, ${lift(g)}, ${lift(b)}, ${round2(Math.min(1, op + 0.03))})`,
      radius: Number.isFinite(t.radius) ? Math.max(0, Math.min(20, t.radius)) : look.radius,
      light,
    };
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

  // chat

  function escapeHtml(s) {
    return String(s ?? "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");
  }

  /**
   * FiveM chat codes: ^0-^9 colour, ^* bold, ^_ underline, ^~ strikethrough, ^= both, ^r reset.
   * Returns [{ text, color: "0".."9" | null, bold, under, strike }].
   */
  function colorSegments(text) {
    const out = [];
    let color = null;
    let bold = false;
    let under = false;
    let strike = false;
    let buf = "";
    const push = () => buf && out.push({ text: buf, color, bold, under, strike });
    const s = String(text ?? "");
    for (let i = 0; i < s.length; i++) {
      const ch = s[i];
      const next = s[i + 1];
      if (ch === "^" && next !== undefined && /[0-9*_~=r]/.test(next)) {
        push();
        buf = "";
        if (/[0-9]/.test(next)) color = next;
        else if (next === "*") bold = true;
        else if (next === "_") under = true;
        else if (next === "~") strike = true;
        else if (next === "=") under = strike = true;
        else color = null, bold = under = strike = false;
        i++;
        continue;
      }
      buf += ch;
    }
    push();
    return out;
  }

  /** Colour codes to safe HTML (text escaped). */
  function colorHtml(text) {
    return colorSegments(text)
      .map((seg) => {
        const t = escapeHtml(seg.text);
        if (seg.color === null && !seg.bold && !seg.under && !seg.strike) return t;
        const cls = [seg.color !== null ? "c" + seg.color : "", seg.bold ? "b" : "", seg.under ? "u" : "", seg.strike ? "s" : ""]
          .filter(Boolean).join(" ");
        return `<span class="${cls}">${t}</span>`;
      })
      .join("");
  }

  /**
   * Default-chat style template: {0}, {1}… become the escaped, colourised args and {name} the params.
   * The template itself is trusted (it comes from a server script).
   */
  function formatTemplate(tpl, args, params) {
    return String(tpl).replace(/\{(\d+|[A-Za-z_][\w]*)\}/g, (all, key) => {
      if (/^\d+$/.test(key)) return colorHtml(args[Number(key)] ?? "");
      return params && Object.prototype.hasOwnProperty.call(params, key) ? colorHtml(params[key]) : all;
    });
  }

  /**
   * The template a message uses: "@id" names a registered one, and "@default" inside a template is
   * replaced by the default one (that is how the default chat's hooks wrap a message). null = plain row.
   */
  function resolveTemplate(msg, templates) {
    let tpl = msg.template || (msg.templateId && msg.templateId !== "default" ? templates[msg.templateId] : null);
    if (!tpl) return null;
    if (tpl.startsWith("@")) tpl = templates[tpl.slice(1)] || templates.default;
    return tpl.replace(/@default/g, templates.default);
  }

  /** Command suggestions for what is typed. Returns { list, param } where param is the active parameter index. */
  function matchSuggestions(input, suggestions, max = 6) {
    const text = String(input || "");
    if (!text.startsWith("/")) return { list: [], param: -1 };
    const word = text.split(" ")[0].toLowerCase();
    const typedArgs = text.split(" ").length - 1;
    if (typedArgs > 0) {
      const exact = suggestions.find((s) => s.name.toLowerCase() === word);
      return exact ? { list: [exact], param: typedArgs - 1 } : { list: [], param: -1 };
    }
    const list = suggestions.filter((s) => s.name.toLowerCase().startsWith(word));
    list.sort((a, b) => a.name.length - b.name.length || a.name.localeCompare(b.name));
    return { list: list.slice(0, max), param: -1 };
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
    TYPES, LAYOUT, THEMES, themePanel, type, place, duration, stackKey, enterOffset, rgb, percent,
    escapeHtml, miniMarkdown, colorSegments, colorHtml, formatTemplate, resolveTemplate, matchSuggestions,
    skillDifficulty, skillHit, skillZoneStart,
  };
});
