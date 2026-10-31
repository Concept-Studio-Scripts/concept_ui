// UI sounds, made with WebAudio on the fly (no sound files). Config.Sound turns each event on or
// off and sets its volume; nothing plays while the UI is hidden.
(() => {
  // [start Hz, end Hz, length s, wave, loudness, delay s] per tone
  const SOUNDS = {
    notify: [[880, 1175, 0.07, "sine", 0.5, 0], [1175, 1320, 0.09, "sine", 0.4, 0.06]],
    error: [[220, 196, 0.08, "triangle", 0.7, 0], [196, 165, 0.12, "triangle", 0.7, 0.09]],
    open: [[520, 780, 0.08, "triangle", 0.35, 0]],
    close: [[700, 440, 0.07, "triangle", 0.3, 0]],
    move: [[1500, 1400, 0.025, "triangle", 0.18, 0]],
    select: [[660, 660, 0.05, "sine", 0.45, 0], [990, 990, 0.08, "sine", 0.4, 0.05]],
  };

  const set = { enabled: true, volume: 0.35 };
  let ctx = null;
  let last = {};

  CUI.on("config", (m) => {
    if (m.sound && typeof m.sound === "object") Object.assign(set, m.sound);
  });

  function tone(at, [from, to, len, wave, loud, delay], volume) {
    const t = at + delay;
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    osc.type = wave;
    osc.frequency.setValueAtTime(from, t);
    osc.frequency.exponentialRampToValueAtTime(to, t + len);
    gain.gain.setValueAtTime(0.0001, t);
    gain.gain.exponentialRampToValueAtTime(Math.max(0.0002, loud * volume), t + 0.008);
    gain.gain.exponentialRampToValueAtTime(0.0001, t + len);
    osc.connect(gain).connect(ctx.destination);
    osc.start(t);
    osc.stop(t + len + 0.02);
  }

  /** Play one UI sound: notify, error, open, close, move, select. */
  CUI.sfx = (name) => {
    const own = set[name];
    if (!set.enabled || own === false || !SOUNDS[name]) return;
    if (document.body.classList.contains("cn-hidden")) return;
    // the same sound twice within 40 ms (a burst of notifications) plays once
    const now = performance.now();
    if (now - (last[name] || 0) < 40) return;
    last[name] = now;
    const volume = Math.max(0, Math.min(1, Number(set.volume) || 0)) * (typeof own === "number" ? Math.max(0, Math.min(1, own)) : 1);
    if (volume <= 0) return;
    try {
      ctx = ctx || new AudioContext();
      if (ctx.state === "suspended") ctx.resume();
      for (const t of SOUNDS[name]) tone(ctx.currentTime + 0.005, t, volume);
    } catch {
      // no audio device: stay silent
    }
  };
})();
