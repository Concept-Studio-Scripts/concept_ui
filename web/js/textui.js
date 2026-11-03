// Interaction prompt ("[E] Open door").
(() => {
  const C = CNCore;
  const cfg = CUI.cfg;
  const { SPRING, EASE_IN } = CUI;

  // interaction prompt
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
    tui.dataset.pos = C.place("textui", msg.position, cfg.layout.textui);
    const rgb = C.rgb(msg.color);
    if (rgb) tui.style.setProperty("--c", rgb);
    else tui.style.removeProperty("--c");
    if (rgb) tui.style.setProperty("--c-on", C.onColour(rgb));
    else tui.style.removeProperty("--c-on");
    tuiKey.textContent = msg.key || "";
    // ox_lib style: no key but an icon -> the icon sits in the keycap
    tuiKey.classList.toggle("icon", !msg.key && !!msg.icon);
    if (!msg.key && msg.icon) {
      tuiKey.innerHTML = CUI.icon(msg.icon, msg.anim);
      tuiKey.style.color = msg.iconColor || "";
    } else tuiKey.style.color = "";
    tuiLabel.textContent = msg.text || "";
    // more keys in the same prompt: [E] Open  [G] Lock
    tui.querySelectorAll(".cn-t-more").forEach((n) => n.remove());
    for (const k of Array.isArray(msg.keys) ? msg.keys : []) {
      const pair = CUI.el("span", "cn-t-more");
      pair.append(CUI.el("span", "cn-key", k.key), CUI.el("span", "cn-label", k.label));
      tui.appendChild(pair);
    }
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

  CUI.on("textui", textui);
})();
