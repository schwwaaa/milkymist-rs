# Max test patch

`milkymist-test.maxpat` sends every MIDI CC and every OSC address, each on
a **slider**,
Milkymist RS listens to. `make_maxpat.py` builds it by **reading
`docs/CONTROLS.md`**, the list generated from the app's own code, so the
patch cannot disagree with the app.

| Left: MIDI (via IAC) | Right: OSC (UDP 127.0.0.1:4444) | Works on |
|---|---|---|
| A · CC 70–91 | A · `/mm/<id>` | **every preset** |
| B · Faderfox LV3 emulator | B · `/preset/<control>` for demo/raindance | the demo presets |
| C · Rain Dance RMX CCs | C · `/patch`, `/osd`, `/variable` | Rain Dance RMX · all · osc1–4 readers |
| D · Program Change | D · `/param/<name>` (all 74) | all |
| E · Parameters: channel 16, CC 1–74 | | every preset |

Each parameter slider is labelled with its range and type from
`docs/CONTROLS.md`. Continuous parameters use the full slider. Whole-number
parameters (e.g. `wave_mode`, 8 steps) and on/off switches have exactly
that many slider positions, so every position is a real value. The
Faderfox encoders send relative steps: click +/−, or drag the turn slider.

## Steps

**1 · Mac, once.** *Audio MIDI Setup* (Applications › Utilities) ›
Window › Show MIDI Studio › double-click **IAC Driver** › tick **Device is
online** › Apply.

**2 · Milkymist RS.** **Control** tab › **Rescan devices**: "IAC Driver
Bus 1" shows **connected**. OSC is on, port 4444 (section 1b).

**3 · Max.** Open `milkymist-test.maxpat`; pick *IAC Driver Bus 1* in the
port menu (top left).

**4 · MIDI, any preset.** Move left section A's *Zoom* slider. The Control
tab monitor shows `ch 1 · CC 70 = … → control: Zoom`; the output zooms.

**5 · OSC, any preset.** Move right section A's *Zoom* slider. The monitor
shows `OSC /mm/zoom 0.7 → control: Zoom`. Click `/mm/next`: the next
preset plays.

**6 · A preset's own controls.** Play `demo/raindance`. Left section B
*Fader 1* → `fader1 → whirl`; right section B `fader1 → whirl` slider →
the same over OSC.

**7 · Preset parameters, any preset.** Left section E: drag `8 zoom` →
monitor `ch 16 · CC 8 → param 8 zoom = … (starting value)`. Right section
D: drag `zoom` → `OSC /param/zoom …`. The Control tab section 4 shows the
value move.

If something seems to do nothing, read the monitor:
- **nothing appears** → not arriving (MIDI: port menu / Rescan; OSC: port
  4444, address 127.0.0.1).
- **it appears with a reason** ("not used…", "has no control named…",
  "not an address…") → it arrived; the reason says why nothing changed.

If Max reports that `ctlout` doesn't understand `port`, double-click a
`ctlout` box and choose the IAC bus there.
