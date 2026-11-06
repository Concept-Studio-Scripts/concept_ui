// UI editor (/editui): pick a theme, main colour, panel colour, opacity, corners and size,
// see it live, then save it for every player. Esc or Cancel drops the changes.
(() => {
  const C = CNCore;
  const ACCENTS = ["#0055c4", "#2f7be6", "#7c3aed", "#e11d48", "#ea580c", "#eab308", "#16a34a", "#0d9488"];
  const PANELS = ["#101216", "#0b0d12", "#1a1d24", "#16121f", "#0f1a17", "#f3f4f6"];

  const back = CUI.el("div");
  back.id = "cn-editor";
  document.body.appendChild(back);

  let open = false;
  let theme = {};
  let base = {};
  let admin = false;
  let personal = true;

  const t = () => ({ ...{ title: "UI editor", theme: "Theme", accent: "Main colour", panel: "Panel colour", opacity: "Panel opacity",
    radius: "Corners", scale: "Size", preview: "Preview", reset: "Reset", save: "Save for everyone", saveMine: "Save for me", cancel: "Cancel",
    previewText: "This is how notifications look.", presets: {} }, ...(CUI.cfg.text.editor || {}) });

  const apply = () => CUI.applyTheme(theme);

  function section(label, ...children) {
    const s = CUI.el("div", "cn-ed-sec");
    s.appendChild(CUI.el("div", "cn-ed-label", label));
    children.forEach((c) => s.appendChild(c));
    return s;
  }

  function chips(list, get, set, labelOf) {
    const row = CUI.el("div", "cn-ed-row");
    const paint = () => row.querySelectorAll("button").forEach((b) => b.classList.toggle("on", b.dataset.v === String(get())));
    for (const v of list) {
      const b = CUI.el("button", "cn-ed-chip", labelOf(v));
      b.type = "button";
      b.dataset.v = v;
      b.addEventListener("click", () => { set(v); paint(); apply(); });
      row.appendChild(b);
    }
    paint();
    return row;
  }

  function colours(list, key, allowAuto) {
    const row = CUI.el("div", "cn-ed-row");
    const hex = CUI.el("input", "cn-ed-hex");
    hex.maxLength = 7;
    hex.placeholder = allowAuto ? "auto" : "#0055c4";
    const paint = () => {
      row.querySelectorAll(".cn-ed-sw").forEach((b) => b.classList.toggle("on", b.dataset.v === theme[key]));
      if (document.activeElement !== hex) hex.value = theme[key] || "";
    };
    for (const v of list) {
      const b = CUI.el("button", "cn-ed-sw");
      b.type = "button";
      b.dataset.v = v;
      b.style.background = v;
      b.addEventListener("click", () => { theme[key] = v; paint(); apply(); });
      row.appendChild(b);
    }
    hex.addEventListener("input", () => {
      const v = hex.value.trim().toLowerCase();
      if (C.rgb(v)) theme[key] = v;
      else if (!v && allowAuto) theme[key] = null;
      else return;
      paint();
      apply();
    });
    row.appendChild(hex);
    paint();
    return { node: row, paint };
  }

  /** live = false: the label follows while dragging, the value applies on release. */
  function slider(min, max, step, get, set, fmt, live = true) {
    const wrap = CUI.el("div", "cn-ed-slide");
    const e = CUI.el("input");
    e.type = "range";
    e.min = min;
    e.max = max;
    e.step = step;
    const out = CUI.el("span");
    const paint = () => { e.value = get(); out.textContent = fmt(Number(e.value)); };
    e.addEventListener("input", () => {
      out.textContent = fmt(Number(e.value));
      if (live) { set(Number(e.value)); apply(); }
    });
    if (!live) e.addEventListener("change", () => { set(Number(e.value)); apply(); sampleNotify(); });
    wrap.append(e, out);
    paint();
    return { node: wrap, paint };
  }

  function sampleNotify() {
    CUI.emit({ action: "notify", data: { title: t().title, message: t().previewText, type: "primary", duration: 4000, position: "top" } });
  }

  function build(presets) {
    const tx = t();
    back.replaceChildren();
    const card = CUI.el("div", "cn-ed-card");
    const head = CUI.el("div", "cn-a-head", tx.title);
    const body = CUI.el("div", "cn-ed-body");
    const preset = chips(presets, () => theme.preset || "default", (v) => { theme.preset = v; theme.opacity = null; theme.radius = null; opacity.paint(); radius.paint(); }, (v) => tx.presets[v] || v);
    const accent = colours(ACCENTS, "accent", false);
    const panel = colours(PANELS, "background", true);
    const opacity = slider(30, 100, 1, () => Math.round((theme.opacity || (C.THEMES[theme.preset] || C.THEMES.default).opacity) * 100), (v) => { theme.opacity = v / 100; }, (v) => `${v}%`);
    const radius = slider(0, 20, 1, () => (Number.isFinite(theme.radius) ? theme.radius : (C.THEMES[theme.preset] || C.THEMES.default).radius), (v) => { theme.radius = v; }, (v) => `${v}px`);
    const scale = slider(60, 200, 5, () => Math.round((theme.scale || 1) * 100), (v) => { theme.scale = v / 100; }, (v) => `${v}%`, false);
    body.append(
      section(tx.theme, preset),
      section(tx.accent, accent.node),
      section(tx.panel, panel.node),
      section(tx.opacity, opacity.node),
      section(tx.radius, radius.node),
      section(tx.scale, scale.node),
    );
    const btns = CUI.el("div", "cn-a-btns cn-ed-btns");
    const mk = (cls, label, fn) => {
      const b = CUI.el("button", "cn-btn " + cls, label);
      b.type = "button";
      b.addEventListener("click", fn);
      btns.appendChild(b);
    };
    mk("ghost", tx.preview, sampleNotify);
    mk("ghost", tx.reset, () => { theme = { ...base }; apply(); build(presets); });
    mk("ghost", CUI.cfg.text.cancel, () => close(null));
    if (personal) mk(admin ? "ghost" : "solid", tx.saveMine, () => close("me"));
    if (admin) mk("solid", tx.save, () => close("all"));
    card.append(head, body, btns);
    back.appendChild(card);
    return card;
  }

  const KEYS = ["preset", "accent", "background", "opacity", "radius", "scale"];
  const same = (a, b) => KEYS.every((k) => (a[k] ?? null) === (b[k] ?? null));

  /** scope: "me" (this player), "all" (every player, admins only) or null (cancel). */
  function close(scope) {
    if (!open) return;
    open = false;
    // "me" sends only what differs from the server's look, so later server changes still reach the player
    const mine = {};
    KEYS.forEach((k) => { if ((theme[k] ?? null) !== (base[k] ?? null)) mine[k] = theme[k]; });
    CUI.post(scope ? "editorSave" : "editorClose", scope ? { theme: scope === "me" ? mine : theme, scope, same: same(theme, base) } : {});
    CUI.popOut(back.firstChild, () => !open && back.classList.remove("open"), "translateX(30px)");
  }

  CUI.on("editor", (m) => {
    if (!m.show) return close(null);
    open = true;
    // the editor keeps the size it opened with, so its own sliders do not move under the mouse
    back.style.setProperty("--cn-ed-scale", getComputedStyle(document.documentElement).getPropertyValue("--cn-scale").trim() || "1");
    admin = m.admin !== false;
    personal = m.personal !== false;
    base = { accent: CUI.cfg.baseAccent, ...(m.base || {}) };
    theme = { ...base, ...(m.theme || {}) };
    if (!theme.accent) theme.accent = CUI.cfg.baseAccent || "#0055c4";
    const card = build(Array.isArray(m.presets) ? m.presets : ["default", "midnight", "light"]);
    back.classList.add("open");
    CUI.popIn(card, "translateX(30px)");
    sampleNotify();
  });

  window.addEventListener("keydown", (e) => {
    if (e.isComposing || e.keyCode === 229) return;
    if (open && e.key === "Escape" && document.activeElement?.tagName !== "INPUT") close(null);
  });
})();
