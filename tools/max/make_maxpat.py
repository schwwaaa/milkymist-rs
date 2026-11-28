#!/usr/bin/env python3
"""Generates milkymist-test.maxpat (run: python3 make_maxpat.py).

Max patches are JSON: a list of boxes (objects, UI widgets, comments) with
positions, and a list of patch cords (source box/outlet → destination
box/inlet). Generating it keeps the eight MIDI strips and four OSC strips
identical and correctly wired.
"""
import json, os, re

HERE = os.path.dirname(os.path.abspath(__file__))
DOC = os.path.join(HERE, "..", "..", "docs", "CONTROLS.md")

def read_controls():
    """Section 1 of docs/CONTROLS.md: (label, cc, osc address, is_button, centre)."""
    rows = []
    for line in open(DOC, encoding="utf-8"):
        m = re.match(r"\| (Picture|Presets|App) \| (.+?) \| (\d+) \| `(/mm/\w+)` \| (.+?) \|", line)
        if m:
            help_ = m.group(5)
            rows.append((m.group(2), int(m.group(3)), m.group(4), help_.startswith("button"),
                         help_.startswith("centre") or "(centre)" in help_))
    assert len(rows) >= 20, "docs/CONTROLS.md section 1 not found"
    return rows

def read_preset_controls(heading):
    """A preset's own controls from docs/CONTROLS.md: (control, type, variable)."""
    rows, inside = [], False
    for line in open(DOC, encoding="utf-8"):
        if line.startswith("### "):
            inside = line.strip() == f"### {heading}"
        elif inside:
            m = re.match(r"\| (\S+) \| (\d+) \| `/preset/(\w+)` \| \w+ \| (\S+) \| (\S+) \|", line)
            if m:
                rows.append((m.group(3), m.group(4), m.group(5)))
    return rows

def read_params():
    """Section 2 of docs/CONTROLS.md: (cc, name, osc address, min, max, steps).
    steps = None for continuous parameters, else the number of whole values."""
    rows = []
    for line in open(DOC, encoding="utf-8"):
        m = re.match(r"\| (\d+) \| (\w+) \| `(/param/\w+)` \| (\S+) … (\S+) \| ([^|]+) \|", line)
        if m:
            kind = m.group(6).strip()
            steps = 2 if kind == "on/off" else (int(re.search(r"\((\d+) steps\)", kind).group(1)) if "steps" in kind else None)
            rows.append((int(m.group(1)), m.group(2), m.group(3), m.group(4), m.group(5), steps))
    assert len(rows) == 74, f"expected 74 parameters, found {len(rows)}"
    return rows

CONTROLS = read_controls()
PARAMS = read_params()

boxes, lines = [], []
_n = 0

# Inlet/outlet counts Max expects for each object we use.
IO = {
    "loadbang": (1, 1, ["bang"]), "midiinfo": (2, 2, ["", ""]), "ctlout": (3, 0, []),
    "pgmout": (2, 0, []), "udpsend": (1, 0, []), "prepend": (2, 1, [""]), "tosymbol": (1, 1, [""]),
    "loadmess": (1, 1, [""]), "*": (2, 1, ["int"]), "+": (2, 1, ["int"]), "-": (2, 1, ["int"]), "expr": (1, 1, [""]), "s": (1, 0, []), "r": (0, 1, [""]), "t": (1, 2, ["int", "int"]),
}

def box(maxclass, rect, text=None, **attrs):
    global _n
    _n += 1
    bid = f"obj-{_n}"
    b = {"id": bid, "maxclass": maxclass, "patching_rect": rect}
    if maxclass == "newobj":
        name = text.split()[0]
        ins, outs, types = IO[name]
        b.update(text=text, numinlets=ins, numoutlets=outs, outlettype=types)
    elif maxclass == "comment":
        b.update(text=text, numinlets=1, numoutlets=0)
    elif maxclass == "message":
        b.update(text=text, numinlets=2, numoutlets=1, outlettype=[""])
    elif maxclass == "number":
        b.update(numinlets=1, numoutlets=2, outlettype=["", "bang"], parameter_enable=0)
    elif maxclass == "flonum":
        b.update(numinlets=1, numoutlets=2, outlettype=["", "bang"], parameter_enable=0, format=6)
    elif maxclass == "slider":
        b.update(numinlets=1, numoutlets=1, outlettype=[""], parameter_enable=0)
    elif maxclass == "umenu":
        b.update(numinlets=1, numoutlets=3, outlettype=["int", "", ""], parameter_enable=0, items=[])
    elif maxclass == "textedit":
        b.update(numinlets=1, numoutlets=4, outlettype=["", "int", "", ""], parameter_enable=0, lines=1, keymode=1)
    elif maxclass == "toggle":
        b.update(numinlets=1, numoutlets=1, outlettype=["int"], parameter_enable=0)
    elif maxclass == "button":
        b.update(numinlets=1, numoutlets=1, outlettype=["bang"], parameter_enable=0)
    elif maxclass == "panel":
        b.update(numinlets=1, numoutlets=0)
    b.update(attrs)
    boxes.append({"box": b})
    return bid

def cord(src, dst, outlet=0, inlet=0):
    lines.append({"patchline": {"source": [src, outlet], "destination": [dst, inlet]}})

def title(x, y, text, w=600):
    return box("comment", [x, y, w, 24], text, fontsize=16.0, fontface=1)

def note(x, y, text, w=600, h=20):
    return box("comment", [x, y, w, h], text, linecount=max(1, round(h / 20)))

def kind_label(lo, hi, steps):
    if steps is None:
        return f"{lo} … {hi}"
    if steps == 2:
        return "on/off"
    return f"{lo} … {hi}, {steps} steps"

def hslider(x, y, w, size, floatout=False):
    attrs = dict(size=float(size))
    if floatout:
        attrs["floatoutput"] = 1
    return box("slider", [x, y, w, 18], **attrs)

# ---------------------------------------------------------------- MIDI
# Every CC below is one the app actually listens to (read from docs/CONTROLS.md)
# and the app's Control tab (the monitor shows where each message went).
X0, Y0 = 20, 20
title(X0, Y0, "MIDI  →  Milkymist RS")
note(X0, Y0 + 26, "Mac: Audio MIDI Setup › Window › Show MIDI Studio › IAC Driver › tick 'Device is online'. "
     "Pick 'IAC Driver Bus 1' here. In the app: Control tab › Rescan devices.", w=780, h=36)
lb = box("newobj", [X0, Y0 + 70, 60, 22], "loadbang")
refresh = box("button", [X0 + 70, Y0 + 70, 22, 22])
note(X0 + 96, Y0 + 70, "refresh", w=60)
info = box("newobj", [X0, Y0 + 100, 70, 22], "midiinfo")
menu = box("umenu", [X0 + 80, Y0 + 100, 220, 22])
note(X0 + 306, Y0 + 100, "← MIDI output port", w=140)
pport = box("newobj", [X0 + 80, Y0 + 128, 80, 22], "prepend port")
sport = box("newobj", [X0 + 170, Y0 + 128, 70, 22], "s mm_port")
cord(lb, info); cord(refresh, info); cord(info, menu); cord(menu, pport, outlet=1); cord(pport, sport)

def strip(x, y, label, cc, ch, h=110, init=None, w=80):
    """Vertical slider → number → ctlout cc ch (absolute 0–127)."""
    note(x, y, label, w=w, h=34)
    sl = box("slider", [x, y + 36, 22, h], size=128.0)
    n = box("number", [x, y + 42 + h, 46, 22], minimum=0, maximum=127)
    o = box("newobj", [x, y + 68 + h, w - 4, 22], f"ctlout {cc} {ch}")
    rp = box("newobj", [x, y + 94 + h, min(66, w - 4), 22], "r mm_port")
    cord(sl, n); cord(n, o); cord(rp, o)
    if init is not None:
        # "set" moves the slider without sending: nothing reaches the app
        # until you touch it, so the control stays neutral.
        lm = box("newobj", [x + 26, y + 36, w - 30, 22], f"loadmess set {init}")
        cord(lm, sl)
    return o

def toggle_cc(x, y, label, cc, ch):
    """Toggle → ×127 → ctlout (button/switch controls: 127 on, 0 off)."""
    note(x, y, label, w=60)
    t = box("toggle", [x, y + 20, 22, 22])
    m = box("newobj", [x, y + 46, 40, 22], "* 127")
    o = box("newobj", [x, y + 72, 80, 22], f"ctlout {cc} {ch}")
    rp = box("newobj", [x, y + 98, 66, 22], "r mm_port")
    cord(t, m); cord(m, o); cord(rp, o)

def press_cc(x, y, label, cc, ch, w=80):
    """Button → 127 then 0 (a momentary press)."""
    note(x, y, label, w=w - 4, h=34)
    b = box("button", [x, y + 36, 24, 24])
    t = box("newobj", [x, y + 64, 60, 22], "t 0 127")
    o = box("newobj", [x, y + 90, w - 4, 22], f"ctlout {cc} {ch}")
    rp = box("newobj", [x, y + 116, 66, 22], "r mm_port")
    cord(b, t); cord(t, o, outlet=0); cord(t, o, outlet=1); cord(rp, o)

# A) The control list: works on EVERY preset. CCs from docs/CONTROLS.md.
GY = Y0 + 170
title(X0, GY, "A · Controls for EVERY preset (CC 70–90, ch 1) · from docs/CONTROLS.md", w=820)
sliders = [c for c in CONTROLS if not c[3]]
buttons = [c for c in CONTROLS if c[3]]
for i, (label, cc, _osc, _b, centre) in enumerate(sliders):
    strip(X0 + i * 76, GY + 30, f"{label} · CC {cc}", cc, 1, init=64 if centre else None, w=76)
for i, (label, cc, _osc, _b, _c) in enumerate(buttons):
    press_cc(X0 + (i % 6) * 82, GY + 300 + (i // 6) * 150, f"{label} · CC {cc}", cc, 1, w=82)
note(X0, GY + 600, "Centre controls are neutral until first moved (the slider starts in the middle without sending).", w=780)

# B) Faderfox LV3 layout: what the demo presets (raindance, wheel, pacman) were written for.
FY = GY + 640
title(X0, FY, "B · Faderfox LV3 emulator: demo/raindance, demo/wheel, demo/pacman", w=780)
for i in range(8):
    strip(X0 + i * 86, FY + 30, f"Fader {i + 1} · ch {i + 1} CC 7", 7, i + 1)
EY = FY + 290
note(X0, EY, "Encoders (relative): click + / − for one step, or drag the slider to turn. CC 24–27, any channel (sent on ch 1).", w=780)
for i in range(4):
    x = X0 + i * 150
    note(x, EY + 22, f"Encoder {i + 1} · CC {24 + i}", w=140)
    plus = box("message", [x, EY + 44, 30, 22], "1")
    minus = box("message", [x + 36, EY + 44, 34, 22], "127")
    note(x, EY + 68, "+1    −1", w=80)
    o = box("newobj", [x, EY + 90, 80, 22], f"ctlout {24 + i} 1")
    rp = box("newobj", [x + 84, EY + 90, 66, 22], "r mm_port")
    cord(plus, o); cord(minus, o); cord(rp, o)
    # "Turn" slider: sends the change since its last position, like an
    # encoder (relative MIDI: +n = n, −n = 128 − n).
    tsl = box("slider", [x + 76, EY + 44, 70, 18], size=128.0)
    tt = box("newobj", [x + 76, EY + 64, 1, 1], "t i i", hidden=1)
    sub = box("newobj", [x + 76, EY + 64, 1, 1], "-", hidden=1)
    wrap = box("newobj", [x + 76, EY + 64, 1, 1], "expr ($i1 + 128) % 128", hidden=1)
    cord(tsl, tt); cord(tt, sub, outlet=1, inlet=0); cord(tt, sub, outlet=0, inlet=1)
    cord(sub, wrap); cord(wrap, o)
    toggle_cc(x, EY + 118, f"push · CC {28 + i}", 28 + i, 1)
BY = EY + 250
note(X0, BY, "Green buttons: CC 16 on ch 1–8 · Blue buttons: CC 17 on ch 1–8 (toggle = held/on)", w=780)
for i in range(8):
    toggle_cc(X0 + i * 86, BY + 22, f"green {i + 1}", 16, i + 1)
    toggle_cc(X0 + i * 86, BY + 150, f"blue {i + 1}", 17, i + 1)
JY = BY + 290
note(X0, JY, "Joysticks: ch 9 (joy 1) and ch 10 (joy 2) · X = CC 1, Y = CC 2, FX switch = CC 4", w=780)
for j, chn in enumerate([9, 10]):
    x = X0 + j * 260
    strip(x, JY + 22, f"joy{j + 1} X · ch {chn} CC 1", 1, chn, h=80)
    strip(x + 86, JY + 22, f"joy{j + 1} Y · ch {chn} CC 2", 2, chn, h=80)
    toggle_cc(x + 172, JY + 22, f"fx{j + 1} CC 4", 4, chn)

# C) Rain Dance MIDI RMX (top-level preset): its own CCs, any channel.
RY = JY + 260
title(X0, RY, "C · 'Tornado (Rain Dance MIDI RMX)': CC 12, 13, 7, 40, 102–105, any channel", w=780)
for i, (label, cc) in enumerate([("padx 12", 12), ("pady 13", 13), ("fader 7", 7), ("e1 40", 40),
                                  ("vfader1 102", 102), ("vfader2 103", 103), ("vfader3 104", 104), ("vfader4 105", 105)]):
    strip(X0 + i * 86, RY + 30, label, cc, 1)

# D) Program Change
PY = RY + 290
title(X0, PY, "D · Program Change: selects a preset", w=780)
note(X0, PY + 26, "Max counts from 1: program 1 = first preset in the Library (the app receives 0).", w=780)
NPRESETS = sum(f.endswith(".fnp") for _d, _s, fs in os.walk(os.path.join(HERE, "..", "..", "presets")) for f in fs)
pgs = hslider(X0, PY + 50, 400, NPRESETS)
pg = box("number", [X0 + 410, PY + 50, 50, 18], minimum=1, maximum=128)
pgp = box("newobj", [X0 + 470, PY + 50, 40, 20], "+ 1")
pgo = box("newobj", [X0 + 410, PY + 78, 60, 22], "pgmout 1")
rpp = box("newobj", [X0 + 480, PY + 78, 66, 22], "r mm_port")
note(X0, PY + 74, f"slider = Library position (0–{NPRESETS - 1}); Max sends it as program 1–{NPRESETS}", w=400)
cord(pgs, pgp); cord(pgp, pg); cord(pg, pgo); cord(rpp, pgo)

# ---------------------------------------------------------------- OSC
OX = 900
title(OX, Y0, "OSC  →  Milkymist RS  (UDP 127.0.0.1 : 4444)", w=820)
note(OX, Y0 + 26, "Same Mac: leave as is. Another computer: change the address in the udpsend box. "
     "Values are 0.0–1.0; a message with no value is a button press.", w=820, h=36)
udp = box("newobj", [OX, Y0 + 66, 160, 22], "udpsend 127.0.0.1 4444")
rosc = box("newobj", [OX + 180, Y0 + 66, 70, 22], "r mm_osc")
cord(rosc, udp)

def osc_slider(x, y, label, addr, w=72, init=None):
    note(x, y, label, w=w - 4, h=34)
    sl = box("slider", [x, y + 36, 22, 110], floatoutput=1, size=1.0)
    fl = box("flonum", [x, y + 152, 56, 22], minimum=0.0, maximum=1.0)
    pre = box("newobj", [x, y + 180, w - 4, 22], f"prepend {addr}")
    snd = box("newobj", [x, y + 206, min(66, w - 4), 22], "s mm_osc")
    cord(sl, fl); cord(fl, pre); cord(pre, snd)
    if init is not None:
        lm = box("newobj", [x + 26, y + 36, w - 30, 22], f"loadmess set {init}")
        cord(lm, sl)

def osc_msg(x, y, text, w=110):
    m = box("message", [x, y, w, 22], text)
    snd = box("newobj", [x, y + 26, 66, 22], "s mm_osc")
    cord(m, snd)

# A') The same control list over OSC.
OY = GY
title(OX, OY, "A · Controls for EVERY preset · /mm/<id> · from docs/CONTROLS.md", w=820)
for i, (label, _cc, addr, _b, centre) in enumerate(sliders):
    osc_slider(OX + i * 76, OY + 30, label, addr, init=0.5 if centre else None)
note(OX, OY + 270, "Buttons: click to send (no value = press).", w=400)
for i, (label, _cc, addr, _b, _c) in enumerate(buttons):
    x = OX + (i % 5) * 160
    y = OY + 294 + (i // 5) * 56
    osc_msg(x, y, addr, w=150)

# B') A preset's own controls over OSC: demo/raindance.
PY0 = FY
title(OX, PY0, "B · demo/raindance's own controls · /preset/<control> (play demo/raindance first)", w=820)
rd = read_preset_controls("demo/raindance/raindance")
assert rd, "demo/raindance not found in docs/CONTROLS.md"
faders = [r for r in rd if r[1] == "fader/pot"]
others = [r for r in rd if r[1] != "fader/pot"]
for i, (ctl, _t, var) in enumerate(faders):
    osc_slider(OX + (i % 11) * 76, PY0 + 30 + (i // 11) * 240, f"{ctl} → {var}", f"/preset/{ctl}")
oy = PY0 + 30 + ((len(faders) + 10) // 11) * 240
note(OX, oy, "Encoders take steps (+1 / −1). Buttons and switches: click = press.", w=600)
for i, (ctl, t, var) in enumerate(others):
    x = OX + (i % 5) * 160
    y = oy + 24 + (i // 5) * 56
    if t == "differential":
        osc_msg(x, y, f"/preset/{ctl} 1", w=74)
        osc_msg(x + 78, y, f"/preset/{ctl} -1", w=78)
    else:
        osc_msg(x, y, f"/preset/{ctl}", w=150)

# C') Preset selection, text, osc1–4.
ny = oy + 24 + ((len(others) + 4) // 5) * 56 + 20
title(OX, ny, "C · /patch · /osd · /variable", w=820)
note(OX, ny + 26, "/patch n → play Library entry n (0 = first)", w=300)
pns = hslider(OX, ny + 50, 240, NPRESETS)
pn = box("number", [OX + 246, ny + 50, 50, 18], minimum=0)
cord(pns, pn)
pp = box("newobj", [OX, ny + 78, 90, 22], "prepend /patch")
ps = box("newobj", [OX, ny + 104, 66, 22], "s mm_osc")
cord(pn, pp); cord(pp, ps)
note(OX + 320, ny + 26, "/osd text → on the output (type, Return)", w=300)
te = box("textedit", [OX + 320, ny + 50, 260, 24])
ts = box("newobj", [OX + 320, ny + 80, 60, 22], "tosymbol")
tp = box("newobj", [OX + 320, ny + 106, 90, 22], "prepend /osd")
tsnd = box("newobj", [OX + 320, ny + 132, 66, 22], "s mm_osc")
cord(te, ts); cord(ts, tp); cord(tp, tsnd)
vy = ny + 170
note(OX, vy, "/variable 1–4 → osc1–osc4: only presets whose code reads them (tools/max/OSC test.fnp)", w=820)
for i in range(4):
    osc_slider(OX + i * 90, vy + 24, f"osc{i + 1}", f"/variable {i + 1}", w=86)

# E) Preset parameters over MIDI: channel 16, CC n = parameter n.
# Continuous: slider 0–127 straight to the CC. Whole numbers / on-off: the
# slider has exactly that many positions and is scaled to the CC value the
# app maps back to that whole number (cc = i * 127 / (steps - 1)).
EY0 = PY + 130
title(X0, EY0, "E · Preset parameters: MIDI channel 16, CC = parameter number (every preset)", w=840)
note(X0, EY0 + 26, "Each slider sends one parameter. Range and type from docs/CONTROLS.md. The Control tab section 4 shows them live.", w=840)
for i, (cc, name, _osc, lo, hi, steps) in enumerate(PARAMS):
    x = X0 + (i % 5) * 170
    y = EY0 + 52 + (i // 5) * 78
    note(x, y, f"{cc} {name} · {kind_label(lo, hi, steps)}", w=166, h=20)
    sl = hslider(x, y + 22, 112, steps if steps else 128)
    n = box("number", [x + 116, y + 22, 46, 18], minimum=0, maximum=127)
    o = box("newobj", [x, y + 44, 86, 20], f"ctlout {cc} 16")
    rp = box("newobj", [x + 92, y + 44, 66, 20], "r mm_port")
    if steps:
        ex = box("newobj", [x + 116, y + 44, 1, 1], f"expr int($i1 * 127. / {steps - 1} + 0.5)", hidden=1)
        cord(sl, ex); cord(ex, n)
    else:
        cord(sl, n)
    cord(n, o); cord(rp, o)

# D') Preset parameters over OSC: /param/<name> 0.0–1.0.
DY0 = vy + 300
title(OX, DY0, "D · Preset parameters: /param/<name> 0.0–1.0 (every preset)", w=840)
osc_msg(OX, DY0 + 26, "/param/reset", w=110)
for i, (cc, name, addr, lo, hi, steps) in enumerate(PARAMS):
    x = OX + (i % 5) * 170
    y = DY0 + 84 + (i // 5) * 78
    note(x, y, f"{name} · {kind_label(lo, hi, steps)}", w=166, h=20)
    if steps:
        sl = hslider(x, y + 22, 112, steps)
        ex = box("newobj", [x + 116, y + 44, 1, 1], f"expr $i1 / {steps - 1}.", hidden=1)
        f = box("flonum", [x + 116, y + 22, 50, 18], minimum=0.0, maximum=1.0)
        cord(sl, ex); cord(ex, f)
    else:
        sl = hslider(x, y + 22, 112, 1.0, floatout=True)
        f = box("flonum", [x + 116, y + 22, 50, 18], minimum=0.0, maximum=1.0)
        cord(sl, f)
    pre = box("newobj", [x, y + 44, 110, 20], f"prepend {addr}")
    snd = box("newobj", [x + 114, y + 44, 52, 20], "s mm_osc")
    cord(f, pre); cord(pre, snd)

patch = {"patcher": {
    "fileversion": 1,
    "appversion": {"major": 8, "minor": 6, "revision": 0, "architecture": "x64", "modernui": 1},
    "classnamespace": "box",
    "rect": [30.0, 50.0, 1500.0, 900.0],
    "openinpresentation": 0,
    "default_fontsize": 12.0, "default_fontface": 0, "default_fontname": "Arial",
    "gridonopen": 1, "gridsize": [15.0, 15.0], "gridsnaponopen": 1,
    "boxes": boxes, "lines": lines,
    "dependency_cache": [], "autosave": 0,
}}
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "milkymist-test.maxpat")
with open(out, "w") as f:
    json.dump(patch, f, indent=1)
print(f"wrote {out}: {len(boxes)} boxes, {len(lines)} cords")
