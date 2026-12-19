// Skill check: press the shown key while the needle is inside the zone.
(() => {
  const C = CNCore;
  const R = 44;
  const LEN = 2 * Math.PI * R;
  const BASE_MS = 1900; // one full turn at speed 1

  const root = CUI.el("div");
  root.id = "cn-skill";
  root.innerHTML =
    `<svg viewBox="0 0 100 100"><circle class="cn-s-track" cx="50" cy="50" r="${R}"/>` +
    `<circle class="cn-s-zone" cx="50" cy="50" r="${R}" transform="rotate(-90 50 50)"/>` +
    '<g class="cn-s-needle"><rect x="48.4" y="1" width="3.2" height="14" rx="1.6"/></g></svg>' +
    '<div class="cn-s-key"></div><div class="cn-s-pips"></div>';
  document.body.appendChild(root);
  const zone = root.querySelector(".cn-s-zone");
  const needle = root.querySelector(".cn-s-needle");
  const keyEl = root.querySelector(".cn-s-key");
  const pips = root.querySelector(".cn-s-pips");

  let run = null; // { stages, i, start, size, speed, key, t0, raf }

  function arc(start, size) {
    // the zone circle is rotated -90deg in the svg, so 0 = top and it runs clockwise like the needle
    zone.setAttribute("stroke-dasharray", `${(size / 360) * LEN} ${LEN}`);
    zone.setAttribute("stroke-dashoffset", String(-(start / 360) * LEN));
  }

  function stage() {
    const s = run.stages[run.i];
    run.paused = false;
    run.size = s.areaSize;
    run.speed = s.speedMultiplier;
    run.start = C.skillZoneStart(s.areaSize, Math.random());
    run.key = s.key;
    run.t0 = performance.now();
    run.angle = 0;
    needle.style.transform = "rotate(0deg)";
    arc(run.start, run.size);
    keyEl.textContent = s.key.toUpperCase();
    [...pips.children].forEach((p, j) => p.classList.toggle("now", j === run.i));
    root.classList.remove("hit", "miss");
    keyEl.animate([{ transform: "scale(.6)", opacity: 0 }, { transform: "none", opacity: 1 }], { duration: 260, easing: CUI.SPRING });
    const tick = (now) => {
      if (!run) return;
      const angle = ((now - run.t0) / (BASE_MS / run.speed)) * 360;
      needle.style.transform = `rotate(${Math.min(angle, 360)}deg)`;
      run.angle = angle;
      if (angle >= 360) return finish(false);
      run.raf = requestAnimationFrame(tick);
    };
    run.raf = requestAnimationFrame(tick);
  }

  function finish(ok) {
    if (!run) return;
    cancelAnimationFrame(run.raf);
    const done = run;
    run = null;
    root.classList.add(ok ? "hit" : "miss");
    if (!ok) {
      CUI.sfx("error");
      root.animate(
        [{ transform: "translateX(0)" }, { transform: "translateX(-8px)" }, { transform: "translateX(7px)" }, { transform: "translateX(0)" }],
        { duration: 320 },
      );
    }
    CUI.post("skillResult", { ok, id: done.id });
    setTimeout(() => !run && CUI.popOut(root, () => !run && root.classList.remove("open"), "scale(.9)"), ok ? 250 : 500);
  }

  function press(key) {
    if (!run || run.paused) return; // (between two rounds the old key and zone are still there)
    if (key !== run.key || !C.skillHit(run.angle, run.start, run.size)) return finish(false);
    pips.children[run.i]?.classList.add("ok");
    CUI.sfx("select");
    run.i++;
    if (run.i >= run.stages.length) return finish(true);
    run.paused = true;
    cancelAnimationFrame(run.raf);
    root.classList.add("hit");
    root.querySelector("svg").animate([{ transform: "scale(1.06)" }, { transform: "scale(1)" }], { duration: 220 });
    setTimeout(() => run && stage(), 160);
  }

  function start(m) {
    if (!m.show) {
      if (run) {
        cancelAnimationFrame(run.raf);
        run = null;
        CUI.popOut(root, () => root.classList.remove("open"));
      }
      return;
    }
    const keys = (Array.isArray(m.inputs) && m.inputs.length ? m.inputs : ["e"]).map((k) => String(k).toLowerCase().slice(0, 1));
    const diffs = Array.isArray(m.difficulty) ? m.difficulty : [m.difficulty];
    const stages = diffs.slice(0, 20).map((d) => ({
      ...C.skillDifficulty(d),
      key: keys[Math.floor(Math.random() * keys.length)],
    }));
    pips.textContent = "";
    if (stages.length > 1) stages.forEach(() => pips.appendChild(CUI.el("i")));
    root.getAnimations().forEach((a) => a.cancel());
    root.classList.add("open");
    root.classList.remove("hit", "miss");
    run = { id: m.id, stages, i: 0 };
    CUI.popIn(root, "scale(.8)");
    stage();
  }

  window.addEventListener("keydown", (e) => {
    if (!run || e.repeat || e.key.length !== 1) return;
    press(e.key.toLowerCase());
  });

  CUI.on("skill", start);
})();
