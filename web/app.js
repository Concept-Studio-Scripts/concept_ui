/* global CNCore, GetParentResourceName */
(() => {
  const C = CNCore;
  const inGame = typeof GetParentResourceName === "function";
  const cfg = {
    maxVisible: 5,
    stack: true,
    textUIPosition: "left-center",
    text: { cancelled: "Cancelled", cancelHint: "to cancel" },
    cancelKey: "X",
  };

  const SPRING = "cubic-bezier(.16, 1.3, .32, 1)";
  const EASE_IN = "cubic-bezier(.5, 0, .75, 0)";

  // Icons ------------------------------------------------------------------
  const svg = (paths) =>
    `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">${paths}</svg>`;
  const ICONS = {
    success: svg('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
    error: svg('<path d="M7 7l10 10M17 7L7 17"/>'),
    warning: svg('<path d="M12 4l9 16H3z"/><path d="M12 10v4.5M12 17.5v.01"/>'),
    info: svg('<circle cx="12" cy="12" r="9"/><path d="M12 11v6M12 7.5v.01"/>'),
    primary: svg('<path d="M6 16V11a6 6 0 0112 0v5l2 2H4z"/><path d="M10 21h4"/>'),
    money: svg('<rect x="3" y="6" width="18" height="12" rx="2"/><circle cx="12" cy="12" r="2.5"/>'),
    phone: svg('<rect x="7" y="3" width="10" height="18" rx="2"/><path d="M11 18h2"/>'),
    car: svg('<path d="M5 16V12l2-5h10l2 5v4z"/><path d="M5 16v2M19 16v2M8 13h.01M16 13h.01"/>'),
    lock: svg('<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 018 0v3"/>'),
    shield: svg('<path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/>'),
    message: svg('<path d="M4 5h16v11H9l-5 4z"/>'),
    user: svg('<circle cx="12" cy="8" r="4"/><path d="M4 21c1-4 4.5-6 8-6s7 2 8 6"/>'),
  };
  const ICON_WORDS = {
    money: ["money", "dollar", "cash", "bank", "wallet", "credit"],
    phone: ["phone", "mobile"],
    car: ["car", "vehicle", "truck", "taxi"],
    lock: ["lock", "key"],
    shield: ["shield", "police", "badge"],
    message: ["message", "comment", "envelope", "mail", "sms"],
    user: ["user", "person", "id-card"],
    success: ["check", "circle-check"],
    error: ["xmark", "ban", "times"],
    warning: ["warning", "exclamation", "triangle"],
    info: ["info"],
    primary: ["bell"],
  };
  function iconFor(n) {
    if (n.icon) {
      const name = n.icon.toLowerCase();
      if (ICONS[name]) return ICONS[name];
      for (const [key, words] of Object.entries(ICON_WORDS)) {
        if (words.some((w) => name.includes(w))) return ICONS[key];
      }
    }
    return ICONS[n.type];
  }

  // Notifications ----------------------------------------------------------
  const stacks = new Map();
  const live = new Map(); // stackKey -> entry

  function stackFor(pos) {
    let el = stacks.get(pos);
    if (!el) {
      el = document.createElement("div");
      el.className = "cn-stack";
      el.dataset.pos = pos;
      document.body.appendChild(el);
      stacks.set(pos, el);
    }
    return el;
  }

  function startTimer(entry) {
    clearTimeout(entry.timeout);
    entry.timerAnim?.cancel();
    entry.timerAnim = entry.bar.animate([{ transform: "scaleX(1)" }, { transform: "scaleX(0)" }], {
      duration: entry.n.duration,
      fill: "forwards",
    });
    entry.timeout = setTimeout(() => dismiss(entry), entry.n.duration);
  }

  function notify(raw) {
    const n = {
      id: raw.id ? String(raw.id) : null,
      title: raw.title ? String(raw.title) : null,
      message: raw.message ? String(raw.message) : null,
      type: C.type(raw.type),
      duration: C.duration(raw.duration),
      position: C.position(raw.position),
      icon: raw.icon ? String(raw.icon) : null,
      color: raw.color,
    };
    if (!n.title && !n.message) return;

    const key = n.position + "#" + C.stackKey(n);
    const existing = live.get(key);
    if (existing && !existing.leaving && (cfg.stack || n.id)) {
      existing.count += 1;
      existing.n.duration = n.duration;
      if (n.id) fill(existing, n); // same id = replace the content
      existing.countEl.textContent = "x" + existing.count;
      existing.countEl.hidden = existing.count < 2;
      existing.card.animate(
        [{ transform: "scale(1)" }, { transform: "scale(1.035)" }, { transform: "scale(1)" }],
        { duration: 260, easing: "ease-out" },
      );
      startTimer(existing);
      return;
    }

    const slot = document.createElement("div");
    slot.className = "cn-slot";
    const card = document.createElement("div");
    card.className = "cn-toast";
    card.innerHTML =
      '<div class="cn-icon"></div><div class="cn-body"><div class="cn-title"><span class="cn-t"></span>' +
      '<span class="cn-count" hidden></span></div><div class="cn-msg"></div></div><div class="cn-timer"><i></i></div>';
    slot.appendChild(card);

    const entry = {
      key, n, slot, card, count: 1, leaving: false,
      bar: card.querySelector(".cn-timer i"),
      countEl: card.querySelector(".cn-count"),
    };
    fill(entry, n);

    const stack = stackFor(n.position);
    stack.prepend(slot);
    live.set(key, entry);

    // grow the slot so older cards glide aside, then spring the card in
    const h = slot.offsetHeight;
    slot.animate([{ height: "0px", overflow: "hidden" }, { height: h + "px", overflow: "hidden" }], {
      duration: 240,
      easing: "cubic-bezier(.2,.8,.2,1)",
    });
    const off = C.enterOffset(n.position);
    card.animate(
      [
        { opacity: 0, transform: `translate(${off.x}px, ${off.y}px) scale(.94)`, filter: "blur(4px)" },
        { opacity: 1, transform: "none", filter: "blur(0)" },
      ],
      { duration: 460, easing: SPRING },
    );
    card.querySelector(".cn-icon").animate(
      [{ transform: "scale(.4) rotate(-20deg)", opacity: 0 }, { transform: "none", opacity: 1 }],
      { duration: 520, delay: 90, easing: SPRING, fill: "backwards" },
    );
    startTimer(entry);

    // too many in this corner: the oldest one leaves
    const visible = [...stack.children].filter((s) => !s.dataset.leaving);
    for (let i = cfg.maxVisible; i < visible.length; i++) {
      const old = [...live.values()].find((e) => e.slot === visible[i]);
      if (old) dismiss(old);
    }
  }

  function fill(entry, n) {
    const { card } = entry;
    card.dataset.type = n.type;
    const rgb = C.rgb(n.color);
    if (rgb) card.style.setProperty("--c", rgb);
    else card.style.removeProperty("--c");
    card.querySelector(".cn-icon").innerHTML = iconFor(n);
    card.querySelector(".cn-t").textContent = n.title || "";
    card.querySelector(".cn-msg").textContent = n.message || "";
    card.querySelector(".cn-msg").hidden = !n.message;
    card.classList.toggle("no-title", !n.title);
  }

  function dismiss(entry) {
    if (entry.leaving) return;
    entry.leaving = true;
    entry.slot.dataset.leaving = "1";
    clearTimeout(entry.timeout);
    if (live.get(entry.key) === entry) live.delete(entry.key);

    const off = C.enterOffset(entry.n.position);
    const out = entry.card.animate(
      [
        { opacity: 1, transform: "none" },
        { opacity: 0, transform: `translate(${off.x * 0.8}px, ${off.y * 0.6}px) scale(.96)` },
      ],
      { duration: 240, easing: EASE_IN, fill: "forwards" },
    );
    out.onfinish = () => {
      const h = entry.slot.offsetHeight;
      const close = entry.slot.animate(
        [
          { height: h + "px", paddingTop: getComputedStyle(entry.slot).paddingTop, paddingBottom: getComputedStyle(entry.slot).paddingBottom },
          { height: "0px", paddingTop: "0px", paddingBottom: "0px" },
        ],
        { duration: 200, easing: "cubic-bezier(.4,0,.2,1)", fill: "forwards" },
      );
      entry.slot.style.overflow = "hidden";
      close.onfinish = () => entry.slot.remove();
    };
  }

  // Interaction prompt -----------------------------------------------------
  const tui = document.getElementById("cn-textui");
  const tuiKey = tui.querySelector(".cn-key");
  const tuiLabel = tui.querySelector(".cn-label");
  let tuiToken = 0;

  function textui(msg) {
    const token = ++tuiToken;
    if (!msg.show) {
      if (!tui.classList.contains("open")) return;
      const side = tui.dataset.pos === "right-center" ? 30 : tui.dataset.pos === "left-center" ? -30 : 0;
      const a = tui.animate(
        [{ opacity: 1, transform: "none" }, { opacity: 0, transform: `translateX(${side}px) scale(.96)` }],
        { duration: 180, easing: EASE_IN, fill: "forwards" },
      );
      a.onfinish = () => {
        if (token !== tuiToken) return;
        tui.classList.remove("open");
        a.cancel();
      };
      return;
    }
    const wasOpen = tui.classList.contains("open");
    tui.getAnimations().forEach((a) => a.cancel());
    tui.dataset.pos = C.textuiPosition(msg.position, cfg.textUIPosition);
    const rgb = C.rgb(msg.color);
    if (rgb) tui.style.setProperty("--c", rgb);
    else tui.style.removeProperty("--c");
    tuiKey.textContent = msg.key || "";
    tuiLabel.textContent = msg.text || "";
    tui.classList.add("open");
    if (wasOpen) {
      tuiLabel.animate([{ opacity: 0.4 }, { opacity: 1 }], { duration: 200 });
      return;
    }
    const side = tui.dataset.pos === "right-center" ? 40 : tui.dataset.pos === "left-center" ? -40 : 0;
    const lift = tui.dataset.pos === "top" ? -16 : tui.dataset.pos === "bottom" ? 16 : 0;
    tui.animate(
      [{ opacity: 0, transform: `translate(${side}px, ${lift}px)` }, { opacity: 1, transform: "none" }],
      { duration: 380, easing: SPRING },
    );
    tuiKey.animate(
      [{ transform: "scale(.5)" }, { transform: "scale(1.12)" }, { transform: "scale(1)" }],
      { duration: 420, delay: 60, easing: "ease-out", fill: "backwards" },
    );
  }

  // Progress bar -----------------------------------------------------------
  const prog = document.getElementById("cn-progress");
  const pLabel = prog.querySelector(".cn-p-label");
  const pPct = prog.querySelector(".cn-p-pct");
  const pFill = prog.querySelector(".cn-p-fill");
  const pHint = prog.querySelector(".cn-p-hint");
  let pRun = null;
  let pToken = 0;

  function progress(msg) {
    const token = ++pToken;
    if (msg.state === "start") {
      prog.getAnimations().forEach((a) => a.cancel());
      prog.classList.remove("done", "cancel");
      prog.classList.add("open");
      pLabel.textContent = msg.label || "";
      pHint.textContent = "";
      if (msg.canCancel) {
        const b = document.createElement("b");
        b.textContent = cfg.cancelKey;
        pHint.append(b, " " + cfg.text.cancelHint);
      }
      const total = C.duration(msg.duration);
      const t0 = performance.now();
      const tick = (now) => {
        if (token !== pToken) return;
        const pct = C.percent(now - t0, total);
        pFill.style.width = ((now - t0) / total) * 100 + "%";
        pPct.textContent = pct + "%";
        if (now - t0 < total) pRun = requestAnimationFrame(tick);
      };
      cancelAnimationFrame(pRun);
      pFill.style.width = "0%";
      pPct.textContent = "0%";
      pRun = requestAnimationFrame(tick);
      prog.animate(
        [{ opacity: 0, transform: "translateY(18px) scale(.97)" }, { opacity: 1, transform: "none" }],
        { duration: 380, easing: SPRING },
      );
      return;
    }

    cancelAnimationFrame(pRun);
    if (!prog.classList.contains("open")) return;
    const ok = msg.state === "done";
    prog.classList.add(ok ? "done" : "cancel");
    pHint.textContent = "";
    if (ok) {
      pFill.style.width = "100%";
      pPct.textContent = "100%";
      pFill.animate([{ filter: "brightness(1.8)" }, { filter: "brightness(1)" }], { duration: 400 });
    } else {
      pLabel.textContent = cfg.text.cancelled;
      prog.animate(
        [
          { transform: "translateX(0)" }, { transform: "translateX(-7px)" }, { transform: "translateX(6px)" },
          { transform: "translateX(-4px)" }, { transform: "translateX(2px)" }, { transform: "translateX(0)" },
        ],
        { duration: 380, easing: "ease-out" },
      );
    }
    setTimeout(() => {
      if (token !== pToken) return;
      const a = prog.animate(
        [{ opacity: 1, transform: "none" }, { opacity: 0, transform: "translateY(10px) scale(.98)" }],
        { duration: 220, easing: EASE_IN, fill: "forwards" },
      );
      a.onfinish = () => {
        if (token !== pToken) return;
        prog.classList.remove("open");
        a.cancel();
      };
    }, ok ? 450 : 900);
  }

  // Messages from Lua -------------------------------------------------------
  function applyConfig(m) {
    if (m.maxVisible > 0) cfg.maxVisible = Math.floor(m.maxVisible);
    cfg.stack = m.stack !== false;
    if (m.textUIPosition) cfg.textUIPosition = C.textuiPosition(m.textUIPosition);
    tui.dataset.pos = cfg.textUIPosition;
    if (m.text) Object.assign(cfg.text, m.text);
    if (m.cancelKey) cfg.cancelKey = String(m.cancelKey);
    const root = document.documentElement.style;
    if (m.scale > 0) root.setProperty("--cn-scale", String(Math.min(2, Math.max(0.6, m.scale))));
    const accent = C.rgb(m.accent);
    if (accent) root.setProperty("--cn-accent", accent);
    if (m.colors) {
      for (const t of C.TYPES) {
        const rgb = C.rgb(m.colors[t]);
        if (rgb) root.setProperty("--cn-" + t, rgb);
      }
    }
  }

  function handle(m) {
    if (!m || typeof m !== "object") return;
    if (m.action === "notify" && m.data) notify(m.data);
    else if (m.action === "textui") textui(m);
    else if (m.action === "progress") progress(m);
    else if (m.action === "config") applyConfig(m);
  }
  window.addEventListener("message", (e) => handle(e.data));

  if (inGame) {
    // tell Lua we can take messages; retry until the resource answers
    const ping = () =>
      fetch(`https://${GetParentResourceName()}/ready`, { method: "POST", body: "{}" }).catch(() =>
        setTimeout(ping, 1000),
      );
    ping();
    return;
  }

  // Browser preview (not loaded in game) -----------------------------------
  document.body.classList.add("cn-demo");
  const bar = document.createElement("div");
  bar.id = "cn-demo";
  const demo = {
    Success: () => handle({ action: "notify", data: { title: "Payment received", message: "You were paid $1,250 for the delivery.", type: "success" } }),
    Error: () => handle({ action: "notify", data: { title: "Inventory full", message: "Drop something before picking this up.", type: "error" } }),
    Warning: () => handle({ action: "notify", data: { message: "Police are on the way.", type: "warning" } }),
    Info: () => handle({ action: "notify", data: { title: "Lester", message: "New job in your inbox.", type: "info", icon: "phone" } }),
    "Repeat x2": () => handle({ action: "notify", data: { message: "Police are on the way.", type: "warning" } }),
    Bottom: () => handle({ action: "notify", data: { title: "Bottom", message: "Bottom-center stack", type: "primary", position: "bottom" } }),
    "Prompt on": () => handle({ action: "textui", show: true, key: "E", text: "Open the garage" }),
    "Prompt off": () => handle({ action: "textui", show: false }),
    Progress: () => {
      handle({ action: "progress", state: "start", label: "Picking the lock", duration: 4000, canCancel: true });
      setTimeout(() => handle({ action: "progress", state: "done" }), 4000);
    },
    "Progress cancel": () => {
      handle({ action: "progress", state: "start", label: "Repairing engine", duration: 6000, canCancel: true });
      setTimeout(() => handle({ action: "progress", state: "cancel" }), 2200);
    },
  };
  for (const [label, fn] of Object.entries(demo)) {
    const b = document.createElement("button");
    b.textContent = label;
    b.onclick = fn;
    bar.appendChild(b);
  }
  document.body.appendChild(bar);
})();
