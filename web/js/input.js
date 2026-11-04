// Input dialog: the same rows and return values as ox_lib's inputDialog.
// Enter submits (except in a text area), Esc cancels. Empty fields return null.
(() => {
  const back = CUI.el("div");
  back.id = "cn-input";
  back.innerHTML =
    '<form class="cn-a-card" novalidate><div class="cn-a-head"></div><div class="cn-i-rows"></div>' +
    '<div class="cn-a-btns"><button type="button" class="cn-btn ghost" data-r="cancel"></button>' +
    '<button type="submit" class="cn-btn solid" data-r="confirm"></button></div></form>';
  document.body.appendChild(back);
  const card = back.querySelector("form");
  const head = back.querySelector(".cn-a-head");
  const list = back.querySelector(".cn-i-rows");
  const btnCancel = back.querySelector('[data-r="cancel"]');
  const btnOk = back.querySelector('[data-r="confirm"]');

  let open = false;
  let id = 0;
  let allowCancel = true;
  let fields = [];

  const pad = (n) => String(n).padStart(2, "0");
  const isNum = (v) => typeof v === "number" && Number.isFinite(v);

  // date <-> the "YYYY-MM-DD" an <input type="date"> uses
  function toDateInput(v) {
    if (v === undefined || v === null || v === "") return "";
    const d = new Date(v);
    if (Number.isNaN(d.getTime())) return "";
    return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
  }
  function fromDateInput(s, row) {
    if (!s) return null;
    const [y, m, d] = s.split("-").map(Number);
    const date = new Date(y, m - 1, d);
    if (!row.returnString) return date.getTime();
    return (row.format || "DD/MM/YYYY").replace(/YYYY|MM|DD|M|D/g, (t) =>
      ({ YYYY: y, MM: pad(m), DD: pad(d), M: m, D: d })[t]);
  }
  function toTimeInput(v) {
    if (typeof v === "string" && /^\d{1,2}:\d{2}/.test(v)) return v.slice(0, 5).padStart(5, "0");
    if (!isNum(v)) return "";
    const d = new Date(v);
    return `${pad(d.getHours())}:${pad(d.getMinutes())}`;
  }

  function box(tag, row) {
    const e = CUI.el(tag, "cn-i-box");
    e.disabled = !!row.disabled;
    if (row.placeholder) e.placeholder = row.placeholder;
    return e;
  }

  // One builder per row type: returns { control, value(), ok() }.
  const BUILD = {
    input(row) {
      const e = box("input", row);
      e.type = row.password ? "password" : "text";
      if (row.default !== undefined && row.default !== null) e.value = String(row.default);
      if (row.maxLength) e.maxLength = row.maxLength;
      return {
        control: e,
        value: () => (e.value === "" ? null : e.value),
        ok: () => !(row.required && !e.value.trim()) && !(row.minLength && e.value.length < row.minLength),
      };
    },

    textarea(row) {
      const e = box("textarea", row);
      e.rows = row.min || 3;
      if (row.default !== undefined && row.default !== null) e.value = String(row.default);
      if (row.maxLength) e.maxLength = row.maxLength;
      if (row.autosize) {
        const grow = () => { e.style.height = "auto"; e.style.height = `${e.scrollHeight}px`; };
        e.addEventListener("input", grow);
        requestAnimationFrame(grow);
      }
      return {
        control: e,
        value: () => (e.value === "" ? null : e.value),
        ok: () => !(row.required && !e.value.trim()) && !(row.minLength && e.value.length < row.minLength),
      };
    },

    number(row) {
      const e = box("input", row);
      e.type = "number";
      if (isNum(row.min)) e.min = row.min;
      if (isNum(row.max)) e.max = row.max;
      e.step = isNum(row.step) ? row.step : "any";
      if (isNum(row.default)) e.value = row.default;
      const read = () => {
        if (e.value === "") return null;
        let n = Number(e.value);
        if (!Number.isFinite(n)) return null;
        if (isNum(row.min)) n = Math.max(row.min, n);
        if (isNum(row.max)) n = Math.min(row.max, n);
        return n;
      };
      e.addEventListener("blur", () => { const n = read(); if (n !== null) e.value = n; });
      return { control: e, value: read, ok: () => !(row.required && read() === null) && (e.value === "" || read() !== null) };
    },

    slider(row) {
      const min = isNum(row.min) ? row.min : 0;
      const max = isNum(row.max) ? row.max : 100;
      const wrap = CUI.el("div", "cn-i-slider");
      const e = CUI.el("input");
      e.type = "range";
      e.min = min;
      e.max = max;
      e.step = isNum(row.step) ? row.step : 1;
      e.value = isNum(row.default) ? row.default : min;
      e.disabled = !!row.disabled;
      const out = CUI.el("span", "cn-i-val", e.value);
      e.addEventListener("input", () => { out.textContent = e.value; });
      wrap.append(e, out);
      return { control: wrap, value: () => Number(e.value), ok: () => true };
    },

    checkbox(row) {
      const e = CUI.el("button", "cn-i-check");
      e.type = "button";
      e.disabled = !!row.disabled;
      let on = row.checked === true || row.default === true;
      const paint = () => { e.classList.toggle("on", on); e.setAttribute("aria-checked", String(on)); };
      e.setAttribute("role", "checkbox");
      e.innerHTML = '<i></i><span></span>';
      e.querySelector("span").textContent = row.label || "";
      e.addEventListener("click", () => { on = !on; paint(); });
      paint();
      return { control: e, value: () => on, ok: () => !(row.required && !on), inlineLabel: true };
    },

    select(row) {
      const options = row.options || [];
      const wrap = CUI.el("div", "cn-i-select");
      const btn = CUI.el("button", "cn-i-box cn-i-pick");
      btn.type = "button";
      btn.disabled = !!row.disabled;
      const shown = CUI.el("span");
      const clear = CUI.el("b", "cn-i-clear", "×");
      btn.append(shown, clear);
      const drop = CUI.el("div", "cn-i-drop");
      const search = CUI.el("input", "cn-i-box cn-i-search");
      search.placeholder = CUI.cfg.text.search;
      const items = CUI.el("div", "cn-i-items");
      if (row.searchable || options.length > 8) drop.appendChild(search);
      drop.appendChild(items);
      wrap.append(btn, drop);

      let picked = options.findIndex((o) => o.value === row.default);
      const paint = () => {
        const o = options[picked];
        shown.textContent = o ? o.label : row.placeholder || CUI.cfg.text.select;
        btn.classList.toggle("empty", !o);
        clear.hidden = !(row.clearable && o);
      };
      const fill = () => {
        const q = search.value.trim().toLowerCase();
        items.replaceChildren();
        options.forEach((o, i) => {
          if (q && !o.label.toLowerCase().includes(q)) return;
          const it = CUI.el("button", "cn-i-item" + (i === picked ? " on" : ""), o.label);
          it.type = "button";
          it.addEventListener("click", () => { picked = i; paint(); toggle(false); });
          items.appendChild(it);
        });
      };
      // The list sits in the dialog's flow, so it opens by growing (and closes by shrinking) instead of
      // pushing the dialog in one frame. Height for ~0.2 s, then nothing runs.
      let isOpen = false;
      let settle = 0; // the timer that tidies up after the animation (a timer, so a page without frames still settles)
      const toggle = (state) => {
        if (state === isOpen) return;
        isOpen = state;
        clearTimeout(settle);
        drop.getAnimations().forEach((a) => a.cancel());
        drop.style.overflow = "hidden";
        wrap.classList.toggle("up", state); // the arrow turns at once, the list follows
        const h0 = wrap.classList.contains("open") ? drop.offsetHeight : 0;
        if (state) {
          wrap.classList.add("open");
          search.value = "";
          fill();
          if (drop.contains(search)) search.focus({ preventScroll: true });
          const h = drop.offsetHeight;
          // (opened again while still closing: grow from where it is)
          const from = h0 ? { height: h0 + "px", opacity: 1 } : { height: "0px", marginTop: "0px", opacity: 0 };
          drop.animate([from, { height: h + "px", opacity: 1 }], { duration: 180, easing: CUI.EASE_OUT });
          items.animate([{ transform: "translateY(-6px)" }, { transform: "none" }], { duration: 220, easing: CUI.EASE_OUT });
          settle = setTimeout(() => {
            [drop, items].forEach((n) => n.getAnimations().forEach((a) => a.cancel()));
            drop.style.overflow = "";
          }, 230);
        } else {
          drop.animate([{ height: h0 + "px", opacity: 1 }, { height: "0px", marginTop: "0px", opacity: 0 }], { duration: 130, easing: CUI.EASE_IN, fill: "forwards" });
          settle = setTimeout(() => {
            wrap.classList.remove("open");
            drop.getAnimations().forEach((a) => a.cancel());
            drop.style.overflow = "";
          }, 140);
        }
      };
      wrap._close = () => toggle(false);
      btn.addEventListener("click", (e) => {
        if (e.target === clear) { picked = -1; paint(); return; }
        toggle(!isOpen);
      });
      search.addEventListener("input", fill);
      // Enter in the search box picks the first match instead of sending the form
      search.addEventListener("keydown", (e) => {
        if (e.isComposing || e.keyCode === 229) return;
        if (e.key !== "Enter") return;
        e.preventDefault();
        items.querySelector(".cn-i-item")?.click();
      });
      paint();
      return {
        control: wrap,
        value: () => (options[picked] ? options[picked].value : null),
        ok: () => !(row.required && !options[picked]),
      };
    },

    "multi-select"(row) {
      const options = row.options || [];
      const wrap = CUI.el("div", "cn-i-chips");
      const chosen = new Set(Array.isArray(row.default) ? row.default : []);
      options.forEach((o) => {
        const c = CUI.el("button", "cn-i-chip", o.label);
        c.type = "button";
        c.disabled = !!row.disabled;
        c.classList.toggle("on", chosen.has(o.value));
        c.addEventListener("click", () => {
          if (chosen.has(o.value)) chosen.delete(o.value);
          else if (!row.maxSelectedValues || chosen.size < row.maxSelectedValues) chosen.add(o.value);
          c.classList.toggle("on", chosen.has(o.value));
        });
        wrap.appendChild(c);
      });
      const read = () => options.filter((o) => chosen.has(o.value)).map((o) => o.value);
      return { control: wrap, value: () => (chosen.size ? read() : null), ok: () => !(row.required && !chosen.size) };
    },

    date(row) {
      const e = box("input", row);
      e.type = "date";
      e.value = toDateInput(row.default);
      return { control: e, value: () => fromDateInput(e.value, row), ok: () => !(row.required && !e.value) };
    },

    "date-range"(row) {
      const wrap = CUI.el("div", "cn-i-pair");
      const from = box("input", row);
      const to = box("input", row);
      from.type = to.type = "date";
      const d = Array.isArray(row.default) ? row.default : [];
      from.value = toDateInput(d[0]);
      to.value = toDateInput(d[1]);
      wrap.append(from, CUI.el("span", "cn-i-dash", "–"), to);
      return {
        control: wrap,
        value: () => (from.value && to.value ? [fromDateInput(from.value, row), fromDateInput(to.value, row)] : null),
        ok: () => !(row.required && !(from.value && to.value)) && !(from.value && to.value && from.value > to.value),
      };
    },

    time(row) {
      const e = box("input", row);
      e.type = "time";
      e.value = toTimeInput(row.default);
      return {
        control: e,
        value: () => {
          if (!e.value) return null;
          const [h, m] = e.value.split(":").map(Number);
          const d = new Date();
          d.setHours(h, m, 0, 0);
          return d.getTime();
        },
        ok: () => !(row.required && !e.value),
      };
    },

    // a text field with a live swatch: the browser's colour picker does not open in game
    color(row) {
      const wrap = CUI.el("div", "cn-i-color");
      const sw = CUI.el("i");
      const e = box("input", row);
      e.type = "text";
      e.maxLength = 7;
      e.placeholder = row.placeholder || "#0055c4";
      e.value = typeof row.default === "string" ? row.default : "";
      const valid = () => /^#[0-9a-f]{6}$/i.test(e.value.trim());
      const paint = () => { sw.style.background = valid() ? e.value.trim() : "transparent"; };
      e.addEventListener("input", paint);
      paint();
      wrap.append(sw, e);
      return {
        control: wrap,
        value: () => (valid() ? e.value.trim().toLowerCase() : null),
        ok: () => (e.value.trim() === "" ? !row.required : valid()),
      };
    },
  };

  function rowNode(row) {
    const f = (BUILD[row.type] || BUILD.input)(row);
    const node = CUI.el("div", "cn-i-row" + (row.disabled ? " disabled" : ""));
    if (!f.inlineLabel && (row.label || row.icon)) {
      const label = CUI.el("div", "cn-i-label");
      const svg = CUI.icon(row.icon);
      if (svg) {
        const ic = CUI.el("span", "cn-i-icon");
        ic.innerHTML = svg;
        if (row.iconColor) ic.style.color = row.iconColor;
        label.appendChild(ic);
      }
      label.appendChild(CUI.el("span", null, row.label || ""));
      if (row.required) label.appendChild(CUI.el("em", null, "*"));
      node.appendChild(label);
    }
    node.appendChild(f.control);
    if (row.description) node.appendChild(CUI.el("div", "cn-i-desc", row.description));
    return { node, ...f };
  }

  function close(values) {
    if (!open) return;
    open = false;
    CUI.sfx(values ? "select" : "close");
    CUI.post("inputResult", { id, values });
    back.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 200, fill: "forwards" }).onfinish = (e) => {
      if (!open) back.classList.remove("open");
      e.target.cancel();
    };
    CUI.popOut(card);
  }

  function submit() {
    let good = true;
    for (const f of fields) {
      const ok = f.ok();
      f.node.classList.toggle("bad", !ok);
      if (!ok) good = false;
    }
    if (!good) {
      CUI.sfx("error");
      card.animate(
        [{ translate: "0" }, { translate: "-8px" }, { translate: "8px" }, { translate: "-4px" }, { translate: "0" }],
        { duration: 280 });
      return;
    }
    close(fields.map((f) => f.value()));
  }

  function show(m) {
    if (!m.show) {
      if (!open) return;
      open = false;
      CUI.popOut(back, () => !open && back.classList.remove("open"), "none");
      return;
    }
    open = true;
    id = m.id;
    allowCancel = m.allowCancel !== false;
    back.getAnimations().forEach((a) => a.cancel());
    head.textContent = m.heading || "";
    head.hidden = !m.heading;
    fields = (Array.isArray(m.rows) ? m.rows : []).map(rowNode);
    list.replaceChildren(...fields.map((f) => f.node));
    btnOk.textContent = CUI.cfg.text.confirm;
    btnCancel.textContent = CUI.cfg.text.cancel;
    btnCancel.hidden = !allowCancel;
    card.dataset.size = ["xs", "sm", "md", "lg", "xl"].includes(m.size) ? m.size : "md";
    back.classList.add("open");
    back.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 220 });
    CUI.popIn(card, "translateY(20px) scale(.95)");
    CUI.sfx("open");
    const first = list.querySelector("input:not([disabled]), textarea:not([disabled])");
    list.scrollTop = 0;
    (first || btnOk).focus({ preventScroll: true });
  }

  card.addEventListener("submit", (e) => { e.preventDefault(); submit(); });
  card.addEventListener("input", (e) => e.target.closest(".cn-i-row")?.classList.remove("bad"));
  card.addEventListener("click", (e) => e.target.closest(".cn-i-row")?.classList.remove("bad"));
  btnCancel.addEventListener("click", () => close(null));
  window.addEventListener("keydown", (e) => {
    if (e.isComposing || e.keyCode === 229) return;
    if (!open || e.key !== "Escape") return;
    const dropOpen = list.querySelector(".cn-i-select.open");
    if (dropOpen) dropOpen._close ? dropOpen._close() : dropOpen.classList.remove("open");
    else if (allowCancel) close(null);
  });

  CUI.on("input", show);
})();
