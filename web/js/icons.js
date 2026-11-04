// Small built-in icon set, plus Font Awesome (Config.FontAwesome) for every other name ox scripts use.
// Without Font Awesome, names ("fa-solid fa-car", "car") are matched to the built-in set by keyword.
(() => {
  const svg = (paths) =>
    `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">${paths}</svg>`;

  const ICONS = {
    success: svg('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
    error: svg('<path d="M7 7l10 10M17 7L7 17"/>'),
    warning: svg('<path d="M12 4l9 16H3z"/><path d="M12 10v4.5M12 17.5v.01"/>'),
    info: svg('<circle cx="12" cy="12" r="9"/><path d="M12 11v6M12 7.5v.01"/>'),
    primary: svg('<path d="M6 16V11a6 6 0 0112 0v5l2 2H4z"/><path d="M10 21h4"/>'),
    money: svg('<rect x="3" y="6" width="18" height="12" rx="2"/><circle cx="12" cy="12" r="2.5"/>'),
    phone: svg('<rect x="7" y="3" width="10" height="18" rx="2"/><path d="M11 18h2"/>'),
    car: svg('<path d="M5 16V12l2-5h10l2 5v4z"/><path d="M5 16v2M19 16v2M8 13h.01M16 13h.01"/>'),
    lock: svg('<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 018 0v3"/>'),
    unlock: svg('<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 017.5-2"/>'),
    key: svg('<circle cx="8" cy="15" r="4"/><path d="M11 12l8-8M16 7l2 2M14 9l2 2"/>'),
    shield: svg('<path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/>'),
    message: svg('<path d="M4 5h16v11H9l-5 4z"/>'),
    user: svg('<circle cx="12" cy="8" r="4"/><path d="M4 21c1-4 4.5-6 8-6s7 2 8 6"/>'),
    users: svg('<circle cx="9" cy="8" r="3.5"/><path d="M2.5 20c.8-3.5 3.5-5 6.5-5s5.7 1.5 6.5 5"/><path d="M16 4.5a3.5 3.5 0 010 7M18 15c2 .6 3.2 2.3 3.5 5"/>'),
    box: svg('<path d="M3 7.5L12 3l9 4.5v9L12 21l-9-4.5z"/><path d="M3 7.5l9 4.5 9-4.5M12 12v9"/>'),
    wrench: svg('<path d="M14.5 6.5a4 4 0 005 5L13 18a2.1 2.1 0 01-3-3l6.5-6.5a4 4 0 01-2-2z"/><path d="M5 19l2-2"/>'),
    gear: svg('<circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M4.2 4.2l2.1 2.1M17.7 17.7l2.1 2.1M2 12h3M19 12h3M4.2 19.8l2.1-2.1M17.7 6.3l2.1-2.1"/>'),
    home: svg('<path d="M3 11l9-7 9 7"/><path d="M5 10v10h14V10"/><path d="M10 20v-6h4v6"/>'),
    door: svg('<path d="M6 21V4h12v17"/><path d="M3 21h18M14 12h.01"/>'),
    pin: svg('<path d="M12 21s-7-6-7-11a7 7 0 0114 0c0 5-7 11-7 11z"/><circle cx="12" cy="10" r="2.5"/>'),
    clock: svg('<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>'),
    cart: svg('<path d="M3 4h2l2.5 11h11L21 7H6"/><circle cx="9" cy="19.5" r="1.3"/><circle cx="17" cy="19.5" r="1.3"/>'),
    bag: svg('<path d="M5 8h14l-1 13H6z"/><path d="M9 8V6a3 3 0 016 0v2"/>'),
    briefcase: svg('<rect x="3" y="7" width="18" height="13" rx="2"/><path d="M9 7V5h6v2M3 13h18"/>'),
    gun: svg('<path d="M3 9h16l2-2v4h-6l-1 2h-3l-1 3H6l1-5H3z"/>'),
    fuel: svg('<path d="M5 21V5a2 2 0 012-2h6a2 2 0 012 2v16M3 21h14M15 9h2a2 2 0 012 2v5a1.5 1.5 0 003 0V8l-3-3"/><path d="M8 8h4"/>'),
    heart: svg('<path d="M12 20s-7-4.5-8.5-9A4.7 4.7 0 0112 6a4.7 4.7 0 018.5 5c-1.5 4.5-8.5 9-8.5 9z"/>'),
    medkit: svg('<rect x="3" y="7" width="18" height="13" rx="2"/><path d="M9 7V5h6v2M12 11v5M9.5 13.5h5"/>'),
    food: svg('<path d="M7 3v8M5 3v5a2 2 0 004 0V3M7 11v10M17 3c-2 2-2.5 5-2.5 8H17v10"/>'),
    star: svg('<path d="M12 3l2.8 5.8 6.2.9-4.5 4.4 1 6.2L12 17.4 6.5 20.3l1-6.2L3 9.7l6.2-.9z"/>'),
    trash: svg('<path d="M4 7h16M9 7V4h6v3M6 7l1 14h10l1-14"/>'),
    eye: svg('<path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>'),
    list: svg('<path d="M8 6h13M8 12h13M8 18h13M3.5 6h.01M3.5 12h.01M3.5 18h.01"/>'),
    arrow: svg('<path d="M9 6l6 6-6 6"/>'),
    back: svg('<path d="M15 6l-6 6 6 6"/>'),
    close: svg('<path d="M7 7l10 10M17 7L7 17"/>'),
    send: svg('<path d="M4 12l16-8-6 16-2.5-6.5z"/>'),
  };

  const WORDS = {
    money: ["money", "dollar", "cash", "bank", "wallet", "credit", "coins", "sack"],
    phone: ["phone", "mobile"],
    car: ["car", "vehicle", "truck", "taxi", "motorcycle", "bus"],
    unlock: ["unlock", "lock-open"],
    lock: ["lock"],
    key: ["key"],
    shield: ["shield", "police", "badge", "handcuffs"],
    message: ["message", "comment", "envelope", "mail", "sms", "chat"],
    users: ["users", "people", "user-group"],
    user: ["user", "person", "id-card", "address"],
    box: ["box", "cube", "package", "archive"],
    wrench: ["wrench", "screwdriver", "hammer", "tools", "toolbox"],
    gear: ["gear", "cog", "sliders"],
    home: ["home", "house"],
    door: ["door"],
    pin: ["location", "map", "pin", "marker", "route"],
    clock: ["clock", "time", "hourglass", "stopwatch"],
    cart: ["cart", "shop", "store"],
    bag: ["bag", "basket"],
    briefcase: ["briefcase", "suitcase", "job"],
    gun: ["gun", "pistol", "rifle", "weapon", "crosshairs"],
    fuel: ["fuel", "gas", "pump"],
    medkit: ["kit-medical", "medkit", "hospital", "pills", "syringe", "bandage"],
    heart: ["heart", "health"],
    food: ["burger", "food", "utensils", "pizza", "mug", "coffee", "bottle", "drink"],
    star: ["star", "crown", "trophy"],
    trash: ["trash", "bin"],
    eye: ["eye", "search", "magnifying"],
    list: ["list", "bars", "clipboard"],
    back: ["arrow-left", "chevron-left"],
    arrow: ["arrow-right", "chevron-right", "arrow"],
    success: ["check"],
    error: ["xmark", "ban", "times"],
    warning: ["warning", "exclamation", "triangle"],
    info: ["info", "circle-question", "question"],
    primary: ["bell"],
  };

  const FA_URL = "https://cdn.jsdelivr.net/npm/@fortawesome/fontawesome-free@6.5.2/css/all.min.css";
  let faAsked = false;

  /** Load Font Awesome once. Icons switch to it as soon as its font is ready. */
  CUI.loadFontAwesome = (on) => {
    if (!on || faAsked) return;
    faAsked = true;
    const link = document.createElement("link");
    link.rel = "stylesheet";
    link.href = FA_URL;
    link.onload = () =>
      document.fonts.load('900 1em "Font Awesome 6 Free"').then((f) => { CUI.faReady = f.length > 0; }).catch(() => {});
    document.head.appendChild(link);
  };

  /** "fa-solid fa-car" / "fas fa-car" / "fa-car" / "car" -> Font Awesome classes, or null. */
  function faClass(name) {
    const parts = name.split(/\s+/);
    let style = "fa-solid";
    let icon = null;
    for (const p of parts) {
      if (p === "fab" || p === "fa-brands") style = "fa-brands";
      else if (p === "far" || p === "fa-regular") style = "fa-regular";
      else if (p === "fas" || p === "fa-solid" || p === "fa") continue;
      else if (/^fa-[a-z0-9-]+$/.test(p) && !/^fa-(fw|spin|pulse|beat|fade|bounce|shake|flip|lg|xl|[0-9]+x)$/.test(p)) icon = p;
      else if (/^[a-z0-9-]+$/.test(p) && !icon) icon = "fa-" + p;
    }
    return icon ? `${style} ${icon}` : null;
  }

  // ox_lib's iconAnimation names -> Font Awesome classes
  const ANIM = {
    spin: "fa-spin", spinPulse: "fa-spin-pulse", spinReverse: "fa-spin fa-spin-reverse", pulse: "fa-spin-pulse",
    beat: "fa-beat", fade: "fa-fade", beatFade: "fa-beat-fade", bounce: "fa-bounce", shake: "fa-shake",
  };

  /** Icon HTML for a name, or "" when nothing matches. anim: an ox_lib iconAnimation (Font Awesome only). */
  CUI.icon = (name, anim) => {
    if (!name || typeof name !== "string") return "";
    const n = name.toLowerCase().trim();
    if (ICONS[n]) return ICONS[n];
    if (CUI.faReady) {
      const cls = faClass(n);
      if (cls) return `<i class="cn-fa ${cls}${ANIM[anim] ? " " + ANIM[anim] : ""}"></i>`;
    }
    for (const [key, words] of Object.entries(WORDS)) {
      if (words.some((w) => n.includes(w))) return ICONS[key];
    }
    return "";
  };
})();
