// Notifications.
(() => {
  const C = CNCore;
  const cfg = CUI.cfg;
  const { SPRING, EASE_IN } = CUI;

  // notifications
  const stacks = new Map();
  const live = new Map(); // stackKey -> entry
  const slotEntry = new WeakMap(); // card slot -> entry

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
    if (!n.title && !n.message) return null;
    batchSound = batchSound === "error" || n.type === "error" ? "error" : "notify";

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
      return null;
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
    slotEntry.set(slot, entry);
    fill(entry, n);

    const stack = stackFor(n.position);
    stack.prepend(slot);
    live.set(key, entry);
    entry.stack = stack;
    return entry;
  }

  // Notifications that arrive together (one script sending ten, a server burst) go in once per frame:
  // one sound, one layout, and a card that would be pushed out at once is never drawn.
  const queue = [];
  let queued = false;
  let raf = 0;
  let timer = 0;
  let batchSound = null;

  function add(raw) {
    queue.push(raw);
    if (queued) return;
    queued = true;
    raf = requestAnimationFrame(flush);
    timer = setTimeout(flush, 50); // (a page that draws no frames still shows them)
  }

  function flush() {
    cancelAnimationFrame(raf);
    clearTimeout(timer);
    queued = false;
    if (!queue.length) return;
    batchSound = null;
    const fresh = [];
    for (const raw of queue.splice(0, queue.length)) {
      const entry = notify(raw);
      if (entry) fresh.push(entry);
    }
    if (batchSound) CUI.sfx(batchSound);

    // too many in a corner: the oldest leave; one that came in this batch and is already out goes unseen
    for (const stack of new Set(fresh.map((e) => e.stack))) {
      const visible = [...stack.children].filter((x) => !x.dataset.leaving);
      for (let i = cfg.maxVisible; i < visible.length; i++) {
        const old = slotEntry.get(visible[i]);
        if (!old) continue;
        if (fresh.includes(old)) drop(old);
        else dismiss(old);
      }
    }

    // grow the slots so older cards glide aside, then spring the cards in (all heights read in one go)
    const shown = fresh.filter((e) => !e.dropped);
    const heights = shown.map((e) => e.slot.offsetHeight);
    shown.forEach((entry, i) => {
      entry.slot.animate([{ height: "0px", overflow: "hidden" }, { height: heights[i] + "px", overflow: "hidden" }], {
        duration: 240,
        easing: "cubic-bezier(.2,.8,.2,1)",
      });
      const off = C.enterOffset(entry.n.position);
      entry.card.animate(
        [
          { opacity: 0, transform: `translate(${off.x}px, ${off.y}px) scale(.94)` },
          { opacity: 1, transform: "none" },
        ],
        { duration: 460, easing: SPRING },
      );
      // the icon is an SVG or a Font Awesome <i>
      entry.card.querySelector(".cn-icon > *")?.animate(
        [{ transform: "scale(.4) rotate(-20deg)", opacity: 0 }, { transform: "none", opacity: 1 }],
        { duration: 520, delay: 90, easing: SPRING, fill: "backwards" },
      );
      startTimer(entry);
    });
  }

  // a card that never reached the screen: gone at once, no animation
  function drop(entry) {
    entry.dropped = true;
    entry.leaving = true;
    clearTimeout(entry.timeout);
    entry.timerAnim?.cancel();
    if (live.get(entry.key) === entry) live.delete(entry.key);
    slotEntry.delete(entry.slot);
    entry.slot.remove();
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
      close.onfinish = () => {
        slotEntry.delete(entry.slot);
        entry.slot.remove();
      };
    };
  }

  CUI.on("notify", (m) => m.data && add(m.data));
})();
