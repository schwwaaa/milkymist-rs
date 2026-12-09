{
  // ---------------------------------------------------------------------
  // The background: a small MilkDrop-style visualizer, on every page.
  // Each frame, like a real preset:
  //   1. warp   the previous frame through a 12×12 mesh (zoom, rotation and a
  //             wobble that differs from place to place, like per-vertex code)
  //   2. decay  keep a fraction of its brightness
  //   3. wave   draw a fresh waveform of an imaginary song on top
  // A few "presets" (per-frame equations) take turns, like MilkDrop's
  // auto-switch; the current name shows in the top-right corner, as F4 does.
  // ---------------------------------------------------------------------
  const cv = document.getElementById("viz");
  const still = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  const hudName = document.getElementById("hud-preset");
  const hudFps = document.getElementById("hud-fps");

  // Per-frame equations. t = seconds, b = bass (pulses on the beat).
  const PRESETS = [
    { name: "Tunnel of Waves", zoom: (t, b) => 1.035 + 0.02 * b, rot: (t) => 0.012 * Math.sin(t * 0.21), decay: 0.94, warp: 0.006, wave: "line", hue: (t) => 190 + 60 * Math.sin(t * 0.3) },
    { name: "Spiral Bloom", zoom: (t, b) => 1.012 + 0.01 * b, rot: (t) => 0.035 + 0.01 * Math.sin(t * 0.4), decay: 0.955, warp: 0.004, wave: "circle", hue: (t) => (300 + t * 14) % 360 },
    { name: "Bass Cathedral", zoom: (t, b) => 0.985 + 0.03 * b, rot: (t) => -0.006, decay: 0.92, warp: 0.012, wave: "dots", hue: (t) => 40 + 30 * Math.sin(t * 0.5) },
    { name: "Liquid Mirror", zoom: (t, b) => 1.02, rot: (t) => 0.02 * Math.sin(t * 0.13), decay: 0.965, warp: 0.02, wave: "double", hue: (t) => (150 + t * 9) % 360 },
    { name: "Frozen Starfield", zoom: (t, b) => 1.06 + 0.03 * b, rot: (t) => 0.003, decay: 0.9, warp: 0.002, wave: "stars", hue: (t) => 210 },
  ];

  if (cv && !still) {
    const g = cv.getContext("2d");
    const buf = document.createElement("canvas");
    const bg = buf.getContext("2d");
    let W = 0, H = 0, t = 0, last = performance.now(), frames = 0, fpsT = 0;
    let p = Math.floor(Math.random() * PRESETS.length), since = 0, running = true;
    const SWITCH = 22; // seconds per preset
    const size = () => {
      // Half resolution: cheaper, and soft like the original's 512 picture.
      W = cv.width = buf.width = Math.max(320, Math.round(window.innerWidth / 2));
      H = cv.height = buf.height = Math.max(240, Math.round(window.innerHeight / 2));
      g.fillStyle = "#000";
      g.fillRect(0, 0, W, H);
    };
    size();
    window.addEventListener("resize", size);
    document.addEventListener("visibilitychange", () => { running = !document.hidden; last = performance.now(); });
    const show = () => { if (hudName) hudName.textContent = PRESETS[p].name; };
    show();
    window.mmNextPreset = () => { p = (p + 1) % PRESETS.length; since = 0; show(); };

    const N = 12; // mesh cells per side
    const frame = (now) => {
      requestAnimationFrame(frame);
      if (!running) return;
      const dt = Math.min(0.05, (now - last) / 1000);
      last = now; t += dt; since += dt; frames++; fpsT += dt;
      if (fpsT >= 1) { if (hudFps) hudFps.textContent = `${Math.round(frames / fpsT)} fps`; frames = 0; fpsT = 0; }
      if (since > SWITCH) window.mmNextPreset();
      const P = PRESETS[p];
      // An imaginary song at 124 bpm: a kick on every beat, decaying fast.
      const beat = (t * 124 / 60) % 1;
      const b = Math.exp(-beat * 7) * (0.7 + 0.3 * Math.sin(t * 0.7));
      const k = dt * 60; // motion per 1/60 s
      const zoom = Math.pow(P.zoom(t, b), k), rot = P.rot(t, b) * k;
      // 1. warp: copy last frame through the mesh into buf
      bg.globalAlpha = 1;
      bg.fillStyle = "#000";
      bg.fillRect(0, 0, W, H);
      const cw = W / N, ch = H / N;
      for (let j = 0; j < N; j++) {
        for (let i = 0; i < N; i++) {
          const x = (i + 0.5) / N - 0.5, y = (j + 0.5) / N - 0.5;
          const wob = 0.5 * P.warp * k * Math.sin(t * 1.3 + i * 0.5 + j * 0.35);
          const s = zoom * (1 + wob);
          const a = rot + wob * 2;
          const sx = x * Math.cos(a) - y * Math.sin(a), sy = x * Math.sin(a) + y * Math.cos(a);
          // source cell (where this cell copies from), slightly smaller = zoom in
          const srcX = (0.5 + sx / s) * W - cw / (2 * s), srcY = (0.5 + sy / s) * H - ch / (2 * s);
          bg.drawImage(cv, srcX, srcY, cw / s, ch / s, i * cw - 0.5, j * ch - 0.5, cw + 1, ch + 1);
        }
      }
      // 2. decay
      g.globalAlpha = 1;
      g.fillStyle = "#000";
      g.fillRect(0, 0, W, H);
      g.globalAlpha = Math.pow(P.decay, k);
      g.drawImage(buf, 0, 0);
      g.globalAlpha = 1;
      // 3. a fresh waveform
      const hue = P.hue(t);
      g.strokeStyle = g.fillStyle = `hsl(${hue} 100% ${60 + 20 * b}%)`;
      g.lineWidth = Math.max(1.5, H / 300);
      const amp = H * (0.04 + 0.12 * b);
      const wave = (u) => Math.sin(u * 37 + t * 9) * 0.6 + Math.sin(u * 11 - t * 4) * 0.4;
      g.beginPath();
      if (P.wave === "line" || P.wave === "double") {
        for (let i = 0; i <= 120; i++) {
          const u = i / 120, X = W * (0.1 + 0.8 * u), Y = H * 0.5 + amp * wave(u) * Math.sin(Math.PI * u);
          i ? g.lineTo(X, Y) : g.moveTo(X, Y);
        }
        if (P.wave === "double") {
          for (let i = 0; i <= 120; i++) {
            const u = i / 120, Y = H * (0.1 + 0.8 * u), X = W * 0.5 + amp * wave(u + 0.3) * Math.sin(Math.PI * u);
            i ? g.lineTo(X, Y) : g.moveTo(X, Y);
          }
        }
        g.stroke();
      } else if (P.wave === "circle") {
        for (let i = 0; i <= 100; i++) {
          const u = i / 100, r = H * 0.16 + amp * 0.6 * wave(u), A = u * Math.PI * 2;
          const X = W / 2 + r * Math.cos(A), Y = H / 2 + r * Math.sin(A);
          i ? g.lineTo(X, Y) : g.moveTo(X, Y);
        }
        g.stroke();
      } else {
        const n = P.wave === "stars" ? 40 : 70;
        for (let i = 0; i < n; i++) {
          const u = i / n;
          const A = u * Math.PI * 2 + t * 0.4, r = P.wave === "stars" ? H * 0.04 * (1 + (i * 7919 % 13)) : H * 0.2 + amp * wave(u);
          g.fillRect(W / 2 + r * Math.cos(A) - 1.5, H / 2 + r * Math.sin(A) - 1.5, 3, 3);
        }
      }
    };
    requestAnimationFrame(frame);
  }

  // ---------------------------------------------------------------------
  // MilkDrop's keys: F1 help, L load menu (here: the pages), N next visual.
  // ---------------------------------------------------------------------
  const help = document.getElementById("menu-help");
  const load = document.getElementById("menu-load");
  const close = () => { help && (help.hidden = true); load && (load.hidden = true); };
  let sel = 0;
  const items = load ? [...load.querySelectorAll("li a")] : [];
  const mark = () => items.forEach((a, i) => a.classList.toggle("sel", i === sel));
  document.addEventListener("keydown", (e) => {
    const tag = (e.target.tagName || "").toLowerCase();
    if (tag === "input" || tag === "textarea" || e.metaKey || e.ctrlKey || e.altKey) return;
    if (e.key === "F1" || e.key === "?") { e.preventDefault(); const was = help.hidden; close(); help.hidden = !was; }
    else if (e.key === "l" || e.key === "L") { const was = load.hidden; close(); load.hidden = !was; sel = Math.max(0, items.findIndex((a) => a.getAttribute("aria-current"))); mark(); }
    else if ((e.key === "n" || e.key === "N") && window.mmNextPreset) window.mmNextPreset();
    else if (e.key === "Escape") close();
    else if (load && !load.hidden && (e.key === "ArrowDown" || e.key === "ArrowUp")) { e.preventDefault(); sel = (sel + (e.key === "ArrowDown" ? 1 : items.length - 1)) % items.length; mark(); }
    else if (load && !load.hidden && e.key === "Enter") { e.preventDefault(); items[sel].click(); }
  });
  for (const b of document.querySelectorAll("[data-open]")) {
    b.addEventListener("click", (e) => { e.preventDefault(); const m = document.getElementById(b.dataset.open); const was = m.hidden; close(); m.hidden = !was; });
  }

  // Gallery buttons and arrow keys.
  for (const gal of document.querySelectorAll("[data-gallery]")) {
    const strip = gal.querySelector(".gallery");
    const step = (d) => {
      const item = strip.querySelector("figure");
      const dx = item ? item.getBoundingClientRect().width + 12 : 300;
      strip.scrollBy({ left: d * dx, behavior: "smooth" });
    };
    gal.querySelector("[data-prev]")?.addEventListener("click", () => step(-1));
    gal.querySelector("[data-next]")?.addEventListener("click", () => step(1));
    strip.addEventListener("keydown", (e) => {
      if (e.key === "ArrowRight") { step(1); e.preventDefault(); }
      if (e.key === "ArrowLeft") { step(-1); e.preventDefault(); }
    });
  }

  // Copy buttons on code blocks.
  for (const pre of document.querySelectorAll("pre")) {
    const b = document.createElement("button");
    b.className = "copy";
    b.type = "button";
    b.textContent = "Copy";
    b.addEventListener("click", async () => {
      try {
        await navigator.clipboard.writeText(pre.querySelector("code")?.innerText ?? pre.innerText);
        b.textContent = "Copied";
      } catch {
        b.textContent = "Select and copy";
      }
      setTimeout(() => { b.textContent = "Copy"; }, 1600);
    });
    pre.appendChild(b);
  }

  // Docs: wide tables scroll on their own on a phone.
  for (const tb of document.querySelectorAll(".doc table")) {
    if (tb.parentElement.classList.contains("scroll")) continue;
    const s = document.createElement("div");
    s.className = "scroll";
    tb.replaceWith(s);
    s.appendChild(tb);
  }
}
