// Chat: replaces FiveM's default chat. Same events (chat:addMessage, chatMessage, suggestions, templates, modes).
(() => {
  const C = CNCore;
  const cfg = CUI.cfg;

  const root = CUI.el("div");
  root.id = "cn-chat";
  root.innerHTML =
    '<div class="cn-ch-log"></div>' +
    '<div class="cn-ch-input"><span class="cn-ch-mode"></span><input type="text" maxlength="256" spellcheck="false" autocomplete="off"/>' +
    '<span class="cn-ch-count"></span></div><div class="cn-ch-sugg"></div>';
  document.body.appendChild(root);
  const log = root.querySelector(".cn-ch-log");
  const bar = root.querySelector(".cn-ch-input");
  const input = bar.querySelector("input");
  const mode = bar.querySelector(".cn-ch-mode");
  const count = bar.querySelector(".cn-ch-count");
  const sugg = root.querySelector(".cn-ch-sugg");

  const suggestions = new Map(); // name -> { name, help, params }
  // the default chat's built-in templates; "default" is the plain row, used when a hook wraps a message
  const BUILTIN_DEFAULT = '<span class="cn-ch-author">{0}</span><span class="cn-ch-text">{1}</span>';
  const templates = { default: BUILTIN_DEFAULT, defaultAlt: '<span class="cn-ch-text">{0}</span>', print: '<span class="cn-ch-print">{0}</span>' };
  // chat modes (the default chat's registerMode); Tab switches, "_global" is everyone
  const modes = [{ name: "_global", displayName: "", color: null }];
  let modeIndex = 0;
  const history = [];
  let histPos = -1;
  let open = false;
  let pick = 0;

  // messages

  function addMessage(msg) {
    if (typeof msg === "string") msg = { args: [msg] };
    if (!msg || typeof msg !== "object") return;
    const args = Array.isArray(msg.args) ? msg.args.map((a) => (a === null || a === undefined ? "" : String(a))) : [];
    const row = CUI.el("div", "cn-ch-row");

    if (msg.mode && msg.mode !== "_global") {
      const m = modes.find((x) => x.name === msg.mode);
      if (m) {
        const tag = CUI.el("span", "cn-ch-tag", m.displayName);
        if (C.rgb(m.color)) tag.style.setProperty("--a", C.rgb(m.color));
        row.appendChild(tag);
      }
    }
    // a server that replaced the "default" template wants every plain message in it
    let tpl = C.resolveTemplate(msg, templates);
    if (!tpl && templates.default !== BUILTIN_DEFAULT) tpl = templates.default;
    if (tpl) {
      row.classList.add("tpl");
      const body = CUI.el("span", "cn-ch-tplbody");
      body.innerHTML = C.formatTemplate(tpl, args, msg.params);
      row.appendChild(body);
    } else {
      const hasAuthor = args.length > 1 && args[0] !== "";
      if (hasAuthor) {
        const author = CUI.el("span", "cn-ch-author");
        author.innerHTML = C.colorHtml(args[0]);
        const rgb = C.rgb(msg.color);
        if (rgb) author.style.setProperty("--a", rgb);
        row.appendChild(author);
      }
      const text = CUI.el("span", "cn-ch-text");
      text.innerHTML = C.colorHtml(hasAuthor ? args.slice(1).join(" ") : args.join(" "));
      row.appendChild(text);
      if (!hasAuthor) {
        const rgb = C.rgb(msg.color);
        if (rgb) row.style.setProperty("--a", rgb);
        row.classList.add("system");
      }
    }

    const stick = log.scrollTop + log.clientHeight >= log.scrollHeight - 8;
    log.appendChild(row);
    while (log.children.length > cfg.chat.maxMessages) log.firstChild.remove();
    if (stick || !open) log.scrollTop = log.scrollHeight;
    row.animate([{ opacity: 0, transform: "translateX(-16px)" }, { opacity: 1, transform: "none" }], {
      duration: 320,
      easing: CUI.SPRING,
    });
    row._fade = setTimeout(() => row.classList.add("old"), cfg.chat.fadeMs);
  }

  // suggestions

  function addSuggestion(s) {
    if (!s || typeof s.name !== "string") return;
    const name = s.name.startsWith("/") ? s.name : "/" + s.name;
    const old = suggestions.get(name);
    const params = Array.isArray(s.params) ? s.params.filter((p) => p && p.name).slice(0, 12) : [];
    // a bare refresh must not wipe help text another resource added
    if (old && !s.help && !params.length) return;
    suggestions.set(name, { name, help: s.help ? String(s.help) : "", params });
  }

  function renderSuggestions() {
    const { list, param } = C.matchSuggestions(input.value, [...suggestions.values()]);
    sugg.textContent = "";
    pick = Math.min(pick, Math.max(0, list.length - 1));
    list.forEach((s, i) => {
      const row = CUI.el("div", "cn-ch-s" + (i === pick ? " on" : ""));
      const top = CUI.el("div", "cn-ch-s-top");
      top.appendChild(CUI.el("b", null, s.name));
      s.params.forEach((p, j) => top.appendChild(CUI.el("span", "cn-ch-p" + (j === param ? " now" : ""), p.name)));
      row.appendChild(top);
      const help = param >= 0 && s.params[param]?.help ? s.params[param].help : s.help;
      if (help) row.appendChild(CUI.el("div", "cn-ch-s-help", help));
      row.addEventListener("mousedown", (e) => {
        e.preventDefault();
        complete(s);
      });
      sugg.appendChild(row);
    });
    sugg.classList.toggle("has", list.length > 0);
    return list;
  }

  function complete(s) {
    input.value = s.name + " ";
    update();
    input.focus();
  }

  function update() {
    const isCmd = input.value.startsWith("/");
    const m = modes[modeIndex] || modes[0];
    mode.textContent = isCmd ? cfg.text.chatCommand : m.name === "_global" ? cfg.text.chatSay : m.displayName;
    const rgb = !isCmd && m.name !== "_global" && C.rgb(m.color);
    if (rgb) mode.style.setProperty("--c", rgb);
    else mode.style.removeProperty("--c");
    bar.classList.toggle("cmd", isCmd);
    const left = 256 - input.value.length;
    count.textContent = left <= 40 ? String(left) : "";
    renderSuggestions();
  }

  // open / close

  function setOpen(v) {
    if (v === open) return;
    open = v;
    root.classList.toggle("open", v);
    if (v) {
      input.value = "";
      input.placeholder = cfg.text.chatPlaceholder;
      histPos = -1;
      pick = 0;
      update();
      bar.animate([{ opacity: 0, transform: "translateY(-8px)" }, { opacity: 1, transform: "none" }], {
        duration: 260,
        easing: CUI.SPRING,
      });
      log.scrollTop = log.scrollHeight;
      setTimeout(() => input.focus(), 0);
    } else {
      input.blur();
      sugg.textContent = "";
      sugg.classList.remove("has");
      log.scrollTop = log.scrollHeight;
    }
  }

  function submit() {
    const text = input.value.trim();
    if (text) {
      if (history[0] !== text) history.unshift(text);
      history.length = Math.min(history.length, 50);
    }
    setOpen(false);
    CUI.post("chatSubmit", { text, mode: (modes[modeIndex] || modes[0]).name });
  }

  input.addEventListener("input", () => {
    pick = 0;
    histPos = -1;
    update();
  });

  input.addEventListener("keydown", (e) => {
    const list = sugg.classList.contains("has") ? C.matchSuggestions(input.value, [...suggestions.values()]).list : [];
    if (e.key === "Enter") {
      e.preventDefault();
      submit();
    } else if (e.key === "Escape") {
      e.preventDefault();
      setOpen(false);
      CUI.post("chatSubmit", { text: "" });
    } else if (e.key === "Tab") {
      e.preventDefault();
      if (list[pick] && !input.value.includes(" ")) complete(list[pick]);
      else if (!input.value.startsWith("/") && modes.length > 1) {
        // the next chat mode
        modeIndex = (modeIndex + (e.shiftKey ? modes.length - 1 : 1)) % modes.length;
        update();
      }
    } else if (e.key === "ArrowUp" || e.key === "ArrowDown") {
      e.preventDefault();
      const dir = e.key === "ArrowUp" ? 1 : -1;
      if (list.length > 1 && !input.value.includes(" ") && histPos < 0) {
        pick = (pick - dir + list.length) % list.length;
        renderSuggestions();
        return;
      }
      const next = histPos + dir;
      if (next < -1 || next >= history.length) return;
      histPos = next;
      input.value = histPos < 0 ? "" : history[histPos];
      update();
    } else if (e.key === "PageUp") {
      log.scrollTop -= log.clientHeight * 0.8;
    } else if (e.key === "PageDown") {
      log.scrollTop += log.clientHeight * 0.8;
    }
  });

  CUI.on("chat", (m) => {
    switch (m.op) {
      case "message":
        addMessage(m.msg);
        break;
      case "open":
        setOpen(true);
        break;
      case "close":
        setOpen(false);
        break;
      case "clear":
        log.textContent = "";
        break;
      case "suggestions":
        for (const s of m.list || []) addSuggestion(s);
        if (open) update();
        break;
      case "removeSuggestion":
        suggestions.delete(String(m.name).startsWith("/") ? m.name : "/" + m.name);
        if (open) update();
        break;
      case "template":
        if (typeof m.id === "string" && typeof m.html === "string") templates[m.id] = m.html;
        break;
      case "addMode": {
        const md = m.mode;
        if (!md || typeof md.name !== "string" || md.name === "_global") break;
        const i = modes.findIndex((x) => x.name === md.name);
        const entry = { name: md.name, displayName: String(md.displayName || md.name), color: md.color || null };
        if (i >= 0) modes[i] = entry;
        else modes.push(entry);
        if (open) update();
        break;
      }
      case "removeMode": {
        const i = modes.findIndex((x) => x.name === m.name);
        if (i > 0) {
          modes.splice(i, 1);
          if (modeIndex >= modes.length || modeIndex === i) modeIndex = 0;
          if (open) update();
        }
        break;
      }
      case "mode":
        root.dataset.mode = ["fade", "always", "hidden"].includes(m.mode) ? m.mode : "fade";
        break;
      case "enabled":
        root.classList.toggle("on", !!m.enabled);
        break;
    }
  });
})();
