// /cuitest: the caption at the top of the screen, and a few probes the Lua runner uses to see
// that the page answers and that nothing stayed open.
(() => {
  const css = document.createElement("style");
  css.textContent = `
#cn-selftest { position: fixed; top: 2.2vh; left: 50%; transform: translateX(-50%); z-index: 9999; max-width: 46vw;
  padding: 10px 16px; border-radius: 10px; background: rgba(12, 14, 20, .92); color: #f2f4f8; font: 500 14px/1.4 system-ui, sans-serif;
  box-shadow: 0 6px 24px rgba(0, 0, 0, .35); display: none; text-align: center; pointer-events: none; overflow-wrap: anywhere; }
#cn-selftest.open { display: block; }
#cn-selftest .st-step { font-size: 12px; opacity: .65; }
#cn-selftest .st-title { font-weight: 700; font-size: 15px; }
#cn-selftest .st-ask { margin-top: 6px; color: #fde68a; }
#cn-selftest .st-keys { font-size: 12px; opacity: .75; }`;
  document.head.appendChild(css);

  const box = document.createElement("div");
  box.id = "cn-selftest";
  box.innerHTML = '<div class="st-step"></div><div class="st-title"></div><div class="st-text"></div><div class="st-ask"></div><div class="st-keys"></div>';
  document.body.appendChild(box);
  const part = (c) => box.querySelector(c);

  // parts that count as "still open" after a step; notifications fade on their own and are left out
  const PARTS = ["cn-textui", "cn-progress", "cn-circle", "cn-alert", "cn-input", "cn-context", "cn-menu", "cn-radial", "cn-skill", "cn-editor"];
  // buttons the runner may press, so a dialog can be answered without a mouse
  const CLICK = { inputOk: '#cn-input [data-r="confirm"]', inputCancel: '#cn-input [data-r="cancel"]', alertOk: '#cn-alert [data-r="confirm"]' };

  CUI.on("selftest", (m) => {
    switch (m.op) {
      case "step":
        part(".st-step").textContent = m.total ? `${m.index} / ${m.total}` : "";
        part(".st-title").textContent = m.title || "";
        part(".st-text").textContent = m.text || "";
        part(".st-ask").textContent = "";
        part(".st-keys").textContent = "";
        box.classList.add("open");
        break;
      case "ask":
        part(".st-ask").textContent = m.question || "";
        part(".st-keys").textContent = m.keys || "";
        box.classList.add("open");
        break;
      case "hide":
        box.classList.remove("open");
        break;
      case "ping":
        CUI.post("selftestPong", { n: m.n });
        break;
      case "state": {
        const open = PARTS.filter((id) => {
          const e = document.getElementById(id);
          return e && e.classList.contains("open");
        });
        CUI.post("selftestState", { n: m.n, open });
        break;
      }
      case "click": {
        const e = CLICK[m.target] && document.querySelector(CLICK[m.target]);
        if (e) e.click();
        CUI.post("selftestState", { n: m.n, clicked: !!e });
        break;
      }
    }
  });
})();
