// List menu (ox_lib's registerMenu): arrows move, left / right change a value, Enter picks,
// Backspace / Esc close. The game keeps its input, so only the keys below are used.
(() => {
  const C = CNCore;
  const VISIBLE = 7;
  const root = CUI.el("div", "cn-m-card");
  root.id = "cn-menu";
  root.innerHTML =
    '<div class="cn-m-head"><div class="cn-m-title"></div><div class="cn-m-count"></div></div>' +
    '<div class="cn-m-list"></div><div class="cn-m-desc"></div>';
  document.body.appendChild(root);
  const title = root.querySelector(".cn-m-title");
  const count = root.querySelector(".cn-m-count");
  const list = root.querySelector(".cn-m-list");
  const desc = root.querySelector(".cn-m-desc");

  let menu = null; // { id, options, canClose }
  let sel = 0;
  let top = 0;
  let scroll = []; // per option, 0-based value index
  let checked = []; // per option, boolean or undefined

  const post = (name, data) => CUI.post(name, { id: menu.id, ...data });
  const wrap = (i, n) => (i + n) % n;

  function moved() {
    const o = menu.options[sel];
    const data = { index: sel + 1 };
    if (o.values) data.scroll = scroll[sel] + 1;
    else if (checked[sel] !== undefined) data.checked = checked[sel];
    post("menuMove", data);
  }

  function row(o, i) {
    const r = CUI.el("div", "cn-m-opt" + (i === sel ? " focus" : ""));
    const svg = CUI.icon(o.icon);
    if (svg) {
      const ic = CUI.el("span", "cn-m-icon");
      ic.innerHTML = svg;
      if (o.iconColor) ic.style.color = o.iconColor;
      r.appendChild(ic);
    }
    const body = CUI.el("div", "cn-m-body");
    body.appendChild(CUI.el("div", "cn-m-label", o.label));
    if (o.progress !== undefined && o.progress !== null) {
      const bar = CUI.el("div", "cn-m-bar");
      const fill = CUI.el("i");
      fill.style.width = `${Math.max(0, Math.min(100, o.progress))}%`;
      if (C.rgb(o.colorScheme)) fill.style.background = `rgb(${C.rgb(o.colorScheme)})`;
      bar.appendChild(fill);
      body.appendChild(bar);
    }
    r.appendChild(body);
    if (o.values && o.values.length) {
      const v = CUI.el("div", "cn-m-values");
      v.innerHTML = "<b>‹</b><span></span><b>›</b>";
      v.querySelector("span").textContent = o.values[scroll[i]]?.label ?? "";
      r.appendChild(v);
    } else if (checked[i] !== undefined) {
      r.appendChild(CUI.el("div", "cn-m-check" + (checked[i] ? " on" : "")));
    }
    return r;
  }

  function render() {
    const n = menu.options.length;
    if (sel < top) top = sel;
    if (sel >= top + VISIBLE) top = sel - VISIBLE + 1;
    list.replaceChildren(...menu.options.slice(top, top + VISIBLE).map((o, k) => row(o, top + k)));
    count.textContent = `${sel + 1}/${n}`;
    const o = menu.options[sel];
    const text = (o.values && o.values[scroll[sel]]?.description) || o.description || "";
    desc.textContent = text;
    desc.hidden = !text;
  }

  function show(m) {
    if (!m.show) {
      if (!menu) return;
      menu = null;
      CUI.sfx("close");
      CUI.popOut(root, () => !menu && root.classList.remove("open"));
      return;
    }
    const reopen = menu && menu.id === m.id;
    menu = { id: m.id, options: Array.isArray(m.options) ? m.options : [], canClose: m.canClose !== false };
    if (!menu.options.length) return;
    scroll = menu.options.map((o) => (o.values ? Math.max(0, Math.min(o.values.length - 1, (o.defaultIndex || 1) - 1)) : 0));
    checked = menu.options.map((o) => (typeof o.checked === "boolean" ? o.checked : undefined));
    sel = Math.max(0, Math.min(menu.options.length - 1, (m.start || 1) - 1));
    top = 0;
    title.textContent = m.title || "";
    root.dataset.pos = m.position || CUI.cfg.layout.menu || "top-left";
    render();
    if (!reopen || !root.classList.contains("open")) {
      root.getAnimations().forEach((a) => a.cancel());
      root.classList.add("open");
      CUI.sfx("open");
      CUI.popIn(root, root.dataset.pos.endsWith("right") ? "translateX(24px)" : "translateX(-24px)");
    }
    moved();
  }

  window.addEventListener("keydown", (e) => {
    if (e.isComposing || e.keyCode === 229) return;
    if (!menu) return;
    // a dialog on top (alert, input, the editor) owns the keys while it is open
    if (["cn-alert", "cn-input", "cn-editor"].some((id) => document.getElementById(id)?.classList.contains("open"))) return;
    const n = menu.options.length;
    const o = menu.options[sel];
    switch (e.key) {
      case "ArrowUp":
      case "ArrowDown":
        sel = wrap(sel + (e.key === "ArrowUp" ? -1 : 1), n);
        CUI.sfx("move");
        render();
        moved();
        break;
      case "ArrowLeft":
      case "ArrowRight": {
        if (!o.values || !o.values.length) return;
        scroll[sel] = wrap(scroll[sel] + (e.key === "ArrowLeft" ? -1 : 1), o.values.length);
        CUI.sfx("move");
        render();
        post("menuScroll", { index: sel + 1, scroll: scroll[sel] + 1 });
        break;
      }
      case "Enter": {
        if (checked[sel] !== undefined && !o.values) {
          checked[sel] = !checked[sel];
          CUI.sfx("select");
          render();
          post("menuCheck", { index: sel + 1, checked: checked[sel] });
          return;
        }
        CUI.sfx("select");
        post("menuSelect", { index: sel + 1, scroll: o.values ? scroll[sel] + 1 : undefined, checked: checked[sel] });
        break;
      }
      case "Backspace":
      case "Escape":
        if (menu.canClose) post("menuClose", { key: e.key });
        break;
      default:
        return;
    }
    e.preventDefault();
  });

  CUI.on("menu", show);
})();
