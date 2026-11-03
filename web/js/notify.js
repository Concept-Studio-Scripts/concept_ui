// Notifications.
(() => {
  const C = CNCore;
  const cfg = CUI.cfg;
  const { SPRING, EASE_IN } = CUI;

  // notifications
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
      position: C.place("notify", raw.position, cfg.layout.notify),
      icon: raw.icon ? String(raw.icon) : null,
      anim: raw.anim,
      color: raw.color,
      showDuration: raw.showDuration !== false,
    };
    if (!n.title && !n.message) return;
    CUI.sfx(n.type === "error" ? "error" : "notify");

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
        { opacity: 0, transform: `translate(${off.x}px, ${off.y}px) scale(.94)` },
        { opacity: 1, transform: "none" },
      ],
      { duration: 460, easing: SPRING },
    );
    // the icon is an SVG or a Font Awesome <i>
    card.querySelector(".cn-icon > *")?.animate(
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
    if (rgb) card.style.setProperty("--c-on", C.onColour(rgb));
    else card.style.removeProperty("--c-on");
    card.querySelector(".cn-icon").innerHTML = CUI.icon(n.icon, n.anim) || CUI.icon(n.type);
    card.querySelector(".cn-timer").hidden = !n.showDuration;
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

  CUI.on("notify", (m) => m.data && notify(m.data));
})();
