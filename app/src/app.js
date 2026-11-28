// Milkymist RS control window.
//
// Plain JavaScript, no build step. Talks to the Rust side through
// `invoke` (commands in app/src-tauri/src/main.rs) and listens to three
// events the render thread emits: mm-status, mm-inspector and mm-message.

const { invoke } = window.__TAURI__.core;
const { listen } = window.__TAURI__.event;
const $ = (id) => document.getElementById(id);

const app = {
  config: null,        // { settings, folders, lastPreset }
  library: [],         // PresetEntry[]
  selected: new Set(), // paths selected for a mashup
  playing: [],         // names playing now
  inspector: [],
  blackout: false,
  editor: { path: null, applyTimer: null },
};

// ----- helpers -------------------------------------------------------------

function message(text, level = "info") {
  const m = $("msg");
  m.textContent = text;
  m.className = `msg ${level}`;
}

async function call(cmd, args = {}) {
  try {
    return await invoke(cmd, args);
  } catch (e) {
    message(String(e), "error");
    throw e;
  }
}

function getPath(obj, path) {
  return path.split(".").reduce((o, k) => (o == null ? o : o[k]), obj);
}

function setPath(obj, path, value) {
  const keys = path.split(".");
  const last = keys.pop();
  const target = keys.reduce((o, k) => o[k], obj);
  target[Array.isArray(target) ? Number(last) : last] = value;
}

// ----- settings binding ------------------------------------------------------
// Any element with data-setting="section.field" edits app.config.settings.

function readControl(el) {
  if (el.type === "checkbox") return el.checked;
  if (el.type === "number" || el.type === "range" || el.dataset.type === "number") {
    const n = Number(el.value);
    return Number.isFinite(n) ? n : 0;
  }
  if (el.dataset.nullable !== undefined && el.value === "") return null;
  return el.value;
}

function writeControl(el, value) {
  if (el.type === "checkbox") el.checked = !!value;
  else el.value = value == null ? "" : String(value);
  const out = document.querySelector(`output[data-for="${el.dataset.setting}"]`);
  if (out) out.textContent = Number(value).toFixed(1);
}

function renderSettings() {
  const s = app.config.settings;
  document.querySelectorAll("[data-setting]").forEach((el) => writeControl(el, getPath(s, el.dataset.setting)));
  $("video-file").textContent = s.video.file || "no file";
}

let settingsTimer = null;
function pushSettings() {
  clearTimeout(settingsTimer);
  settingsTimer = setTimeout(() => call("apply_settings", { settings: app.config.settings }), 150);
}

function bindSettings() {
  document.querySelectorAll("[data-setting]").forEach((el) => {
    el.addEventListener("change", () => {
      setPath(app.config.settings, el.dataset.setting, readControl(el));
      writeControl(el, getPath(app.config.settings, el.dataset.setting));
      pushSettings();
    });
    if (el.type === "range") {
      el.addEventListener("input", () => writeControl(el, readControl(el)));
    }
  });
}

// ----- devices -----------------------------------------------------------------

function fillSelect(select, items, current) {
  select.innerHTML = "";
  for (const [value, label] of items) {
    const o = document.createElement("option");
    o.value = value;
    o.textContent = label;
    select.appendChild(o);
  }
  select.value = current == null ? "" : String(current);
}

function renderDevices(d) {
  fillSelect($("audio-device"), [["", "System default"], ...d.audio.map((n) => [n, n])], app.config.settings.audio.device);
  fillSelect(
    $("camera"),
    d.cameras.length ? d.cameras.map((c) => [c.index, c.name]) : [["0", "No camera found"]],
    app.config.settings.video.cameraIndex,
  );
  $("cam-perm").textContent = d.cameraPermission;
  fillSelect($("param-channel"), [[0, "off"], ...Array.from({ length: 16 }, (_, i) => [i + 1, i + 1])],
    app.config.settings.midi.paramChannel);
  app.midiPorts = d.midi;
  renderMidiDevices();
  fillSelect($("monitor"), d.monitors.map((m, i) => [i, m]), d.monitors.length > 1 ? 1 : 0);
}

// ----- library ---------------------------------------------------------------------

function renderLibrary() {
  const q = $("filter").value.trim().toLowerCase();
  const body = $("library").tBodies[0];
  body.innerHTML = "";
  for (const p of app.library) {
    if (q && !`${p.name} ${p.folder}`.toLowerCase().includes(q)) continue;
    const tr = document.createElement("tr");
    tr.dataset.path = p.path;
    if (app.selected.has(p.path)) tr.classList.add("selected");
    if (app.playing.includes(p.name)) tr.classList.add("playing");
    const name = document.createElement("td");
    name.textContent = p.name;
    const tags = [[p.camera, "cam", "CAM"], [p.images, "img", "IMG"], [p.dmx, "dmx", "DMX"]];
    for (const [on, cls, label] of tags) {
      if (!on) continue;
      const b = document.createElement("b");
      b.className = `tag ${cls}`;
      b.textContent = label;
      name.appendChild(b);
    }
    const folder = document.createElement("td");
    folder.className = "folder";
    folder.textContent = p.folder;
    tr.append(name, folder);
    body.appendChild(tr);
  }
  renderFolders();
}

function renderFolders() {
  const box = $("folders");
  box.innerHTML = "";
  for (const f of app.config.folders) {
    const div = document.createElement("div");
    div.textContent = `Folder: ${f}`;
    const rm = document.createElement("button");
    rm.textContent = "remove";
    rm.addEventListener("click", async () => {
      app.library = await call("remove_library_folder", { path: f });
      app.config.folders = app.config.folders.filter((x) => x !== f);
      renderLibrary();
    });
    div.appendChild(rm);
    box.appendChild(div);
  }
}

$("library").addEventListener("click", (ev) => {
  const tr = ev.target.closest("tr");
  if (!tr) return;
  const path = tr.dataset.path;
  if (ev.metaKey || ev.ctrlKey || ev.shiftKey) {
    if (app.selected.has(path)) app.selected.delete(path);
    else app.selected.add(path);
  } else {
    app.selected = new Set([path]);
    call("load_preset", { path });
  }
  renderLibrary();
});
$("library").addEventListener("dblclick", (ev) => {
  const tr = ev.target.closest("tr");
  if (tr) openInEditor(tr.dataset.path);
});
$("filter").addEventListener("input", renderLibrary);
$("mashup").addEventListener("click", () => call("mashup", { paths: [...app.selected] }));
$("edit-selected").addEventListener("click", () => {
  const first = [...app.selected][0];
  if (first) openInEditor(first);
  else message("select a preset first", "warning");
});
$("add-folder").addEventListener("click", async () => {
  app.library = await call("add_library_folder");
  const st = await call("get_state");
  app.config.folders = st.config.folders;
  renderLibrary();
});
$("rescan").addEventListener("click", async () => {
  app.library = await call("rescan_library");
  renderLibrary();
});

// ----- editor ------------------------------------------------------------------------

const TEMPLATE = `// New preset. Lines like name=value set starting values.
// per_frame= lines run once per frame; per_vertex= lines run on a
// 33x33 grid that warps the previous image (the feedback).
decay=0.97
zoom=0.98
rot=0.02
wave_mode=2
wave_a=1
ob_size=0.01
ob_a=1
ib_size=0.005
ib_a=0.6

per_frame=ob_r = 0.5 + 0.5*sin(time*1.1)
per_frame=ob_g = 0.5 + 0.5*sin(time*1.3 + 2)
per_frame=ob_b = 0.5 + 0.5*sin(time*1.7 + 4)
per_frame=ib_r = 1 - ob_r
per_frame=ib_g = 1 - ob_g
per_frame=ib_b = 1 - ob_b
per_frame=wave_r = ob_g
per_frame=wave_g = ob_b
per_frame=wave_b = ob_r
per_frame=zoom = zoom - 0.03*bass
per_vertex=rot = rot + 0.03*sin(rad*6 + time)
`;

function setEditor(name, source, path) {
  app.editor.path = path;
  $("ed-name").value = name;
  $("ed-source").value = source;
  $("ed-path").textContent = path ? path : "unsaved";
  $("ed-error").hidden = true;
}

async function openInEditor(path) {
  const source = await call("read_preset", { path });
  const entry = app.library.find((p) => p.path === path);
  setEditor(entry ? entry.name : "preset", source, path);
  showTab("editor");
}

async function applyEditor() {
  const err = $("ed-error");
  try {
    await invoke("apply_source", { name: $("ed-name").value || "untitled", source: $("ed-source").value, path: app.editor.path });
    err.hidden = true;
  } catch (e) {
    err.textContent = String(e);
    err.hidden = false;
  }
}

$("ed-apply").addEventListener("click", applyEditor);
$("ed-source").addEventListener("keydown", (ev) => {
  if ((ev.metaKey || ev.ctrlKey) && ev.key === "Enter") {
    ev.preventDefault();
    applyEditor();
  } else if (ev.key === "Tab") {
    ev.preventDefault();
    const t = ev.target;
    const [a, b] = [t.selectionStart, t.selectionEnd];
    t.setRangeText("    ", a, b, "end");
  }
});
$("ed-source").addEventListener("input", () => {
  if (!$("ed-live").checked) return;
  clearTimeout(app.editor.applyTimer);
  app.editor.applyTimer = setTimeout(applyEditor, 600);
});
$("ed-save").addEventListener("click", async () => {
  const saved = await call("save_preset", { name: $("ed-name").value, source: $("ed-source").value, path: app.editor.path });
  app.editor.path = saved;
  $("ed-path").textContent = saved;
  app.library = await call("rescan_library");
  renderLibrary();
  message(`saved ${saved}`);
});
$("ed-new").addEventListener("click", () => setEditor("My preset", TEMPLATE, null));

// ----- Control tab --------------------------------------------------------------------
// 1 Devices: which ports to open. 2 Monitor: every message and where it
// went. 3 Map: the CCs the playing preset declares, with live values.

app.midiPorts = [];
app.midiConnected = [];
app.midiMap = [];
app.midiLog = [];

function renderMidiDevices() {
  const m = app.config.settings.midi;
  $("midi-all").checked = m.ports == null;
  const body = $("midi-devices").tBodies[0];
  body.innerHTML = "";
  if (!app.midiPorts.length) {
    body.innerHTML = `<tr><td class="hint">No MIDI devices found. Connect one (or turn on the IAC Driver), then press Rescan.</td></tr>`;
    return;
  }
  for (const name of app.midiPorts) {
    const tr = body.insertRow();
    const use = tr.insertCell();
    const cb = document.createElement("input");
    cb.type = "checkbox";
    cb.checked = m.ports == null || m.ports.includes(name);
    cb.disabled = m.ports == null;
    cb.addEventListener("change", () => {
      const set = new Set(m.ports || []);
      if (cb.checked) set.add(name); else set.delete(name);
      m.ports = [...set];
      pushSettings();
    });
    use.appendChild(cb);
    tr.insertCell().textContent = name;
    const st = tr.insertCell();
    const on = app.midiConnected.includes(name);
    st.textContent = on ? "connected" : "—";
    st.className = on ? "ok" : "hint";
  }
}

$("midi-all").addEventListener("change", (ev) => {
  app.config.settings.midi.ports = ev.target.checked ? null : [...app.midiPorts];
  renderMidiDevices();
  pushSettings();
});
$("midi-rescan").addEventListener("click", async () => {
  renderDevices(await call("list_devices"));
  await call("rescan_midi");
});
$("midi-clear").addEventListener("click", () => {
  app.midiLog = [];
  $("midi-log").tBodies[0].innerHTML = "";
  $("midi-last").textContent = "Waiting for MIDI or OSC…";
});

const NOTE_NAMES = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"];
const noteName = (n) => `${NOTE_NAMES[n % 12]}${Math.floor(n / 12) - 2}`; // Flickernoise naming: 60 = C3

function describe(e) {
  const num = e.number == null ? "" : e.kind.startsWith("Note") ? `${e.number} (${noteName(e.number)})` : e.number;
  return { num, val: e.value == null ? "" : e.value };
}

listen("mm-midi", ({ payload }) => {
  const body = $("midi-log").tBodies[0];
  for (const e of payload) {
    const { num, val } = describe(e);
    const tr = body.insertRow(0);
    if (!e.used) tr.className = "unused";
    for (const t of [e.port, e.channel || "", e.kind, num, e.args != null ? e.args : val, e.routed]) tr.insertCell().textContent = t;
    if (e.port === "OSC") flashOsc(e.kind);
    if (e.kind === "CC") {
      if (app.learning) {
        setGlobal(app.learning, e.channel, e.number);
        message(`learned: ch ${e.channel} CC ${e.number}`);
        app.learning = null;
        app.globalKey = null;
      }
      flashMap(e.channel, e.number);
    }
  }
  while (body.rows.length > 60) body.deleteRow(-1);
  const e = payload[payload.length - 1];
  const { num, val } = describe(e);
  const last = $("midi-last");
  last.textContent = e.port === "OSC"
    ? `OSC ${e.kind} ${e.args}  `
    : `ch ${e.channel} · ${e.kind} ${num}${val !== "" ? " = " + val : ""}  `;
  const to = document.createElement("span");
  to.className = "to";
  to.textContent = `→ ${e.routed}`;
  last.appendChild(to);
});

// Global controls table. Learn: the next CC that arrives is assigned.
app.learning = null;

function renderGlobal(rows) {
  const body = $("global").tBodies[0];
  const key = rows.map((r) => `${r.id}:${r.channel}:${r.cc}`).join(";") + `|${app.learning}`;
  if (key !== app.globalKey) {
    app.globalKey = key;
    body.innerHTML = "";
    for (const r of rows) {
      const tr = body.insertRow();
      tr.dataset.id = r.id;
      tr.dataset.ch = r.channel;
      tr.dataset.cc = r.cc;
      tr.dataset.osc = r.osc;
      tr.insertCell().textContent = r.group;
      tr.insertCell().textContent = r.label;
      const chCell = tr.insertCell();
      const ch = document.createElement("select");
      fillSelect(ch, [[0, "any"], ...Array.from({ length: 16 }, (_, i) => [i + 1, i + 1])], r.channel);
      ch.addEventListener("change", () => setGlobal(r.id, Number(ch.value), r.cc));
      chCell.appendChild(ch);
      const ccCell = tr.insertCell();
      const cc = document.createElement("input");
      cc.type = "number"; cc.min = 0; cc.max = 127; cc.value = r.cc;
      cc.addEventListener("change", () => setGlobal(r.id, r.channel, Math.max(0, Math.min(127, Number(cc.value)))));
      ccCell.appendChild(cc);
      const learnCell = tr.insertCell();
      const b = document.createElement("button");
      b.className = "small";
      b.textContent = app.learning === r.id ? "Move a control…" : "Learn";
      if (app.learning === r.id) b.classList.add("toggle", "on");
      b.addEventListener("click", () => {
        app.learning = app.learning === r.id ? null : r.id;
        app.globalKey = null;
        renderGlobal(rows);
      });
      learnCell.appendChild(b);
      const osc = tr.insertCell();
      osc.innerHTML = `<code>${r.osc}</code>`;
      tr.insertCell();
      tr.insertCell().textContent = r.help;
    }
  }
  rows.forEach((r, i) => {
    const cell = body.rows[i] && body.rows[i].cells[6];
    if (!cell) return;
    if (r.value == null) { cell.textContent = "untouched"; cell.className = "hint"; return; }
    cell.className = "";
    cell.innerHTML = `<i class="vbar"><b style="width:${(r.value / 127) * 100}%"></b></i>${r.value}`;
  });
}

function setGlobal(id, channel, cc) {
  const list = app.config.settings.midi.global;
  const b = list.find((x) => x.id === id);
  if (b) { b.channel = channel; b.cc = cc; } else list.push({ id, channel, cc });
  pushSettings();
}

$("global-reset").addEventListener("click", async () => {
  app.config.settings.midi.global = (await call("default_global_bindings"));
  pushSettings();
});

function flashMap(channel, cc) {
  const paramCh = app.config.settings.midi.paramChannel;
  for (const tr of channel === paramCh ? [] : $("global").tBodies[0].rows) {
    const rc = Number(tr.dataset.ch), rcc = Number(tr.dataset.cc);
    if (rcc === cc && (rc === 0 || rc === channel)) {
      tr.classList.add("flash");
      setTimeout(() => tr.classList.remove("flash"), 120);
    }
  }
  for (const tr of $("params").tBodies[0].rows) {
    if (Number(tr.dataset.ch) === channel && Number(tr.dataset.cc) === cc) {
      tr.classList.add("flash");
      setTimeout(() => tr.classList.remove("flash"), 120);
    }
  }
  for (const tr of $("midi-map").tBodies[0].rows) {
    const rc = Number(tr.dataset.ch), rcc = Number(tr.dataset.cc);
    if (rcc === cc && (rc === 0 || rc === channel)) {
      tr.classList.add("flash");
      setTimeout(() => tr.classList.remove("flash"), 120);
    }
  }
}

function flashOsc(addr) {
  for (const id of ["global", "params", "midi-map"]) {
    for (const tr of $(id).tBodies[0].rows) {
      if (tr.dataset.osc === addr) {
        tr.classList.add("flash");
        setTimeout(() => tr.classList.remove("flash"), 120);
      }
    }
  }
}

// ----- Preset parameters (section 4) -----------------------------------------------
// All 74 built-ins of the playing preset. # = MIDI CC on the parameter
// channel; /param/<name> = OSC. Sliders send the same knob position.

function fmtNum(v) {
  return Math.abs(v) >= 100 ? v.toFixed(0) : Math.abs(v) >= 10 ? v.toFixed(2) : v.toFixed(3);
}

function renderParams(rows, channel, preset) {
  const onlyUsed = $("params-used").checked;
  const show = rows.filter((r) => !onlyUsed || r.written || r.computed || r.perVertex);
  const body = $("params").tBodies[0];
  const key = `${preset}|${onlyUsed}|${show.length}`;
  document.querySelectorAll(".param-ch").forEach((e) => (e.textContent = channel || "off"));
  if (key !== app.paramsKey) {
    app.paramsKey = key;
    body.innerHTML = "";
    for (const r of show) {
      const tr = body.insertRow();
      tr.dataset.osc = r.osc;
      tr.dataset.ch = channel;
      tr.dataset.cc = r.number;
      tr.insertCell().textContent = r.number;
      const nm = tr.insertCell();
      nm.className = "pname";
      nm.innerHTML = `<b></b><br><code></code>`;
      nm.querySelector("b").textContent = r.name;
      nm.querySelector("code").textContent = r.osc;
      const h = tr.insertCell();
      h.className = "help";
      h.textContent = `${r.help} · range ${fmtNum(r.min)} … ${fmtNum(r.max)}`;
      const how = [];
      if (r.written) how.push(`starts at ${fmtNum(r.writtenValue)}`);
      if (r.computed) how.push("computed every frame");
      if (r.perVertex) how.push("varies across the image");
      if (!how.length) how.push(`not used (default ${fmtNum(r.writtenValue)})`);
      const hw = tr.insertCell();
      hw.className = "help";
      hw.textContent = how.join(" · ");
      tr.insertCell().textContent = r.mode === "override" ? "overrides" : "starting value";
      tr.insertCell();
      const sc = tr.insertCell();
      const sl = document.createElement("input");
      sl.type = "range"; sl.min = 0; sl.max = 1; sl.step = 0.001;
      sl.addEventListener("input", () => invoke("set_param", { index: r.number - 1, knob: Number(sl.value) }));
      sc.appendChild(sl);
    }
  }
  const byNumber = new Map(show.map((r) => [r.number, r]));
  for (const tr of body.rows) {
    const r = byNumber.get(Number(tr.dataset.cc));
    if (!r) continue;
    tr.classList.toggle("touched", r.touched);
    const knob = Math.max(0, Math.min(1, (r.value - r.min) / (r.max - r.min)));
    tr.cells[5].innerHTML = `<i class="vbar"><b style="width:${knob * 100}%"></b></i>${fmtNum(r.value)}`;
    const sl = tr.cells[6].firstChild;
    if (sl && document.activeElement !== sl) sl.value = knob;
  }
}

$("params-used").addEventListener("change", () => (app.paramsKey = null));
$("params-reset").addEventListener("click", () => call("reset_params"));

function renderMidiMap(rows) {
  const key = rows.map((r) => `${r.preset}|${r.channel}|${r.cc}|${r.control}|${r.variable}`).join(";");
  const body = $("midi-map").tBodies[0];
  if (key !== app.midiMapKey) {
    app.midiMapKey = key;
    body.innerHTML = "";
    const several = new Set(rows.map((r) => r.preset)).size > 1;
    for (const r of rows) {
      const tr = body.insertRow();
      tr.dataset.ch = r.channel;
      tr.dataset.cc = r.cc;
      tr.dataset.osc = `/preset/${r.control}`;
      const cells = [r.channel === 0 ? "any" : r.channel, r.cc, `/preset/${r.control}`, (several ? `${r.preset}: ` : "") + r.control,
        r.controlType, r.variable || "(not bound)", r.function || "", ""];
      for (const c of cells) tr.insertCell().textContent = c;
      if (!r.variable) tr.className = "unused";
    }
    const empty = $("midi-map-empty");
    if (rows.length) {
      empty.textContent = `${rows.length} controls · written for: ${[...new Set(rows.map((r) => r.device))].join(", ")}`;
    } else {
      empty.textContent = "This preset has no controls of its own. Everything in section 3 works on it.";
    }
  }
  rows.forEach((r, i) => {
    const cell = body.rows[i] && body.rows[i].cells[7];
    if (!cell || r.value == null) return;
    const pct = Math.max(0, Math.min(1, r.value)) * 100;
    cell.innerHTML = `<i class="vbar"><b style="width:${pct}%"></b></i>${r.value.toFixed(3)}`;
  });
}

// ----- inspector ---------------------------------------------------------------------

function renderInspector() {
  if (!$("tab-inspector").classList.contains("active")) return;
  const q = $("insp-filter").value.trim().toLowerCase();
  const body = $("inspector").tBodies[0];
  const rows = app.inspector.filter(([n]) => !q || n.toLowerCase().includes(q));
  while (body.rows.length > rows.length) body.deleteRow(-1);
  rows.forEach(([name, value], i) => {
    const tr = body.rows[i] || body.insertRow();
    if (tr.cells.length === 0) { tr.insertCell(); tr.insertCell(); }
    tr.cells[0].textContent = name;
    tr.cells[1].textContent = Number.isFinite(value) ? value.toFixed(4) : String(value);
  });
}
$("insp-filter").addEventListener("input", renderInspector);

// ----- tabs --------------------------------------------------------------------------

function showTab(name) {
  document.querySelectorAll("#tabs button").forEach((b) => b.classList.toggle("active", b.dataset.tab === name));
  document.querySelectorAll(".tab").forEach((t) => t.classList.toggle("active", t.id === `tab-${name}`));
  if (name === "inputs") call("list_devices").then(renderDevices);
  renderInspector();
}
document.querySelectorAll("#tabs button").forEach((b) => b.addEventListener("click", () => showTab(b.dataset.tab)));

// ----- deck ---------------------------------------------------------------------------

function setBlackout(on) {
  app.blackout = on;
  $("blackout").classList.toggle("on", on);
  call("set_blackout", { on });
}

$("prev").addEventListener("click", () => call("previous_preset"));
$("next").addEventListener("click", () => call("next_preset"));
$("blackout").addEventListener("click", () => setBlackout(!app.blackout));
$("osd-send").addEventListener("click", () => {
  const t = $("osd-text").value.trim();
  if (t) call("show_osd", { text: t });
});
$("osd-text").addEventListener("keydown", (ev) => { if (ev.key === "Enter") $("osd-send").click(); });
$("show-output").addEventListener("click", () => call("show_output"));
$("fullscreen").addEventListener("click", () => call("toggle_fullscreen"));
$("to-monitor").addEventListener("click", () => call("output_to_monitor", { index: Number($("monitor").value) }));
$("cam-request").addEventListener("click", async () => {
  await call("request_camera_permission");
  setTimeout(() => call("list_devices").then(renderDevices), 1500);
});

async function pickVideo(folder) {
  const path = await call("pick_video", { folder });
  if (!path) return;
  app.config.settings.video.file = path;
  app.config.settings.video.mode = "file";
  renderSettings();
  pushSettings();
}
$("pick-still").addEventListener("click", () => pickVideo(false));
$("pick-folder").addEventListener("click", () => pickVideo(true));

// Keyboard shortcuts (ignored while typing in a field).
document.addEventListener("keydown", (ev) => {
  const t = ev.target;
  if (t.closest("input, textarea, select") || ev.metaKey || ev.ctrlKey || ev.altKey) return;
  switch (ev.key) {
    case "ArrowRight": case " ": call("next_preset"); break;
    case "ArrowLeft": call("previous_preset"); break;
    case "b": case "B": setBlackout(!app.blackout); break;
    case "f": case "F": call("toggle_fullscreen"); break;
    case "a": case "A": {
      const p = app.config.settings.performance;
      p.autoSwitch = !p.autoSwitch;
      renderSettings();
      pushSettings();
      message(`auto-switch ${p.autoSwitch ? "on" : "off"}`);
      break;
    }
    case "t": case "T": if (app.playing.length) call("show_osd", { text: app.playing.join(" + ") }); break;
    default: return;
  }
  ev.preventDefault();
});

// ----- runtime events ------------------------------------------------------------------

listen("mm-status", ({ payload: s }) => {
  const names = s.presets.join(" + ") || "—";
  $("now-playing").textContent = names;
  if (names !== app.playing.join(" + ")) {
    app.playing = s.presets;
    renderLibrary();
  }
  const bar = (id, v) => { $(id).style.width = `${Math.min(100, (v / 2) * 100)}%`; };
  bar("m-bass", s.bass); bar("m-mid", s.mid); bar("m-treb", s.treb);
  $("st-gpu").textContent = s.gpu;
  $("st-fps").textContent = `${s.fps.toFixed(1)} fps`;
  $("st-tex").textContent = `${s.texsize}²`;
  $("st-out").textContent = `${s.output[0]}×${s.output[1]}`;
  if (s.midiPorts.join("|") !== app.midiConnected.join("|")) {
    app.midiConnected = s.midiPorts;
    renderMidiDevices();
  }
  renderMidiMap(s.midiMap);
  renderGlobal(s.global);
  renderParams(s.params, s.paramChannel, s.presets.join("+"));
  const pos = s.playlistIndex == null ? "" : ` · ${s.playlistIndex + 1}/${s.playlistLen}`;
  // Frame budget: 41.7 ms at 24 fps (exact), 16.7 ms at 60 (smooth).
  // "skipped" counts audio frames exact mode couldn't keep up with (it
  // should stay put on a healthy setup).
  const load = s.workMs > s.budgetMs ? " ⚠ over budget" : "";
  $("st-line").textContent =
    `${s.mode} · ${s.fps.toFixed(1)} fps · work ${s.workMs.toFixed(1)}/${s.budgetMs.toFixed(1)} ms${load} · skipped ${s.audioSkipped} · ` +
    `${s.texsize}² → ${s.output[0]}×${s.output[1]}${pos} · audio: ${s.audio}` +
    ` · OSC: ${s.osc} · DMX: ${s.artnet} · video: ${s.video}` + (s.controls ? ` · preset has ${s.controls} own controls` : "");
  if (s.blackout !== app.blackout) {
    app.blackout = s.blackout;
    $("blackout").classList.toggle("on", s.blackout);
  }
});

// A MIDI/OSC control changed a setting: show it and save it.
listen("mm-settings", ({ payload }) => {
  app.config.settings = payload;
  renderSettings();
  pushSettings();
});

listen("mm-inspector", ({ payload }) => {
  app.inspector = payload;
  renderInspector();
});

listen("mm-message", ({ payload }) => message(payload.text, payload.level));

// ----- start ------------------------------------------------------------------------------

(async () => {
  const st = await call("get_state");
  app.config = st.config;
  app.library = st.library;
  bindSettings();
  renderSettings();
  renderDevices(st.devices);
  renderLibrary();
  setEditor("My preset", TEMPLATE, null);
  $("st-line").textContent = `presets: ${st.bundledDir} · your presets: ${st.userDir}`;
})();
