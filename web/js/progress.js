// Linear progress bar (the circle lives in circle.js).
(() => {
  const C = CNCore;
  const cfg = CUI.cfg;
  const { SPRING, EASE_IN } = CUI;

  // progress bar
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
      let shownPct = 0;
      const tick = (now) => {
        if (token !== pToken) return;
        const pct = C.percent(now - t0, total);
        pFill.style.transform = `translateX(${((now - t0) / total) * 100 - 100}%)`;
        // the text only when the number changes: rewriting it every frame re-lays the bar out 60 times a second
        if (pct !== shownPct) {
          shownPct = pct;
          pPct.textContent = pct + "%";
        }
        if (now - t0 < total) pRun = requestAnimationFrame(tick);
      };
      cancelAnimationFrame(pRun);
      pFill.style.transform = "translateX(-100%)";
      pPct.textContent = "0%";
      shownPct = 0;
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
      pFill.style.transform = "none";
      pPct.textContent = "100%";
      pFill.animate([{ opacity: 0.55 }, { opacity: 1 }], { duration: 400 });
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

  CUI.on("progress", (m) => (m.style === "circle" ? null : progress(m)));
})();
