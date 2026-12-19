// Alert dialog: header, text, Confirm / Cancel. Enter confirms, Esc cancels.
(() => {
  const back = CUI.el("div");
  back.id = "cn-alert";
  back.innerHTML =
    '<div class="cn-a-card"><div class="cn-a-head"></div><div class="cn-a-body"></div>' +
    '<div class="cn-a-btns"><button class="cn-btn ghost" data-r="cancel"></button><button class="cn-btn solid" data-r="confirm"></button></div></div>';
  document.body.appendChild(back);
  const card = back.querySelector(".cn-a-card");
  const head = back.querySelector(".cn-a-head");
  const body = back.querySelector(".cn-a-body");
  const btnCancel = back.querySelector('[data-r="cancel"]');
  const btnOk = back.querySelector('[data-r="confirm"]');
  let open = false;
  let allowCancel = true;

  function close(result) {
    if (!open) return;
    open = false;
    CUI.sfx(result === "confirm" ? "select" : "close");
    CUI.post("alertResult", { result });
    back.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 200, fill: "forwards" }).onfinish = (e) => {
      if (!open) back.classList.remove("open");
      e.target.cancel();
    };
    CUI.popOut(card);
  }

  function show(m) {
    if (!m.show) {
      if (!open) return;
      open = false;
      CUI.popOut(back, () => !open && back.classList.remove("open"), "none");
      return;
    }
    open = true;
    allowCancel = m.cancel !== false;
    back.getAnimations().forEach((a) => a.cancel());
    head.textContent = m.header || "";
    head.hidden = !m.header;
    body.innerHTML = CNCore.miniMarkdown(m.content || "");
    btnOk.textContent = m.labels?.confirm || CUI.cfg.text.confirm;
    btnCancel.textContent = m.labels?.cancel || CUI.cfg.text.cancel;
    btnCancel.hidden = !allowCancel;
    card.dataset.size = ["xs", "sm", "md", "lg", "xl"].includes(m.size) ? m.size : "md";
    back.classList.toggle("top", m.centered === false);
    back.classList.add("open");
    back.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 220 });
    CUI.popIn(card, "translateY(20px) scale(.95)");
    CUI.sfx("open");
    btnOk.focus();
  }

  btnOk.addEventListener("click", () => close("confirm"));
  btnCancel.addEventListener("click", () => close("cancel"));
  window.addEventListener("keydown", (e) => {
    if (e.isComposing || e.keyCode === 229) return;
    if (!open) return;
    if (e.key === "Enter") {
      // Enter presses the focused button: after Tab to Cancel it must not confirm
      e.preventDefault();
      close(document.activeElement === btnCancel ? "cancel" : "confirm");
    }
    else if (e.key === "Escape" && allowCancel) close("cancel");
  });

  CUI.on("alert", show);
})();
