/* global GetParentResourceName */
// Shared runtime: message routing, calls back to Lua, config, animation curves.
window.CUI = (() => {
  const inGame = typeof GetParentResourceName === "function";
  const handlers = {};

  const cfg = {
    maxVisible: 5,
    stack: true,
    layout: { notify: "top-right", textui: "left-center", progress: "bottom", circle: "middle", context: "right", skill: "bottom", chat: "top-left", menu: "top-left" },
    cancelKey: "X",
    text: {
      cancelled: "Cancelled",
      cancelHint: "to cancel",
      confirm: "Confirm",
      cancel: "Cancel",
      back: "Back",
      close: "Close",
      editor: {
        title: "UI editor", theme: "Theme", accent: "Main colour", panel: "Panel colour", opacity: "Panel opacity", radius: "Corners",
        scale: "Size", preview: "Preview", reset: "Reset", save: "Save for everyone", saveMine: "Save for me", previewText: "This is how notifications look.",
        presets: { default: "Default", glass: "Glass", midnight: "Midnight", light: "Light" },
      },
      more: "More",
      select: "Select",
      search: "Search",
      chatPlaceholder: "Say something or type / for commands",
      chatSay: "SAY",
      chatCommand: "CMD",
    },
    chat: { fadeMs: 9000, maxMessages: 100 },
  };

  return {
    inGame,
    cfg,
    SPRING: "cubic-bezier(.16, 1.3, .32, 1)",
    EASE_IN: "cubic-bezier(.5, 0, .75, 0)",
    EASE_OUT: "cubic-bezier(.2, .8, .2, 1)",

    /** Register a handler for an action sent by Lua. */
    on(action, fn) {
      (handlers[action] ||= []).push(fn);
    },

    emit(msg) {
      if (!msg || typeof msg !== "object") return;
      for (const fn of handlers[msg.action] || []) {
        try {
          fn(msg);
        } catch (err) {
          console.error("[concept_ui]", msg.action, err);
        }
      }
    },

    /** NUI callback to Lua. In the browser preview it goes to CUI.demoPost. */
    post(name, data) {
      if (!inGame) {
        CUI.demoPost?.(name, data || {});
        return Promise.resolve({});
      }
      return fetch(`https://${GetParentResourceName()}/${name}`, {
        method: "POST",
        headers: { "Content-Type": "application/json; charset=UTF-8" },
        body: JSON.stringify(data || {}),
      })
        .then((r) => r.json().catch(() => ({})))
        .catch(() => ({}));
    },

    el(tag, cls, text) {
      const e = document.createElement(tag);
      if (cls) e.className = cls;
      if (text !== undefined && text !== null) e.textContent = text;
      return e;
    },

    /** Fade + lift an overlay in. */
    popIn(node, from = "translateY(14px) scale(.97)") {
      return node.animate([{ opacity: 0, transform: from }, { opacity: 1, transform: "none" }], {
        duration: 360,
        easing: CUI.SPRING,
      });
    },

    /** Fade an overlay out, then run done(). */
    popOut(node, done, to = "translateY(8px) scale(.98)") {
      const a = node.animate([{ opacity: 1, transform: "none" }, { opacity: 0, transform: to }], {
        duration: 180,
        easing: CUI.EASE_IN,
        fill: "forwards",
      });
      a.onfinish = () => {
        done?.();
        a.cancel();
      };
      return a;
    },
  };
})();
