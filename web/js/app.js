// Entry: routes Lua messages to the components, applies config, says "ready", runs the browser demo.
(() => {
  const C = CNCore;
  const cfg = CUI.cfg;

  const byId = (id) => document.getElementById(id);

  /** Put each part where the layout says. Notify and circle positions travel with each message. */
  function applyLayout(layout) {
    if (!layout) return;
    for (const part of Object.keys(C.LAYOUT)) cfg.layout[part] = C.place(part, layout[part], cfg.layout[part]);
    const tui = byId("cn-textui");
    if (!tui.classList.contains("open")) tui.dataset.pos = cfg.layout.textui;
    byId("cn-progress").dataset.pos = cfg.layout.progress;
    byId("cn-context").dataset.side = cfg.layout.context;
    const menu = byId("cn-menu");
    if (menu && !menu.classList.contains("open")) menu.dataset.pos = cfg.layout.menu;
    byId("cn-skill").dataset.pos = cfg.layout.skill;
  }

  CUI.on("layout", (m) => applyLayout(m.layout));

  // controller: client/gamepad.lua sends the d-pad, A and B as keys
  CUI.on("nav", (m) => {
    if (["ArrowUp", "ArrowDown", "ArrowLeft", "ArrowRight", "Enter", "Escape"].includes(m.key)) {
      window.dispatchEvent(new KeyboardEvent("keydown", { key: m.key }));
    }
  });

  // The UI is drawn for 1920x1080. --cn-scale is the chosen size (Config.Scale or /editui) times how big
  // the screen is next to that, so 1440x900, 4K or 21:9 look alike. The NUI page gets a
  // resize event when the game resolution changes.
  // BASE_SIZE: the size at 1080p. SCREEN_CURVE below 1 grows it gently: 1440p ~1.07, 4K ~1.36, 900p ~0.76.
  const BASE_SIZE = 0.9;
  const SCREEN_CURVE = 0.6;
  let userScale = 1;
  function applyScale() {
    const ratio = Math.min(innerWidth / 1920, innerHeight / 1080);
    const screen = Math.min(2, Math.max(0.5, BASE_SIZE * Math.pow(ratio, SCREEN_CURVE)));
    document.documentElement.style.setProperty("--cn-scale", (userScale * screen).toFixed(3));
  }
  addEventListener("resize", applyScale);
  applyScale();

  /** Theme on top of the config look: preset, main colour, panel colour + opacity, corners, size. */
  CUI.applyTheme = (t) => {
    t = t || {};
    cfg.theme = t;
    const doc = document.documentElement;
    const root = doc.style;
    if (t.preset && t.preset !== "default") doc.dataset.theme = t.preset;
    else delete doc.dataset.theme;
    const accent = C.rgb(t.accent) || C.rgb(cfg.baseAccent);
    if (accent) root.setProperty("--cn-accent", accent);
    userScale = t.scale > 0 ? Math.min(2, Math.max(0.6, t.scale)) : cfg.baseScale || 1;
    applyScale();
    const panel = C.themePanel(t);
    root.setProperty("--cn-bg", panel.bg);
    root.setProperty("--cn-bg-2", panel.bg2);
    root.setProperty("--cn-radius", `calc(${panel.radius}px * var(--cn-scale))`);
    // Text follows the panel's real brightness, not the preset's name: a white panel picked in /editui on the
    // default theme gets dark text, a dark one on the light theme gets light text.
    doc.dataset.ink = panel.light ? "dark" : "light";
    // the main colour as text (titles, arrows, outlined buttons) made readable on this panel
    root.setProperty("--cn-accent-text", C.readableOn(accent || "0, 85, 196", panel.rgb));
    root.setProperty("--cn-on-accent", C.onColour(accent || "0, 85, 196"));
    // secondary text: as faint as the panel allows and still readable (a mid-grey panel needs it stronger)
    const ink = panel.light ? [27, 30, 37] : [236, 238, 241];
    root.setProperty("--cn-dim", `rgba(${ink.join(", ")}, ${C.dimAlpha(ink, panel.rgb)})`);
    // the red star of a required field, readable on this panel
    const error = getComputedStyle(doc).getPropertyValue("--cn-error").trim() || "235, 64, 82";
    root.setProperty("--cn-error-text", C.readableOn(error, panel.rgb));
  };
  CUI.on("theme", (m) => CUI.applyTheme(m.theme));

  // Pause menu, cutscenes, SetHidden: hide the passive parts.
  CUI.on("hidden", (m) => document.body.classList.toggle("cn-hidden", !!m.hidden));

  CUI.on("config", (m) => {
    if (m.maxVisible > 0) cfg.maxVisible = Math.floor(m.maxVisible);
    cfg.stack = m.stack !== false;
    applyLayout(m.layout);
    if (m.text) Object.assign(cfg.text, m.text);
    if (m.cancelKey) cfg.cancelKey = String(m.cancelKey);
    const root = document.documentElement.style;
    if (m.scale > 0) cfg.baseScale = Math.min(2, Math.max(0.6, m.scale));
    if (C.rgb(m.accent)) cfg.baseAccent = m.accent;
    if (m.fontAwesome !== undefined) CUI.loadFontAwesome(m.fontAwesome !== false);
    if (m.colors) {
      for (const t of C.TYPES) {
        const rgb = C.rgb(m.colors[t]);
        if (rgb) root.setProperty("--cn-" + t, rgb);
        if (rgb) root.setProperty("--cn-on-" + t, C.onColour(rgb));
      }
    }
    // (after the colours: the theme works out readable versions of them)
    CUI.applyTheme(m.theme || cfg.theme);
  });

  window.addEventListener("message", (e) => CUI.emit(e.data));

  if (CUI.inGame) {
    // tell Lua we can take messages; retry until the resource answers
    const ping = () => CUI.post("ready").then((r) => r && r.ok ? null : setTimeout(ping, 1000));
    ping();
    return;
  }

  // browser preview (not loaded in game)
  document.body.classList.add("cn-demo");
  CUI.loadFontAwesome(true);
  const emit = (m) => CUI.emit(m);
  const menus = {
    garage: {
      id: "garage", title: "Legion Garage", canClose: true,
      options: [
        { title: "Sultan RS", description: "Plate CNCPT 01 · Fuel 82%", icon: "car", arrow: true, progress: 82, colorScheme: "#3ddc84" },
        { title: "Vapid Dominator", description: "Impounded", icon: "car", disabled: true },
        { title: "Garage info", description: "12 of 20 slots used", icon: "info", readOnly: true,
          metadata: [{ label: "Owner", value: "Kristóf" }, { label: "Rent", value: "$250 / week" }] },
        { title: "Buy a slot", description: "$5,000", icon: "fa-solid fa-sack-dollar", iconColor: "#ffb547" },
      ],
    },
    sultan: {
      id: "sultan", title: "Sultan RS", canBack: true,
      options: [
        { title: "Take out", icon: "key" },
        { title: "Rename", icon: "fa-solid fa-pen" },
        { title: "Sell", icon: "money", iconColor: "#ff5a6a" },
      ],
    },
  };
  const demoRadial = [
    { label: "Vehicle", icon: "car", menu: true }, { label: "Emotes", icon: "face-smile" }, { label: "Walk style", icon: "person-walking" },
    { label: "Show ID", icon: "id-card" }, { label: "Phone", icon: "phone" }, { label: "Property", icon: "house" },
  ];
  const demoRadialSub = [{ label: "Engine", icon: "power-off" }, { label: "Doors", icon: "door-open" }, { label: "Trunk", icon: "box-open" }];
  let current = null;
  CUI.demoPost = (name, data) => {
    if (name === "radialClick") {
      if (data.index === 1 && !CUI.__radialSub) { CUI.__radialSub = true; emit({ action: "radial", show: true, sub: true, items: demoRadialSub }); }
      else { CUI.__radialSub = false; emit({ action: "radial", show: false }); emit({ action: "notify", data: { message: "Picked item " + data.index, type: "info" } }); }
      return;
    }
    if (name === "radialBack") { CUI.__radialSub = false; emit({ action: "radial", show: true, items: demoRadial }); return; }
    if (name === "radialClose") { CUI.__radialSub = false; emit({ action: "radial", show: false }); return; }
    if (name === "menuSelect" || name === "menuClose") { emit({ action: "menu", show: false }); }
    if (name === "editorSave" || name === "editorClose") { if (name === "editorClose") CUI.applyTheme({}); return; }
    console.log("[demo] post", name, data);
    if (name === "contextSelect" && current === "garage" && data.index === 1) {
      current = "sultan";
      emit({ action: "context", show: true, ...menus.sultan });
    } else if (name === "contextSelect" || name === "contextClose") {
      current = null;
      emit({ action: "context", show: false });
    } else if (name === "contextBack") {
      current = "garage";
      emit({ action: "context", show: true, ...menus.garage });
    } else if (name === "inputResult") {
      emit({ action: "notify", data: { message: data.values ? "Sent: " + JSON.stringify(data.values) : "Cancelled", type: data.values ? "success" : "error" } });
    } else if (name === "skillResult") {
      emit({ action: "notify", data: { message: data.ok ? "Skill check passed" : "Skill check failed", type: data.ok ? "success" : "error" } });
    }
  };

  const demo = {
    Notify: () => emit({ action: "notify", data: { title: "Payment received", message: "You were paid $1,250 for the delivery.", type: "success" } }),
    Error: () => emit({ action: "notify", data: { title: "Inventory full", message: "Drop something before picking this up.", type: "error" } }),
    Prompt: () => emit({ action: "textui", show: !document.getElementById("cn-textui").classList.contains("open"), key: "E", text: "Open the garage" }),
    Progress: () => {
      emit({ action: "progress", state: "start", label: "Picking the lock", duration: 3000, canCancel: true });
      setTimeout(() => emit({ action: "progress", state: "done" }), 3000);
    },
    Circle: () => {
      emit({ action: "progress", style: "circle", state: "start", label: "Searching", duration: 3000, canCancel: true });
      setTimeout(() => emit({ action: "progress", style: "circle", state: "done" }), 3000);
    },
    Alert: () => emit({ action: "alert", show: true, header: "Sell vehicle", content: "Sell the Sultan RS for $18,500?\nThis cannot be undone." }),
    Input: () => emit({ action: "input", show: true, id: 1, heading: "Give cash", rows: [
      { type: "number", label: "Player ID", icon: "user", required: true, min: 1 },
      { type: "number", label: "Amount", icon: "money", default: 500, min: 1, max: 100000 },
      { type: "select", label: "Account", options: [{ value: "cash", label: "Cash" }, { value: "bank", label: "Bank" }], default: "cash" },
      { type: "multi-select", label: "Notify", options: [{ value: "phone", label: "Phone" }, { value: "email", label: "Email" }, { value: "radio", label: "Radio" }] },
      { type: "slider", label: "Tip %", min: 0, max: 25, default: 10 },
      { type: "date", label: "Date", default: Date.now() },
      { type: "input", label: "Note", placeholder: "What for?", description: "Shown on the receipt." },
      { type: "checkbox", label: "Send a receipt", checked: true },
    ] }),
    Context: () => {
      current = "garage";
      emit({ action: "context", show: true, ...menus.garage });
    },
    Skill: () => emit({ action: "skill", show: true, difficulty: ["easy", "medium", "hard"], inputs: ["w", "a", "s", "d"] }),
    Keys: () => emit({ action: "textui", show: !document.getElementById("cn-textui").classList.contains("open"), key: "E", text: "Open", keys: [{ key: "G", label: "Lock" }, { key: "H", label: "Knock" }] }),
    Menu: () => emit({ action: "menu", show: true, id: "demo", title: "Clothing", position: cfg.layout.menu, canClose: true, start: 1, options: [
      { label: "Hat", icon: "hat-cowboy", values: [{ label: "None" }, { label: "Cap" }, { label: "Beanie" }, { label: "Cowboy" }], description: "Left / right to change" },
      { label: "Glasses", icon: "glasses", values: [{ label: "None" }, { label: "Aviators", description: "Gold frame" }] },
      { label: "Mask on", icon: "masks-theater", checked: false },
      { label: "Armour", icon: "shield", progress: 60 },
      { label: "Save outfit", icon: "floppy-disk" },
    ] }),
    Radial: () => emit({ action: "radial", show: true, items: demoRadial }),
    Editor: () => emit({ action: "editor", show: true, theme: cfg.theme || {}, base: { preset: "default" }, presets: ["default", "midnight", "light"] }),
  };
  const bar = CUI.el("div");
  bar.id = "cn-demo";
  for (const [label, fn] of Object.entries(demo)) {
    const b = CUI.el("button", null, label);
    b.onclick = fn;
    bar.appendChild(b);
  }
  document.body.appendChild(bar);
})();
