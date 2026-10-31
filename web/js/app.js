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
    byId("cn-chat").dataset.pos = cfg.layout.chat;
  }

  CUI.on("layout", (m) => applyLayout(m.layout));

  // the panel colour of each preset, for "same colour, other opacity"
  const PRESET_BG = { default: [16, 18, 22], glass: [14, 16, 22], midnight: [0, 0, 0], light: [243, 244, 246] };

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
    root.setProperty("--cn-scale", String(t.scale > 0 ? Math.min(2, Math.max(0.6, t.scale)) : cfg.baseScale || 1));
    const bg = C.rgb(t.background);
    if (bg || t.opacity > 0) {
      // panel colour: the chosen one, or the preset's own with the chosen opacity
      const op = t.opacity > 0 ? Math.min(1, Math.max(0.3, t.opacity)) : 0.95;
      const [r, g, b] = bg ? bg.split(",").map(Number) : PRESET_BG[t.preset] || PRESET_BG.default;
      const light = (r + g + b) / 3 > 150;
      const lift = (v) => Math.round(light ? v + (255 - v) * 0.6 : v + (255 - v) * 0.07);
      root.setProperty("--cn-bg", `rgba(${r}, ${g}, ${b}, ${op})`);
      root.setProperty("--cn-bg-2", `rgba(${lift(r)}, ${lift(g)}, ${lift(b)}, ${Math.min(1, op + 0.03)})`);
    } else {
      root.removeProperty("--cn-bg");
      root.removeProperty("--cn-bg-2");
    }
    if (Number.isFinite(t.radius)) root.setProperty("--cn-radius", `calc(${Math.min(20, t.radius)}px * var(--cn-scale))`);
    else root.removeProperty("--cn-radius");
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
    if (m.chat) {
      if (m.chat.fadeMs > 0) cfg.chat.fadeMs = m.chat.fadeMs;
      if (m.chat.maxMessages > 0) cfg.chat.maxMessages = Math.min(500, m.chat.maxMessages);
    }
    const root = document.documentElement.style;
    if (m.scale > 0) cfg.baseScale = Math.min(2, Math.max(0.6, m.scale));
    if (C.rgb(m.accent)) cfg.baseAccent = m.accent;
    if (m.fontAwesome !== undefined) CUI.loadFontAwesome(m.fontAwesome !== false);
    CUI.applyTheme(m.theme || cfg.theme);
    if (m.colors) {
      for (const t of C.TYPES) {
        const rgb = C.rgb(m.colors[t]);
        if (rgb) root.setProperty("--cn-" + t, rgb);
      }
    }
  });

  window.addEventListener("message", (e) => CUI.emit(e.data));

  if (CUI.inGame) {
    // tell Lua we can take messages; retry until the resource answers
    const ping = () => CUI.post("ready").then((r) => r && r.ok ? null : setTimeout(ping, 1000));
    ping();
    return;
  }

  // Browser preview (not loaded in game) -------------------------------------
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
    } else if (name === "chatSubmit" && data.text) {
      if (data.text.startsWith("/")) emit({ action: "chat", op: "message", msg: { args: ["^1Unknown command: ^r" + data.text] } });
      else emit({ action: "chat", op: "message", msg: { args: ["Kristóf", data.text], color: [61, 138, 240] } });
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
    Chat: () => emit({ action: "chat", op: "open" }),
    Keys: () => emit({ action: "textui", show: !document.getElementById("cn-textui").classList.contains("open"), key: "E", text: "Open", keys: [{ key: "G", label: "Lock" }, { key: "H", label: "Knock" }] }),
    Menu: () => emit({ action: "menu", show: true, id: "demo", title: "Clothing", position: cfg.layout.menu, canClose: true, start: 1, options: [
      { label: "Hat", icon: "hat-cowboy", values: [{ label: "None" }, { label: "Cap" }, { label: "Beanie" }, { label: "Cowboy" }], description: "Left / right to change" },
      { label: "Glasses", icon: "glasses", values: [{ label: "None" }, { label: "Aviators", description: "Gold frame" }] },
      { label: "Mask on", icon: "masks-theater", checked: false },
      { label: "Armour", icon: "shield", progress: 60 },
      { label: "Save outfit", icon: "floppy-disk" },
    ] }),
    Radial: () => emit({ action: "radial", show: true, items: demoRadial }),
    Editor: () => emit({ action: "editor", show: true, theme: cfg.theme || {}, base: { preset: "default" }, presets: ["default", "glass", "midnight", "light"] }),
  };
  const bar = CUI.el("div");
  bar.id = "cn-demo";
  for (const [label, fn] of Object.entries(demo)) {
    const b = CUI.el("button", null, label);
    b.onclick = fn;
    bar.appendChild(b);
  }
  document.body.appendChild(bar);

  emit({ action: "chat", op: "enabled", enabled: true });
  emit({ action: "chat", op: "suggestions", list: [
    { name: "/me", help: "Describe what your character does", params: [{ name: "action", help: "What you do" }] },
    { name: "/ooc", help: "Out of character message", params: [{ name: "message" }] },
    { name: "/givecash", help: "Give cash to a player", params: [{ name: "id", help: "Server ID" }, { name: "amount", help: "How much" }] },
    { name: "/garage", help: "Open your garage" },
  ] });
  emit({ action: "chat", op: "message", msg: { args: ["^3SYSTEM", "Welcome to Concept RP. Type ^5/help^r for commands."], color: [255, 181, 71] } });
  emit({ action: "chat", op: "message", msg: { args: ["Lester", "Got a job for you. Meet me at the warehouse."], color: [167, 139, 250] } });
  emit({ action: "chat", op: "message", msg: { args: ["^2* Kristóf checks his watch"] } });
})();
