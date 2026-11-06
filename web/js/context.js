// Context menu: clickable options with icons, descriptions, submenus, progress and metadata.
// Mouse or keyboard (arrows + Enter, Esc / Backspace to go back or close).
(() => {
  const C = CNCore;
  const root = CUI.el("div");
  root.id = "cn-context";
  root.innerHTML =
    '<div class="cn-x-head"><button class="cn-x-back" hidden></button><div class="cn-x-title"></div>' +
    '<button class="cn-x-close"></button></div><div class="cn-x-list"></div>';
  document.body.appendChild(root);
  const title = root.querySelector(".cn-x-title");
  const list = root.querySelector(".cn-x-list");
  const backBtn = root.querySelector(".cn-x-back");
  const closeBtn = root.querySelector(".cn-x-close");
  backBtn.innerHTML = CUI.icon("back");
  closeBtn.innerHTML = CUI.icon("close");

  let menu = null; // { id, canBack, canClose, options }
  let focus = -1;

  function selectable(i) {
    const o = menu?.options[i];
    return o && !o.disabled && !o.readOnly;
  }

  function setFocus(i) {
    if (focus !== i && focus >= 0) CUI.sfx("move");
    focus = i;
    [...list.children].forEach((el, j) => el.classList.toggle("focus", j === i));
    list.children[i]?.scrollIntoView({ block: "nearest" });
  }

  function move(dir) {
    if (!menu) return;
    const n = menu.options.length;
    for (let k = 1; k <= n; k++) {
      const i = (focus + dir * k + n * 2) % n;
      if (selectable(i)) return setFocus(i);
    }
  }

  function render(m) {
    title.textContent = m.title || "";
    backBtn.hidden = !m.canBack;
    closeBtn.hidden = m.canClose === false;
    list.textContent = "";
    m.options.forEach((o, i) => {
      const row = CUI.el("div", "cn-x-opt");
      if (o.disabled) row.classList.add("disabled");
      if (o.readOnly) row.classList.add("readonly");
      const rgb = C.rgb(o.iconColor);
      if (rgb) row.style.setProperty("--ic", rgb);
      const pRgb = C.rgb(o.colorScheme);
      if (pRgb) row.style.setProperty("--pc", pRgb);

      const icon = CUI.icon(o.icon);
      if (icon) {
        const tile = CUI.el("div", "cn-x-icon");
        tile.innerHTML = icon;
        row.appendChild(tile);
      }
      const text = CUI.el("div", "cn-x-text");
      text.appendChild(CUI.el("div", "cn-x-name", o.title || ""));
      if (o.description) text.appendChild(CUI.el("div", "cn-x-desc", o.description));
      if (typeof o.progress === "number") {
        const bar = CUI.el("div", "cn-x-bar");
        const f = CUI.el("i");
        f.style.width = Math.max(0, Math.min(100, o.progress)) + "%";
        bar.appendChild(f);
        text.appendChild(bar);
      }
      if ((Array.isArray(o.metadata) && o.metadata.length) || o.image) {
        const meta = CUI.el("div", "cn-x-meta");
        if (o.image) {
          const img = CUI.el("img", "cn-x-img");
          img.src = o.image;
          img.alt = "";
          meta.appendChild(img);
        }
        for (const md of o.metadata || []) {
          const line = CUI.el("div");
          if (md.label) line.appendChild(CUI.el("span", null, md.label));
          line.appendChild(CUI.el("b", null, md.value ?? ""));
          meta.appendChild(line);
        }
        text.appendChild(meta);
      }
      row.appendChild(text);
      if (o.arrow) {
        const arr = CUI.el("div", "cn-x-arrow");
        arr.innerHTML = CUI.icon("arrow");
        row.appendChild(arr);
      }
      row.addEventListener("mouseenter", () => selectable(i) && setFocus(i));
      row.addEventListener("click", () => pick(i));
      list.appendChild(row);
      row.animate([{ opacity: 0, transform: "translateX(18px)" }, { opacity: 1, transform: "none" }], {
        duration: 340,
        delay: Math.min(i, 10) * 28,
        easing: CUI.SPRING,
        fill: "backwards",
      });
    });
    focus = -1;
  }

  function pick(i) {
    if (!menu || !selectable(i)) return;
    list.children[i].animate([{ transform: "translateX(-6px) scale(.98)", opacity: 0.7 }, { transform: "translateX(-6px)", opacity: 1 }], { duration: 200, easing: CUI.EASE_OUT });
    CUI.sfx("select");
    CUI.post("contextSelect", { id: menu.id, index: i + 1 });
  }

  function back() {
    if (menu?.canBack) CUI.post("contextBack", { id: menu.id });
    else if (menu && menu.canClose !== false) CUI.post("contextClose", { id: menu.id });
  }

  function show(m) {
    if (!m.show) {
      if (!menu) return;
      menu = null;
      CUI.sfx("close");
      document.body.classList.remove("cn-ctx-right", "cn-ctx-left");
      CUI.popOut(root, () => !menu && root.classList.remove("open"), "translateX(24px)");
      return;
    }
    const wasOpen = !!menu;
    menu = { id: m.id, canBack: !!m.canBack, canClose: m.canClose !== false, options: m.options || [] };
    root.getAnimations().forEach((a) => a.cancel());
    root.classList.add("open");
    // notifications on the same side move aside
    document.body.classList.add(root.dataset.side === "left" ? "cn-ctx-left" : "cn-ctx-right");
    render(m);
    if (!wasOpen) {
      CUI.popIn(root, "translateX(32px)");
      CUI.sfx("open");
    }
  }

  backBtn.addEventListener("click", back);
  closeBtn.addEventListener("click", () => menu && CUI.post("contextClose", { id: menu.id }));
  window.addEventListener("keydown", (e) => {
    if (e.isComposing || e.keyCode === 229) return;
    if (!menu || ["cn-alert", "cn-input", "cn-editor"].some((id) => document.getElementById(id)?.classList.contains("open"))) return;
    if (e.key === "ArrowDown") move(1);
    else if (e.key === "ArrowUp") move(-1);
    else if (e.key === "Enter" && focus >= 0) pick(focus);
    else if (e.key === "Escape" || e.key === "Backspace") back();
    else return;
    e.preventDefault();
  });

  CUI.on("context", show);
})();
