import { createOptions } from "./createOptions.js";
import { fetchTheme } from "./fetchNui.js";

const optionsWrapper = document.getElementById("options-wrapper");
const body = document.body;
const eye = document.getElementById("eye");
const root = document.documentElement;

const PRESET_BG = { default: [16, 18, 22], glass: [14, 16, 22], midnight: [0, 0, 0], light: [243, 244, 246] };
const PRESET_OPACITY = { default: 0.95, glass: 0.6, midnight: 0.9, light: 0.97 };

function rgb(hex) {
  const m = typeof hex === "string" && hex.trim().match(/^#([0-9a-f]{3}|[0-9a-f]{6})$/i);
  if (!m) return null;
  let h = m[1];
  if (h.length === 3) h = h.split("").map((x) => x + x).join("");
  const n = parseInt(h, 16);
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
}

/** Follow concept_ui's look: main colour, panel colour and opacity, corners, size. */
async function applyTheme() {
  const t = await fetchTheme();
  if (!t) return; // concept_ui is not running: the built-in Concept blue look stays
  const accent = rgb(t.accent);
  if (accent) root.style.setProperty("--accent", accent.join(", "));
  const preset = PRESET_BG[t.preset] ? t.preset : "default";
  const [r, g, b] = rgb(t.background) || PRESET_BG[preset];
  const op = t.opacity > 0 ? t.opacity : PRESET_OPACITY[preset];
  root.style.setProperty("--bg", `rgba(${r}, ${g}, ${b}, ${op})`);
  root.dataset.theme = preset;
  if (Number.isFinite(t.radius)) root.style.setProperty("--radius", `${t.radius}px`);
  if (t.scale > 0) root.style.setProperty("--scale", String(Math.min(2, Math.max(0.6, t.scale))));
}

window.addEventListener("message", (event) => {
  switch (event.data.event) {
    case "visible": {
      optionsWrapper.innerHTML = "";
      body.style.visibility = event.data.state ? "visible" : "hidden";
      if (event.data.state) applyTheme();
      return eye.classList.remove("eye-hover");
    }

    case "leftTarget": {
      optionsWrapper.innerHTML = "";
      return eye.classList.remove("eye-hover");
    }

    case "setTarget": {
      optionsWrapper.innerHTML = "";
      eye.classList.add("eye-hover");

      if (event.data.options) {
        for (const type in event.data.options) {
          event.data.options[type].forEach((data, id) => {
            createOptions(type, data, id + 1);
          });
        }
      }

      if (event.data.zones) {
        for (let i = 0; i < event.data.zones.length; i++) {
          event.data.zones[i].forEach((data, id) => {
            createOptions("zones", data, id + 1, i + 1);
          });
        }
      }
    }
  }
});
