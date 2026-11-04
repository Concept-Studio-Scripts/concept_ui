// Radial menu: a ring of wedges. The wedge in the mouse's direction is picked (like a game
// emote wheel), so the cursor never has to land exactly on it. Click picks, the centre goes
// back / closes, right click and Esc go back. More than 8 items get a "More" wedge.
(() => {
  const PER_PAGE = 8;
  const R0 = 36; // inner radius, in the 200 x 200 view box
  const R1 = 98;
  const GAP = 1.6; // degrees between wedges

  const root = CUI.el("div");
  root.id = "cn-radial";
  root.innerHTML =
    '<div class="cn-r-ring"><svg viewBox="-100 -100 200 200"></svg><div class="cn-r-items"></div>' +
    '<button type="button" class="cn-r-center"><span class="cn-r-name"></span><span class="cn-r-hint"></span></button></div>';
  document.body.appendChild(root);
  const ring = root.querySelector(".cn-r-ring");
  const svg = root.querySelector("svg");
  const itemsBox = root.querySelector(".cn-r-items");
  const center = root.querySelector(".cn-r-center");
  const name = root.querySelector(".cn-r-name");
  const hint = root.querySelector(".cn-r-hint");

  let open = false;
  let items = [];
  let sub = false;
  let page = 0;
  let slots = []; // { item, index } or { more: true }
  let hover = -1;
  let wedges = [];
  let key = "z";
  let hold = false;
  let nodes = [];

  const rad = (d) => (d * Math.PI) / 180;
  const pt = (r, d) => `${(r * Math.cos(rad(d))).toFixed(2)} ${(r * Math.sin(rad(d))).toFixed(2)}`;

  function wedge(a0, a1) {
    const large = a1 - a0 > 180 ? 1 : 0;
    return `M${pt(R1, a0)} A${R1} ${R1} 0 ${large} 1 ${pt(R1, a1)} L${pt(R0, a1)} A${R0} ${R0} 0 ${large} 0 ${pt(R0, a0)} Z`;
  }

  function buildSlots() {
    if (items.length <= PER_PAGE) {
      slots = items.map((item, index) => ({ item, index }));
      return;
    }
    const per = PER_PAGE - 1;
    const pages = Math.ceil(items.length / per);
    page %= pages;
    slots = items.slice(page * per, page * per + per).map((item, k) => ({ item, index: page * per + k }));
    slots.push({ more: true });
  }

  function draw() {
    buildSlots();
    const n = Math.max(1, slots.length);
    const step = 360 / n;
    svg.replaceChildren();
    itemsBox.replaceChildren();
    wedges = [];
    nodes = [];
    slots.forEach((s, i) => {
      const mid = -90 + i * step;
      const half = n === 1 ? 179.9 : step / 2 - GAP / 2;
      const p = document.createElementNS("http://www.w3.org/2000/svg", "path");
      p.setAttribute("d", wedge(mid - half, mid + half));
      p.setAttribute("class", "cn-r-wedge");
      svg.appendChild(p);
      wedges.push(p);

      const node = CUI.el("div", "cn-r-item");
      const r = ((R0 + R1) / 2 / 200) * 100;
      node.style.left = `${50 + r * Math.cos(rad(mid))}%`;
      node.style.top = `${50 + r * Math.sin(rad(mid))}%`;
      const label = s.more ? CUI.cfg.text.more : s.item.label;
      const icon = CUI.icon(s.more ? "arrow" : s.item.icon);
      const ic = CUI.el("span", "cn-r-icon");
      if (icon) ic.innerHTML = icon;
      else ic.textContent = (label || "?").trim().charAt(0).toUpperCase();
      if (!s.more && s.item.iconColor) ic.style.color = s.item.iconColor;
      node.append(ic, CUI.el("span", "cn-r-label", label));
      if (!s.more && s.item.menu) node.classList.add("has-menu");
      itemsBox.appendChild(node);
      nodes.push(node);
    });
    setHover(-1);
  }

  function setHover(i) {
    if (i !== hover && i >= 0) CUI.sfx("move");
    hover = i;
    wedges.forEach((w, k) => w.classList.toggle("on", k === i));
    nodes.forEach((n, k) => n.classList.toggle("on", k === i));
    const s = slots[i];
    name.textContent = s ? (s.more ? CUI.cfg.text.more : s.item.label) : "";
    hint.textContent = s ? "" : sub ? CUI.cfg.text.back : CUI.cfg.text.close;
    center.classList.toggle("idle", !s);
  }

  /** Which wedge lies in the direction of the point, or -1 for the middle. */
  function slotAt(x, y) {
    const box = ring.getBoundingClientRect();
    const dx = x - (box.left + box.width / 2);
    const dy = y - (box.top + box.height / 2);
    const dist = Math.hypot(dx, dy) / (box.width / 2);
    if (dist < R0 / 100 || !slots.length) return -1;
    const deg = ((Math.atan2(dy, dx) * 180) / Math.PI + 90 + 360) % 360;
    const step = 360 / slots.length;
    return Math.round(deg / step) % slots.length;
  }

  function pick(i) {
    const s = slots[i];
    if (!s) return back();
    if (s.more) {
      page++;
      draw();
      return;
    }
    CUI.sfx("select");
    CUI.post("radialClick", { index: s.index + 1 });
  }

  const back = () => CUI.post(sub ? "radialBack" : "radialClose");

  /** Left stick (-1..1): the wedge it points at, like the mouse direction. */
  function aim(x, y) {
    if (!slots.length) return;
    if (Math.hypot(x, y) < 0.5) return setHover(-1);
    const deg = ((Math.atan2(y, x) * 180) / Math.PI + 90 + 360) % 360;
    const i = Math.round(deg / (360 / slots.length)) % slots.length;
    if (i !== hover) setHover(i);
  }

  function show(m) {
    if (m.op === "aim") {
      if (open) aim(Number(m.x) || 0, Number(m.y) || 0);
      return;
    }
    if (!m.show) {
      if (!open) return;
      open = false;
      CUI.sfx("close");
      CUI.popOut(ring, () => !open && root.classList.remove("open"), "scale(.9)");
      return;
    }
    const fresh = !open || sub !== !!m.sub || items !== m.items;
    if (typeof m.key === "string") key = m.key.toLowerCase();
    hold = m.hold === true;
    items = Array.isArray(m.items) ? m.items : [];
    if (sub !== !!m.sub) page = 0;
    sub = !!m.sub;
    draw();
    if (!open) {
      open = true;
      CUI.sfx("open");
      root.classList.add("open");
      ring.getAnimations().forEach((a) => a.cancel());
      CUI.popIn(ring, "scale(.86) rotate(-8deg)");
    } else if (fresh) {
      itemsBox.animate([{ opacity: 0, transform: "scale(.94)" }, { opacity: 1, transform: "none" }], { duration: 180, easing: CUI.EASE_OUT });
    }
  }

  root.addEventListener("mousemove", (e) => {
    if (!open) return;
    const i = slotAt(e.clientX, e.clientY);
    if (i !== hover) setHover(i);
  });
  root.addEventListener("click", (e) => {
    if (!open) return;
    pick(slotAt(e.clientX, e.clientY));
  });
  root.addEventListener("contextmenu", (e) => {
    e.preventDefault();
    if (open) back();
  });
  window.addEventListener("keydown", (e) => {
    if (e.isComposing || e.keyCode === 229) return;
    if (!open || e.repeat) return;
    if (e.key === "Escape" || e.key === "Backspace") back();
    else if (e.key === "Enter" && hover >= 0) pick(hover);
    // the radial key again closes it (toggle mode)
    else if (!hold && e.key.toLowerCase() === key) CUI.post("radialClose");
  });
  window.addEventListener("keyup", (e) => {
    // hold mode: letting go of the key picks the wedge under the cursor
    if (open && hold && e.key.toLowerCase() === key) hover >= 0 ? pick(hover) : CUI.post("radialClose");
  });

  CUI.on("radial", show);
})();
