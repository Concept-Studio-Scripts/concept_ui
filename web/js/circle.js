// Circular progress (ProgressCircle).
(() => {
  const C = CNCore;
  const R = 34;
  const LEN = 2 * Math.PI * R;

  const root = CUI.el("div");
  root.id = "cn-circle";
  root.innerHTML =
    `<div class="cn-c-ring"><svg viewBox="0 0 80 80"><circle class="cn-c-track" cx="40" cy="40" r="${R}"/>` +
    `<circle class="cn-c-fill" cx="40" cy="40" r="${R}" stroke-dasharray="${LEN}" stroke-dashoffset="${LEN}"/></svg>` +
    '<span class="cn-c-pct">0%</span></div><div class="cn-c-label"></div><div class="cn-c-hint"></div>';
  document.body.appendChild(root);
  const fill = root.querySelector(".cn-c-fill");
  const pct = root.querySelector(".cn-c-pct");
  const label = root.querySelector(".cn-c-label");
  const hint = root.querySelector(".cn-c-hint");
  let raf = null;
  let token = 0;

  let shown = -1; // the number on screen: the text is only rewritten when it changes (not every frame)
  function set(p) {
    fill.style.strokeDashoffset = String(LEN * (1 - p / 100));
    const n = Math.floor(p);
    if (n !== shown) {
      shown = n;
      pct.textContent = n + "%";
    }
  }

  function progress(m) {
    const t = ++token;
    if (m.state === "start") {
      root.getAnimations().forEach((a) => a.cancel());
      root.classList.remove("done", "cancel");
      root.dataset.pos = m.position === "bottom" ? "bottom" : "middle";
      root.classList.add("open");
      label.textContent = m.label || "";
      hint.textContent = "";
      if (m.canCancel) {
        hint.append(CUI.el("b", null, CUI.cfg.cancelKey), " " + CUI.cfg.text.cancelHint);
      }
      const total = C.duration(m.duration);
      const t0 = performance.now();
      cancelAnimationFrame(raf);
      shown = -1; // (a new run always writes its first number)
      set(0);
      const tick = (now) => {
        if (t !== token) return;
        set(Math.min(100, ((now - t0) / total) * 100));
        if (now - t0 < total) raf = requestAnimationFrame(tick);
      };
      raf = requestAnimationFrame(tick);
      CUI.popIn(root, "scale(.85)");
      return;
    }

    cancelAnimationFrame(raf);
    if (!root.classList.contains("open")) return;
    const ok = m.state === "done";
    root.classList.add(ok ? "done" : "cancel");
    hint.textContent = "";
    if (ok) set(100);
    else label.textContent = CUI.cfg.text.cancelled;
    root.querySelector(".cn-c-ring").animate(
      ok
        ? [{ transform: "scale(1)" }, { transform: "scale(1.08)" }, { transform: "scale(1)" }]
        : [{ transform: "translateX(0)" }, { transform: "translateX(-6px)" }, { transform: "translateX(5px)" }, { transform: "translateX(0)" }],
      { duration: 360, easing: "ease-out" },
    );
    setTimeout(() => {
      if (t !== token) return;
      CUI.popOut(root, () => t === token && root.classList.remove("open"), "scale(.9)");
    }, ok ? 450 : 900);
  }

  CUI.on("progress", (m) => m.style === "circle" && progress(m));
})();
