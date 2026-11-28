{
 "patcher": {
  "fileversion": 1,
  "appversion": {
   "major": 8,
   "minor": 6,
   "revision": 0,
   "architecture": "x64",
   "modernui": 1
  },
  "classnamespace": "box",
  "rect": [
   30.0,
   50.0,
   1500.0,
   900.0
  ],
  "openinpresentation": 0,
  "default_fontsize": 12.0,
  "default_fontface": 0,
  "default_fontname": "Arial",
  "gridonopen": 1,
  "gridsize": [
   15.0,
   15.0
  ],
  "gridsnaponopen": 1,
  "boxes": [
   {
    "box": {
     "id": "obj-1",
     "maxclass": "comment",
     "patching_rect": [
      20,
      20,
      600,
      24
     ],
     "text": "MIDI  \u2192  Milkymist RS",
     "numinlets": 1,
     "numoutlets": 0,
     "fontsize": 16.0,
     "fontface": 1
    }
   },
   {
    "box": {
     "id": "obj-2",
     "maxclass": "comment",
     "patching_rect": [
      20,
      46,
      780,
      36
     ],
     "text": "Mac: Audio MIDI Setup \u203a Window \u203a Show MIDI Studio \u203a IAC Driver \u203a tick 'Device is online'. Pick 'IAC Driver Bus 1' here. In the app: Control tab \u203a Rescan devices.",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-3",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      90,
      60,
      22
     ],
     "text": "loadbang",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "bang"
     ]
    }
   },
   {
    "box": {
     "id": "obj-4",
     "maxclass": "button",
     "patching_rect": [
      90,
      90,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-5",
     "maxclass": "comment",
     "patching_rect": [
      116,
      90,
      60,
      20
     ],
     "text": "refresh",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-6",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      120,
      70,
      22
     ],
     "text": "midiinfo",
     "numinlets": 2,
     "numoutlets": 2,
     "outlettype": [
      "",
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-7",
     "maxclass": "umenu",
     "patching_rect": [
      100,
      120,
      220,
      22
     ],
     "numinlets": 1,
     "numoutlets": 3,
     "outlettype": [
      "int",
      "",
      ""
     ],
     "parameter_enable": 0,
     "items": []
    }
   },
   {
    "box": {
     "id": "obj-8",
     "maxclass": "comment",
     "patching_rect": [
      326,
      120,
      140,
      20
     ],
     "text": "\u2190 MIDI output port",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-9",
     "maxclass": "newobj",
     "patching_rect": [
      100,
      148,
      80,
      22
     ],
     "text": "prepend port",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-10",
     "maxclass": "newobj",
     "patching_rect": [
      190,
      148,
      70,
      22
     ],
     "text": "s mm_port",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-11",
     "maxclass": "comment",
     "patching_rect": [
      20,
      190,
      820,
      24
     ],
     "text": "A \u00b7 Controls for EVERY preset (CC 70\u201390, ch 1) \u00b7 from docs/CONTROLS.md",
     "numinlets": 1,
     "numoutlets": 0,
     "fontsize": 16.0,
     "fontface": 1
    }
   },
   {
    "box": {
     "id": "obj-12",
     "maxclass": "comment",
     "patching_rect": [
      20,
      220,
      76,
      34
     ],
     "text": "Zoom \u00b7 CC 70",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-13",
     "maxclass": "slider",
     "patching_rect": [
      20,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-14",
     "maxclass": "number",
     "patching_rect": [
      20,
      372,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-15",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      398,
      72,
      22
     ],
     "text": "ctlout 70 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-16",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      424,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-17",
     "maxclass": "newobj",
     "patching_rect": [
      46,
      256,
      46,
      22
     ],
     "text": "loadmess set 64",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-18",
     "maxclass": "comment",
     "patching_rect": [
      96,
      220,
      76,
      34
     ],
     "text": "Rotation \u00b7 CC 71",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-19",
     "maxclass": "slider",
     "patching_rect": [
      96,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-20",
     "maxclass": "number",
     "patching_rect": [
      96,
      372,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-21",
     "maxclass": "newobj",
     "patching_rect": [
      96,
      398,
      72,
      22
     ],
     "text": "ctlout 71 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-22",
     "maxclass": "newobj",
     "patching_rect": [
      96,
      424,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-23",
     "maxclass": "newobj",
     "patching_rect": [
      122,
      256,
      46,
      22
     ],
     "text": "loadmess set 64",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-24",
     "maxclass": "comment",
     "patching_rect": [
      172,
      220,
      76,
      34
     ],
     "text": "Move X \u00b7 CC 72",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-25",
     "maxclass": "slider",
     "patching_rect": [
      172,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-26",
     "maxclass": "number",
     "patching_rect": [
      172,
      372,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-27",
     "maxclass": "newobj",
     "patching_rect": [
      172,
      398,
      72,
      22
     ],
     "text": "ctlout 72 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-28",
     "maxclass": "newobj",
     "patching_rect": [
      172,
      424,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-29",
     "maxclass": "newobj",
     "patching_rect": [
      198,
      256,
      46,
      22
     ],
     "text": "loadmess set 64",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-30",
     "maxclass": "comment",
     "patching_rect": [
      248,
      220,
      76,
      34
     ],
     "text": "Move Y \u00b7 CC 73",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-31",
     "maxclass": "slider",
     "patching_rect": [
      248,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-32",
     "maxclass": "number",
     "patching_rect": [
      248,
      372,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-33",
     "maxclass": "newobj",
     "patching_rect": [
      248,
      398,
      72,
      22
     ],
     "text": "ctlout 73 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-34",
     "maxclass": "newobj",
     "patching_rect": [
      248,
      424,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-35",
     "maxclass": "newobj",
     "patching_rect": [
      274,
      256,
      46,
      22
     ],
     "text": "loadmess set 64",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-36",
     "maxclass": "comment",
     "patching_rect": [
      324,
      220,
      76,
      34
     ],
     "text": "Trails \u00b7 CC 74",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-37",
     "maxclass": "slider",
     "patching_rect": [
      324,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-38",
     "maxclass": "number",
     "patching_rect": [
      324,
      372,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-39",
     "maxclass": "newobj",
     "patching_rect": [
      324,
      398,
      72,
      22
     ],
     "text": "ctlout 74 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-40",
     "maxclass": "newobj",
     "patching_rect": [
      324,
      424,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-41",
     "maxclass": "comment",
     "patching_rect": [
      400,
      220,
      76,
      34
     ],
     "text": "Waveform brightness \u00b7 CC 75",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-42",
     "maxclass": "slider",
     "patching_rect": [
      400,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-43",
     "maxclass": "number",
     "patching_rect": [
      400,
      372,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-44",
     "maxclass": "newobj",
     "patching_rect": [
      400,
      398,
      72,
      22
     ],
     "text": "ctlout 75 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-45",
     "maxclass": "newobj",
     "patching_rect": [
      400,
      424,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-46",
     "maxclass": "newobj",
     "patching_rect": [
      426,
      256,
      46,
      22
     ],
     "text": "loadmess set 64",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-47",
     "maxclass": "comment",
     "patching_rect": [
      476,
      220,
      76,
      34
     ],
     "text": "Camera mix \u00b7 CC 76",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-48",
     "maxclass": "slider",
     "patching_rect": [
      476,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-49",
     "maxclass": "number",
     "patching_rect": [
      476,
      372,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-50",
     "maxclass": "newobj",
     "patching_rect": [
      476,
      398,
      72,
      22
     ],
     "text": "ctlout 76 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-51",
     "maxclass": "newobj",
     "patching_rect": [
      476,
      424,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-52",
     "maxclass": "comment",
     "patching_rect": [
      552,
      220,
      76,
      34
     ],
     "text": "Echo \u00b7 CC 77",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-53",
     "maxclass": "slider",
     "patching_rect": [
      552,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-54",
     "maxclass": "number",
     "patching_rect": [
      552,
      372,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-55",
     "maxclass": "newobj",
     "patching_rect": [
      552,
      398,
      72,
      22
     ],
     "text": "ctlout 77 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-56",
     "maxclass": "newobj",
     "patching_rect": [
      552,
      424,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-57",
     "maxclass": "comment",
     "patching_rect": [
      628,
      220,
      76,
      34
     ],
     "text": "Auto-switch interval \u00b7 CC 83",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-58",
     "maxclass": "slider",
     "patching_rect": [
      628,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-59",
     "maxclass": "number",
     "patching_rect": [
      628,
      372,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-60",
     "maxclass": "newobj",
     "patching_rect": [
      628,
      398,
      72,
      22
     ],
     "text": "ctlout 83 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-61",
     "maxclass": "newobj",
     "patching_rect": [
      628,
      424,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-62",
     "maxclass": "comment",
     "patching_rect": [
      704,
      220,
      76,
      34
     ],
     "text": "Feedback size \u00b7 CC 89",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-63",
     "maxclass": "slider",
     "patching_rect": [
      704,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-64",
     "maxclass": "number",
     "patching_rect": [
      704,
      372,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-65",
     "maxclass": "newobj",
     "patching_rect": [
      704,
      398,
      72,
      22
     ],
     "text": "ctlout 89 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-66",
     "maxclass": "newobj",
     "patching_rect": [
      704,
      424,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-67",
     "maxclass": "comment",
     "patching_rect": [
      780,
      220,
      76,
      34
     ],
     "text": "Audio gain \u00b7 CC 90",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-68",
     "maxclass": "slider",
     "patching_rect": [
      780,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-69",
     "maxclass": "number",
     "patching_rect": [
      780,
      372,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-70",
     "maxclass": "newobj",
     "patching_rect": [
      780,
      398,
      72,
      22
     ],
     "text": "ctlout 90 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-71",
     "maxclass": "newobj",
     "patching_rect": [
      780,
      424,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-72",
     "maxclass": "newobj",
     "patching_rect": [
      806,
      256,
      46,
      22
     ],
     "text": "loadmess set 64",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-73",
     "maxclass": "comment",
     "patching_rect": [
      20,
      490,
      78,
      34
     ],
     "text": "Previous preset \u00b7 CC 78",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-74",
     "maxclass": "button",
     "patching_rect": [
      20,
      526,
      24,
      24
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-75",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      554,
      60,
      22
     ],
     "text": "t 0 127",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "int",
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-76",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      580,
      78,
      22
     ],
     "text": "ctlout 78 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-77",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      606,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-78",
     "maxclass": "comment",
     "patching_rect": [
      102,
      490,
      78,
      34
     ],
     "text": "Next preset \u00b7 CC 79",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-79",
     "maxclass": "button",
     "patching_rect": [
      102,
      526,
      24,
      24
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-80",
     "maxclass": "newobj",
     "patching_rect": [
      102,
      554,
      60,
      22
     ],
     "text": "t 0 127",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "int",
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-81",
     "maxclass": "newobj",
     "patching_rect": [
      102,
      580,
      78,
      22
     ],
     "text": "ctlout 79 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-82",
     "maxclass": "newobj",
     "patching_rect": [
      102,
      606,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-83",
     "maxclass": "comment",
     "patching_rect": [
      184,
      490,
      78,
      34
     ],
     "text": "Blackout \u00b7 CC 80",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-84",
     "maxclass": "button",
     "patching_rect": [
      184,
      526,
      24,
      24
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-85",
     "maxclass": "newobj",
     "patching_rect": [
      184,
      554,
      60,
      22
     ],
     "text": "t 0 127",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "int",
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-86",
     "maxclass": "newobj",
     "patching_rect": [
      184,
      580,
      78,
      22
     ],
     "text": "ctlout 80 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-87",
     "maxclass": "newobj",
     "patching_rect": [
      184,
      606,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-88",
     "maxclass": "comment",
     "patching_rect": [
      266,
      490,
      78,
      34
     ],
     "text": "Show title \u00b7 CC 81",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-89",
     "maxclass": "button",
     "patching_rect": [
      266,
      526,
      24,
      24
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-90",
     "maxclass": "newobj",
     "patching_rect": [
      266,
      554,
      60,
      22
     ],
     "text": "t 0 127",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "int",
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-91",
     "maxclass": "newobj",
     "patching_rect": [
      266,
      580,
      78,
      22
     ],
     "text": "ctlout 81 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-92",
     "maxclass": "newobj",
     "patching_rect": [
      266,
      606,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-93",
     "maxclass": "comment",
     "patching_rect": [
      348,
      490,
      78,
      34
     ],
     "text": "Auto-switch \u00b7 CC 82",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-94",
     "maxclass": "button",
     "patching_rect": [
      348,
      526,
      24,
      24
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-95",
     "maxclass": "newobj",
     "patching_rect": [
      348,
      554,
      60,
      22
     ],
     "text": "t 0 127",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "int",
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-96",
     "maxclass": "newobj",
     "patching_rect": [
      348,
      580,
      78,
      22
     ],
     "text": "ctlout 82 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-97",
     "maxclass": "newobj",
     "patching_rect": [
      348,
      606,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-98",
     "maxclass": "comment",
     "patching_rect": [
      430,
      490,
      78,
      34
     ],
     "text": "Random order \u00b7 CC 84",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-99",
     "maxclass": "button",
     "patching_rect": [
      430,
      526,
      24,
      24
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-100",
     "maxclass": "newobj",
     "patching_rect": [
      430,
      554,
      60,
      22
     ],
     "text": "t 0 127",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "int",
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-101",
     "maxclass": "newobj",
     "patching_rect": [
      430,
      580,
      78,
      22
     ],
     "text": "ctlout 84 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-102",
     "maxclass": "newobj",
     "patching_rect": [
      430,
      606,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-103",
     "maxclass": "comment",
     "patching_rect": [
      20,
      640,
      78,
      34
     ],
     "text": "Titles on change \u00b7 CC 85",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-104",
     "maxclass": "button",
     "patching_rect": [
      20,
      676,
      24,
      24
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-105",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      704,
      60,
      22
     ],
     "text": "t 0 127",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "int",
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-106",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      730,
      78,
      22
     ],
     "text": "ctlout 85 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-107",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      756,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-108",
     "maxclass": "comment",
     "patching_rect": [
      102,
      640,
      78,
      34
     ],
     "text": "HD softening \u00b7 CC 86",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-109",
     "maxclass": "button",
     "patching_rect": [
      102,
      676,
      24,
      24
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-110",
     "maxclass": "newobj",
     "patching_rect": [
      102,
      704,
      60,
      22
     ],
     "text": "t 0 127",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "int",
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-111",
     "maxclass": "newobj",
     "patching_rect": [
      102,
      730,
      78,
      22
     ],
     "text": "ctlout 86 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-112",
     "maxclass": "newobj",
     "patching_rect": [
      102,
      756,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-113",
     "maxclass": "comment",
     "patching_rect": [
      184,
      640,
      78,
      34
     ],
     "text": "A/B compare \u00b7 CC 87",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-114",
     "maxclass": "button",
     "patching_rect": [
      184,
      676,
      24,
      24
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-115",
     "maxclass": "newobj",
     "patching_rect": [
      184,
      704,
      60,
      22
     ],
     "text": "t 0 127",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "int",
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-116",
     "maxclass": "newobj",
     "patching_rect": [
      184,
      730,
      78,
      22
     ],
     "text": "ctlout 87 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-117",
     "maxclass": "newobj",
     "patching_rect": [
      184,
      756,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-118",
     "maxclass": "comment",
     "patching_rect": [
      266,
      640,
      78,
      34
     ],
     "text": "Aspect \u00b7 CC 88",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-119",
     "maxclass": "button",
     "patching_rect": [
      266,
      676,
      24,
      24
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-120",
     "maxclass": "newobj",
     "patching_rect": [
      266,
      704,
      60,
      22
     ],
     "text": "t 0 127",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "int",
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-121",
     "maxclass": "newobj",
     "patching_rect": [
      266,
      730,
      78,
      22
     ],
     "text": "ctlout 88 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-122",
     "maxclass": "newobj",
     "patching_rect": [
      266,
      756,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-123",
     "maxclass": "comment",
     "patching_rect": [
      348,
      640,
      78,
      34
     ],
     "text": "Reset preset parameters \u00b7 CC 91",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-124",
     "maxclass": "button",
     "patching_rect": [
      348,
      676,
      24,
      24
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-125",
     "maxclass": "newobj",
     "patching_rect": [
      348,
      704,
      60,
      22
     ],
     "text": "t 0 127",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "int",
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-126",
     "maxclass": "newobj",
     "patching_rect": [
      348,
      730,
      78,
      22
     ],
     "text": "ctlout 91 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-127",
     "maxclass": "newobj",
     "patching_rect": [
      348,
      756,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-128",
     "maxclass": "comment",
     "patching_rect": [
      20,
      790,
      780,
      20
     ],
     "text": "Centre controls are neutral until first moved (the slider starts in the middle without sending).",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-129",
     "maxclass": "comment",
     "patching_rect": [
      20,
      830,
      780,
      24
     ],
     "text": "B \u00b7 Faderfox LV3 emulator: demo/raindance, demo/wheel, demo/pacman",
     "numinlets": 1,
     "numoutlets": 0,
     "fontsize": 16.0,
     "fontface": 1
    }
   },
   {
    "box": {
     "id": "obj-130",
     "maxclass": "comment",
     "patching_rect": [
      20,
      860,
      80,
      34
     ],
     "text": "Fader 1 \u00b7 ch 1 CC 7",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-131",
     "maxclass": "slider",
     "patching_rect": [
      20,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-132",
     "maxclass": "number",
     "patching_rect": [
      20,
      1012,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-133",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      1038,
      76,
      22
     ],
     "text": "ctlout 7 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-134",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      1064,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-135",
     "maxclass": "comment",
     "patching_rect": [
      106,
      860,
      80,
      34
     ],
     "text": "Fader 2 \u00b7 ch 2 CC 7",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-136",
     "maxclass": "slider",
     "patching_rect": [
      106,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-137",
     "maxclass": "number",
     "patching_rect": [
      106,
      1012,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-138",
     "maxclass": "newobj",
     "patching_rect": [
      106,
      1038,
      76,
      22
     ],
     "text": "ctlout 7 2",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-139",
     "maxclass": "newobj",
     "patching_rect": [
      106,
      1064,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-140",
     "maxclass": "comment",
     "patching_rect": [
      192,
      860,
      80,
      34
     ],
     "text": "Fader 3 \u00b7 ch 3 CC 7",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-141",
     "maxclass": "slider",
     "patching_rect": [
      192,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-142",
     "maxclass": "number",
     "patching_rect": [
      192,
      1012,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-143",
     "maxclass": "newobj",
     "patching_rect": [
      192,
      1038,
      76,
      22
     ],
     "text": "ctlout 7 3",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-144",
     "maxclass": "newobj",
     "patching_rect": [
      192,
      1064,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-145",
     "maxclass": "comment",
     "patching_rect": [
      278,
      860,
      80,
      34
     ],
     "text": "Fader 4 \u00b7 ch 4 CC 7",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-146",
     "maxclass": "slider",
     "patching_rect": [
      278,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-147",
     "maxclass": "number",
     "patching_rect": [
      278,
      1012,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-148",
     "maxclass": "newobj",
     "patching_rect": [
      278,
      1038,
      76,
      22
     ],
     "text": "ctlout 7 4",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-149",
     "maxclass": "newobj",
     "patching_rect": [
      278,
      1064,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-150",
     "maxclass": "comment",
     "patching_rect": [
      364,
      860,
      80,
      34
     ],
     "text": "Fader 5 \u00b7 ch 5 CC 7",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-151",
     "maxclass": "slider",
     "patching_rect": [
      364,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-152",
     "maxclass": "number",
     "patching_rect": [
      364,
      1012,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-153",
     "maxclass": "newobj",
     "patching_rect": [
      364,
      1038,
      76,
      22
     ],
     "text": "ctlout 7 5",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-154",
     "maxclass": "newobj",
     "patching_rect": [
      364,
      1064,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-155",
     "maxclass": "comment",
     "patching_rect": [
      450,
      860,
      80,
      34
     ],
     "text": "Fader 6 \u00b7 ch 6 CC 7",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-156",
     "maxclass": "slider",
     "patching_rect": [
      450,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-157",
     "maxclass": "number",
     "patching_rect": [
      450,
      1012,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-158",
     "maxclass": "newobj",
     "patching_rect": [
      450,
      1038,
      76,
      22
     ],
     "text": "ctlout 7 6",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-159",
     "maxclass": "newobj",
     "patching_rect": [
      450,
      1064,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-160",
     "maxclass": "comment",
     "patching_rect": [
      536,
      860,
      80,
      34
     ],
     "text": "Fader 7 \u00b7 ch 7 CC 7",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-161",
     "maxclass": "slider",
     "patching_rect": [
      536,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-162",
     "maxclass": "number",
     "patching_rect": [
      536,
      1012,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-163",
     "maxclass": "newobj",
     "patching_rect": [
      536,
      1038,
      76,
      22
     ],
     "text": "ctlout 7 7",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-164",
     "maxclass": "newobj",
     "patching_rect": [
      536,
      1064,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-165",
     "maxclass": "comment",
     "patching_rect": [
      622,
      860,
      80,
      34
     ],
     "text": "Fader 8 \u00b7 ch 8 CC 7",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-166",
     "maxclass": "slider",
     "patching_rect": [
      622,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-167",
     "maxclass": "number",
     "patching_rect": [
      622,
      1012,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-168",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      1038,
      76,
      22
     ],
     "text": "ctlout 7 8",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-169",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      1064,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-170",
     "maxclass": "comment",
     "patching_rect": [
      20,
      1120,
      780,
      20
     ],
     "text": "Encoders (relative): click + / \u2212 for one step, or drag the slider to turn. CC 24\u201327, any channel (sent on ch 1).",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-171",
     "maxclass": "comment",
     "patching_rect": [
      20,
      1142,
      140,
      20
     ],
     "text": "Encoder 1 \u00b7 CC 24",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-172",
     "maxclass": "message",
     "patching_rect": [
      20,
      1164,
      30,
      22
     ],
     "text": "1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-173",
     "maxclass": "message",
     "patching_rect": [
      56,
      1164,
      34,
      22
     ],
     "text": "127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-174",
     "maxclass": "comment",
     "patching_rect": [
      20,
      1188,
      80,
      20
     ],
     "text": "+1    \u22121",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-175",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      1210,
      80,
      22
     ],
     "text": "ctlout 24 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-176",
     "maxclass": "newobj",
     "patching_rect": [
      104,
      1210,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-177",
     "maxclass": "slider",
     "patching_rect": [
      96,
      1164,
      70,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-178",
     "maxclass": "newobj",
     "patching_rect": [
      96,
      1184,
      1,
      1
     ],
     "text": "t i i",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "int",
      "int"
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-179",
     "maxclass": "newobj",
     "patching_rect": [
      96,
      1184,
      1,
      1
     ],
     "text": "-",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-180",
     "maxclass": "newobj",
     "patching_rect": [
      96,
      1184,
      1,
      1
     ],
     "text": "expr ($i1 + 128) % 128",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-181",
     "maxclass": "comment",
     "patching_rect": [
      20,
      1238,
      60,
      20
     ],
     "text": "push \u00b7 CC 28",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-182",
     "maxclass": "toggle",
     "patching_rect": [
      20,
      1258,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-183",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      1284,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-184",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      1310,
      80,
      22
     ],
     "text": "ctlout 28 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-185",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      1336,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-186",
     "maxclass": "comment",
     "patching_rect": [
      170,
      1142,
      140,
      20
     ],
     "text": "Encoder 2 \u00b7 CC 25",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-187",
     "maxclass": "message",
     "patching_rect": [
      170,
      1164,
      30,
      22
     ],
     "text": "1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-188",
     "maxclass": "message",
     "patching_rect": [
      206,
      1164,
      34,
      22
     ],
     "text": "127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-189",
     "maxclass": "comment",
     "patching_rect": [
      170,
      1188,
      80,
      20
     ],
     "text": "+1    \u22121",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-190",
     "maxclass": "newobj",
     "patching_rect": [
      170,
      1210,
      80,
      22
     ],
     "text": "ctlout 25 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-191",
     "maxclass": "newobj",
     "patching_rect": [
      254,
      1210,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-192",
     "maxclass": "slider",
     "patching_rect": [
      246,
      1164,
      70,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-193",
     "maxclass": "newobj",
     "patching_rect": [
      246,
      1184,
      1,
      1
     ],
     "text": "t i i",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "int",
      "int"
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-194",
     "maxclass": "newobj",
     "patching_rect": [
      246,
      1184,
      1,
      1
     ],
     "text": "-",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-195",
     "maxclass": "newobj",
     "patching_rect": [
      246,
      1184,
      1,
      1
     ],
     "text": "expr ($i1 + 128) % 128",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-196",
     "maxclass": "comment",
     "patching_rect": [
      170,
      1238,
      60,
      20
     ],
     "text": "push \u00b7 CC 29",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-197",
     "maxclass": "toggle",
     "patching_rect": [
      170,
      1258,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-198",
     "maxclass": "newobj",
     "patching_rect": [
      170,
      1284,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-199",
     "maxclass": "newobj",
     "patching_rect": [
      170,
      1310,
      80,
      22
     ],
     "text": "ctlout 29 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-200",
     "maxclass": "newobj",
     "patching_rect": [
      170,
      1336,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-201",
     "maxclass": "comment",
     "patching_rect": [
      320,
      1142,
      140,
      20
     ],
     "text": "Encoder 3 \u00b7 CC 26",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-202",
     "maxclass": "message",
     "patching_rect": [
      320,
      1164,
      30,
      22
     ],
     "text": "1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-203",
     "maxclass": "message",
     "patching_rect": [
      356,
      1164,
      34,
      22
     ],
     "text": "127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-204",
     "maxclass": "comment",
     "patching_rect": [
      320,
      1188,
      80,
      20
     ],
     "text": "+1    \u22121",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-205",
     "maxclass": "newobj",
     "patching_rect": [
      320,
      1210,
      80,
      22
     ],
     "text": "ctlout 26 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-206",
     "maxclass": "newobj",
     "patching_rect": [
      404,
      1210,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-207",
     "maxclass": "slider",
     "patching_rect": [
      396,
      1164,
      70,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-208",
     "maxclass": "newobj",
     "patching_rect": [
      396,
      1184,
      1,
      1
     ],
     "text": "t i i",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "int",
      "int"
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-209",
     "maxclass": "newobj",
     "patching_rect": [
      396,
      1184,
      1,
      1
     ],
     "text": "-",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-210",
     "maxclass": "newobj",
     "patching_rect": [
      396,
      1184,
      1,
      1
     ],
     "text": "expr ($i1 + 128) % 128",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-211",
     "maxclass": "comment",
     "patching_rect": [
      320,
      1238,
      60,
      20
     ],
     "text": "push \u00b7 CC 30",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-212",
     "maxclass": "toggle",
     "patching_rect": [
      320,
      1258,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-213",
     "maxclass": "newobj",
     "patching_rect": [
      320,
      1284,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-214",
     "maxclass": "newobj",
     "patching_rect": [
      320,
      1310,
      80,
      22
     ],
     "text": "ctlout 30 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-215",
     "maxclass": "newobj",
     "patching_rect": [
      320,
      1336,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-216",
     "maxclass": "comment",
     "patching_rect": [
      470,
      1142,
      140,
      20
     ],
     "text": "Encoder 4 \u00b7 CC 27",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-217",
     "maxclass": "message",
     "patching_rect": [
      470,
      1164,
      30,
      22
     ],
     "text": "1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-218",
     "maxclass": "message",
     "patching_rect": [
      506,
      1164,
      34,
      22
     ],
     "text": "127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-219",
     "maxclass": "comment",
     "patching_rect": [
      470,
      1188,
      80,
      20
     ],
     "text": "+1    \u22121",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-220",
     "maxclass": "newobj",
     "patching_rect": [
      470,
      1210,
      80,
      22
     ],
     "text": "ctlout 27 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-221",
     "maxclass": "newobj",
     "patching_rect": [
      554,
      1210,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-222",
     "maxclass": "slider",
     "patching_rect": [
      546,
      1164,
      70,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-223",
     "maxclass": "newobj",
     "patching_rect": [
      546,
      1184,
      1,
      1
     ],
     "text": "t i i",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "int",
      "int"
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-224",
     "maxclass": "newobj",
     "patching_rect": [
      546,
      1184,
      1,
      1
     ],
     "text": "-",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-225",
     "maxclass": "newobj",
     "patching_rect": [
      546,
      1184,
      1,
      1
     ],
     "text": "expr ($i1 + 128) % 128",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-226",
     "maxclass": "comment",
     "patching_rect": [
      470,
      1238,
      60,
      20
     ],
     "text": "push \u00b7 CC 31",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-227",
     "maxclass": "toggle",
     "patching_rect": [
      470,
      1258,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-228",
     "maxclass": "newobj",
     "patching_rect": [
      470,
      1284,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-229",
     "maxclass": "newobj",
     "patching_rect": [
      470,
      1310,
      80,
      22
     ],
     "text": "ctlout 31 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-230",
     "maxclass": "newobj",
     "patching_rect": [
      470,
      1336,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-231",
     "maxclass": "comment",
     "patching_rect": [
      20,
      1370,
      780,
      20
     ],
     "text": "Green buttons: CC 16 on ch 1\u20138 \u00b7 Blue buttons: CC 17 on ch 1\u20138 (toggle = held/on)",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-232",
     "maxclass": "comment",
     "patching_rect": [
      20,
      1392,
      60,
      20
     ],
     "text": "green 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-233",
     "maxclass": "toggle",
     "patching_rect": [
      20,
      1412,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-234",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      1438,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-235",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      1464,
      80,
      22
     ],
     "text": "ctlout 16 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-236",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      1490,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-237",
     "maxclass": "comment",
     "patching_rect": [
      20,
      1520,
      60,
      20
     ],
     "text": "blue 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-238",
     "maxclass": "toggle",
     "patching_rect": [
      20,
      1540,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-239",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      1566,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-240",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      1592,
      80,
      22
     ],
     "text": "ctlout 17 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-241",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      1618,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-242",
     "maxclass": "comment",
     "patching_rect": [
      106,
      1392,
      60,
      20
     ],
     "text": "green 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-243",
     "maxclass": "toggle",
     "patching_rect": [
      106,
      1412,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-244",
     "maxclass": "newobj",
     "patching_rect": [
      106,
      1438,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-245",
     "maxclass": "newobj",
     "patching_rect": [
      106,
      1464,
      80,
      22
     ],
     "text": "ctlout 16 2",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-246",
     "maxclass": "newobj",
     "patching_rect": [
      106,
      1490,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-247",
     "maxclass": "comment",
     "patching_rect": [
      106,
      1520,
      60,
      20
     ],
     "text": "blue 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-248",
     "maxclass": "toggle",
     "patching_rect": [
      106,
      1540,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-249",
     "maxclass": "newobj",
     "patching_rect": [
      106,
      1566,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-250",
     "maxclass": "newobj",
     "patching_rect": [
      106,
      1592,
      80,
      22
     ],
     "text": "ctlout 17 2",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-251",
     "maxclass": "newobj",
     "patching_rect": [
      106,
      1618,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-252",
     "maxclass": "comment",
     "patching_rect": [
      192,
      1392,
      60,
      20
     ],
     "text": "green 3",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-253",
     "maxclass": "toggle",
     "patching_rect": [
      192,
      1412,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-254",
     "maxclass": "newobj",
     "patching_rect": [
      192,
      1438,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-255",
     "maxclass": "newobj",
     "patching_rect": [
      192,
      1464,
      80,
      22
     ],
     "text": "ctlout 16 3",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-256",
     "maxclass": "newobj",
     "patching_rect": [
      192,
      1490,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-257",
     "maxclass": "comment",
     "patching_rect": [
      192,
      1520,
      60,
      20
     ],
     "text": "blue 3",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-258",
     "maxclass": "toggle",
     "patching_rect": [
      192,
      1540,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-259",
     "maxclass": "newobj",
     "patching_rect": [
      192,
      1566,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-260",
     "maxclass": "newobj",
     "patching_rect": [
      192,
      1592,
      80,
      22
     ],
     "text": "ctlout 17 3",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-261",
     "maxclass": "newobj",
     "patching_rect": [
      192,
      1618,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-262",
     "maxclass": "comment",
     "patching_rect": [
      278,
      1392,
      60,
      20
     ],
     "text": "green 4",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-263",
     "maxclass": "toggle",
     "patching_rect": [
      278,
      1412,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-264",
     "maxclass": "newobj",
     "patching_rect": [
      278,
      1438,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-265",
     "maxclass": "newobj",
     "patching_rect": [
      278,
      1464,
      80,
      22
     ],
     "text": "ctlout 16 4",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-266",
     "maxclass": "newobj",
     "patching_rect": [
      278,
      1490,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-267",
     "maxclass": "comment",
     "patching_rect": [
      278,
      1520,
      60,
      20
     ],
     "text": "blue 4",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-268",
     "maxclass": "toggle",
     "patching_rect": [
      278,
      1540,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-269",
     "maxclass": "newobj",
     "patching_rect": [
      278,
      1566,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-270",
     "maxclass": "newobj",
     "patching_rect": [
      278,
      1592,
      80,
      22
     ],
     "text": "ctlout 17 4",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-271",
     "maxclass": "newobj",
     "patching_rect": [
      278,
      1618,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-272",
     "maxclass": "comment",
     "patching_rect": [
      364,
      1392,
      60,
      20
     ],
     "text": "green 5",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-273",
     "maxclass": "toggle",
     "patching_rect": [
      364,
      1412,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-274",
     "maxclass": "newobj",
     "patching_rect": [
      364,
      1438,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-275",
     "maxclass": "newobj",
     "patching_rect": [
      364,
      1464,
      80,
      22
     ],
     "text": "ctlout 16 5",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-276",
     "maxclass": "newobj",
     "patching_rect": [
      364,
      1490,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-277",
     "maxclass": "comment",
     "patching_rect": [
      364,
      1520,
      60,
      20
     ],
     "text": "blue 5",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-278",
     "maxclass": "toggle",
     "patching_rect": [
      364,
      1540,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-279",
     "maxclass": "newobj",
     "patching_rect": [
      364,
      1566,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-280",
     "maxclass": "newobj",
     "patching_rect": [
      364,
      1592,
      80,
      22
     ],
     "text": "ctlout 17 5",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-281",
     "maxclass": "newobj",
     "patching_rect": [
      364,
      1618,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-282",
     "maxclass": "comment",
     "patching_rect": [
      450,
      1392,
      60,
      20
     ],
     "text": "green 6",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-283",
     "maxclass": "toggle",
     "patching_rect": [
      450,
      1412,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-284",
     "maxclass": "newobj",
     "patching_rect": [
      450,
      1438,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-285",
     "maxclass": "newobj",
     "patching_rect": [
      450,
      1464,
      80,
      22
     ],
     "text": "ctlout 16 6",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-286",
     "maxclass": "newobj",
     "patching_rect": [
      450,
      1490,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-287",
     "maxclass": "comment",
     "patching_rect": [
      450,
      1520,
      60,
      20
     ],
     "text": "blue 6",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-288",
     "maxclass": "toggle",
     "patching_rect": [
      450,
      1540,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-289",
     "maxclass": "newobj",
     "patching_rect": [
      450,
      1566,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-290",
     "maxclass": "newobj",
     "patching_rect": [
      450,
      1592,
      80,
      22
     ],
     "text": "ctlout 17 6",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-291",
     "maxclass": "newobj",
     "patching_rect": [
      450,
      1618,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-292",
     "maxclass": "comment",
     "patching_rect": [
      536,
      1392,
      60,
      20
     ],
     "text": "green 7",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-293",
     "maxclass": "toggle",
     "patching_rect": [
      536,
      1412,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-294",
     "maxclass": "newobj",
     "patching_rect": [
      536,
      1438,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-295",
     "maxclass": "newobj",
     "patching_rect": [
      536,
      1464,
      80,
      22
     ],
     "text": "ctlout 16 7",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-296",
     "maxclass": "newobj",
     "patching_rect": [
      536,
      1490,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-297",
     "maxclass": "comment",
     "patching_rect": [
      536,
      1520,
      60,
      20
     ],
     "text": "blue 7",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-298",
     "maxclass": "toggle",
     "patching_rect": [
      536,
      1540,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-299",
     "maxclass": "newobj",
     "patching_rect": [
      536,
      1566,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-300",
     "maxclass": "newobj",
     "patching_rect": [
      536,
      1592,
      80,
      22
     ],
     "text": "ctlout 17 7",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-301",
     "maxclass": "newobj",
     "patching_rect": [
      536,
      1618,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-302",
     "maxclass": "comment",
     "patching_rect": [
      622,
      1392,
      60,
      20
     ],
     "text": "green 8",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-303",
     "maxclass": "toggle",
     "patching_rect": [
      622,
      1412,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-304",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      1438,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-305",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      1464,
      80,
      22
     ],
     "text": "ctlout 16 8",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-306",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      1490,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-307",
     "maxclass": "comment",
     "patching_rect": [
      622,
      1520,
      60,
      20
     ],
     "text": "blue 8",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-308",
     "maxclass": "toggle",
     "patching_rect": [
      622,
      1540,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-309",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      1566,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-310",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      1592,
      80,
      22
     ],
     "text": "ctlout 17 8",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-311",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      1618,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-312",
     "maxclass": "comment",
     "patching_rect": [
      20,
      1660,
      780,
      20
     ],
     "text": "Joysticks: ch 9 (joy 1) and ch 10 (joy 2) \u00b7 X = CC 1, Y = CC 2, FX switch = CC 4",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-313",
     "maxclass": "comment",
     "patching_rect": [
      20,
      1682,
      80,
      34
     ],
     "text": "joy1 X \u00b7 ch 9 CC 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-314",
     "maxclass": "slider",
     "patching_rect": [
      20,
      1718,
      22,
      80
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-315",
     "maxclass": "number",
     "patching_rect": [
      20,
      1804,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-316",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      1830,
      76,
      22
     ],
     "text": "ctlout 1 9",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-317",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      1856,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-318",
     "maxclass": "comment",
     "patching_rect": [
      106,
      1682,
      80,
      34
     ],
     "text": "joy1 Y \u00b7 ch 9 CC 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-319",
     "maxclass": "slider",
     "patching_rect": [
      106,
      1718,
      22,
      80
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-320",
     "maxclass": "number",
     "patching_rect": [
      106,
      1804,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-321",
     "maxclass": "newobj",
     "patching_rect": [
      106,
      1830,
      76,
      22
     ],
     "text": "ctlout 2 9",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-322",
     "maxclass": "newobj",
     "patching_rect": [
      106,
      1856,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-323",
     "maxclass": "comment",
     "patching_rect": [
      192,
      1682,
      60,
      20
     ],
     "text": "fx1 CC 4",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-324",
     "maxclass": "toggle",
     "patching_rect": [
      192,
      1702,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-325",
     "maxclass": "newobj",
     "patching_rect": [
      192,
      1728,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-326",
     "maxclass": "newobj",
     "patching_rect": [
      192,
      1754,
      80,
      22
     ],
     "text": "ctlout 4 9",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-327",
     "maxclass": "newobj",
     "patching_rect": [
      192,
      1780,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-328",
     "maxclass": "comment",
     "patching_rect": [
      280,
      1682,
      80,
      34
     ],
     "text": "joy2 X \u00b7 ch 10 CC 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-329",
     "maxclass": "slider",
     "patching_rect": [
      280,
      1718,
      22,
      80
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-330",
     "maxclass": "number",
     "patching_rect": [
      280,
      1804,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-331",
     "maxclass": "newobj",
     "patching_rect": [
      280,
      1830,
      76,
      22
     ],
     "text": "ctlout 1 10",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-332",
     "maxclass": "newobj",
     "patching_rect": [
      280,
      1856,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-333",
     "maxclass": "comment",
     "patching_rect": [
      366,
      1682,
      80,
      34
     ],
     "text": "joy2 Y \u00b7 ch 10 CC 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-334",
     "maxclass": "slider",
     "patching_rect": [
      366,
      1718,
      22,
      80
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-335",
     "maxclass": "number",
     "patching_rect": [
      366,
      1804,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-336",
     "maxclass": "newobj",
     "patching_rect": [
      366,
      1830,
      76,
      22
     ],
     "text": "ctlout 2 10",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-337",
     "maxclass": "newobj",
     "patching_rect": [
      366,
      1856,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-338",
     "maxclass": "comment",
     "patching_rect": [
      452,
      1682,
      60,
      20
     ],
     "text": "fx2 CC 4",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-339",
     "maxclass": "toggle",
     "patching_rect": [
      452,
      1702,
      22,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "obj-340",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      1728,
      40,
      22
     ],
     "text": "* 127",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-341",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      1754,
      80,
      22
     ],
     "text": "ctlout 4 10",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-342",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      1780,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-343",
     "maxclass": "comment",
     "patching_rect": [
      20,
      1920,
      780,
      24
     ],
     "text": "C \u00b7 'Tornado (Rain Dance MIDI RMX)': CC 12, 13, 7, 40, 102\u2013105, any channel",
     "numinlets": 1,
     "numoutlets": 0,
     "fontsize": 16.0,
     "fontface": 1
    }
   },
   {
    "box": {
     "id": "obj-344",
     "maxclass": "comment",
     "patching_rect": [
      20,
      1950,
      80,
      34
     ],
     "text": "padx 12",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-345",
     "maxclass": "slider",
     "patching_rect": [
      20,
      1986,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-346",
     "maxclass": "number",
     "patching_rect": [
      20,
      2102,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-347",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      2128,
      76,
      22
     ],
     "text": "ctlout 12 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-348",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      2154,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-349",
     "maxclass": "comment",
     "patching_rect": [
      106,
      1950,
      80,
      34
     ],
     "text": "pady 13",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-350",
     "maxclass": "slider",
     "patching_rect": [
      106,
      1986,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-351",
     "maxclass": "number",
     "patching_rect": [
      106,
      2102,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-352",
     "maxclass": "newobj",
     "patching_rect": [
      106,
      2128,
      76,
      22
     ],
     "text": "ctlout 13 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-353",
     "maxclass": "newobj",
     "patching_rect": [
      106,
      2154,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-354",
     "maxclass": "comment",
     "patching_rect": [
      192,
      1950,
      80,
      34
     ],
     "text": "fader 7",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-355",
     "maxclass": "slider",
     "patching_rect": [
      192,
      1986,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-356",
     "maxclass": "number",
     "patching_rect": [
      192,
      2102,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-357",
     "maxclass": "newobj",
     "patching_rect": [
      192,
      2128,
      76,
      22
     ],
     "text": "ctlout 7 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-358",
     "maxclass": "newobj",
     "patching_rect": [
      192,
      2154,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-359",
     "maxclass": "comment",
     "patching_rect": [
      278,
      1950,
      80,
      34
     ],
     "text": "e1 40",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-360",
     "maxclass": "slider",
     "patching_rect": [
      278,
      1986,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-361",
     "maxclass": "number",
     "patching_rect": [
      278,
      2102,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-362",
     "maxclass": "newobj",
     "patching_rect": [
      278,
      2128,
      76,
      22
     ],
     "text": "ctlout 40 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-363",
     "maxclass": "newobj",
     "patching_rect": [
      278,
      2154,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-364",
     "maxclass": "comment",
     "patching_rect": [
      364,
      1950,
      80,
      34
     ],
     "text": "vfader1 102",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-365",
     "maxclass": "slider",
     "patching_rect": [
      364,
      1986,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-366",
     "maxclass": "number",
     "patching_rect": [
      364,
      2102,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-367",
     "maxclass": "newobj",
     "patching_rect": [
      364,
      2128,
      76,
      22
     ],
     "text": "ctlout 102 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-368",
     "maxclass": "newobj",
     "patching_rect": [
      364,
      2154,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-369",
     "maxclass": "comment",
     "patching_rect": [
      450,
      1950,
      80,
      34
     ],
     "text": "vfader2 103",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-370",
     "maxclass": "slider",
     "patching_rect": [
      450,
      1986,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-371",
     "maxclass": "number",
     "patching_rect": [
      450,
      2102,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-372",
     "maxclass": "newobj",
     "patching_rect": [
      450,
      2128,
      76,
      22
     ],
     "text": "ctlout 103 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-373",
     "maxclass": "newobj",
     "patching_rect": [
      450,
      2154,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-374",
     "maxclass": "comment",
     "patching_rect": [
      536,
      1950,
      80,
      34
     ],
     "text": "vfader3 104",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-375",
     "maxclass": "slider",
     "patching_rect": [
      536,
      1986,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-376",
     "maxclass": "number",
     "patching_rect": [
      536,
      2102,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-377",
     "maxclass": "newobj",
     "patching_rect": [
      536,
      2128,
      76,
      22
     ],
     "text": "ctlout 104 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-378",
     "maxclass": "newobj",
     "patching_rect": [
      536,
      2154,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-379",
     "maxclass": "comment",
     "patching_rect": [
      622,
      1950,
      80,
      34
     ],
     "text": "vfader4 105",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-380",
     "maxclass": "slider",
     "patching_rect": [
      622,
      1986,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-381",
     "maxclass": "number",
     "patching_rect": [
      622,
      2102,
      46,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-382",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      2128,
      76,
      22
     ],
     "text": "ctlout 105 1",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-383",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      2154,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-384",
     "maxclass": "comment",
     "patching_rect": [
      20,
      2210,
      780,
      24
     ],
     "text": "D \u00b7 Program Change: selects a preset",
     "numinlets": 1,
     "numoutlets": 0,
     "fontsize": 16.0,
     "fontface": 1
    }
   },
   {
    "box": {
     "id": "obj-385",
     "maxclass": "comment",
     "patching_rect": [
      20,
      2236,
      780,
      20
     ],
     "text": "Max counts from 1: program 1 = first preset in the Library (the app receives 0).",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-386",
     "maxclass": "slider",
     "patching_rect": [
      20,
      2260,
      400,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 123.0
    }
   },
   {
    "box": {
     "id": "obj-387",
     "maxclass": "number",
     "patching_rect": [
      430,
      2260,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 1,
     "maximum": 128
    }
   },
   {
    "box": {
     "id": "obj-388",
     "maxclass": "newobj",
     "patching_rect": [
      490,
      2260,
      40,
      20
     ],
     "text": "+ 1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "obj-389",
     "maxclass": "newobj",
     "patching_rect": [
      430,
      2288,
      60,
      22
     ],
     "text": "pgmout 1",
     "numinlets": 2,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-390",
     "maxclass": "newobj",
     "patching_rect": [
      500,
      2288,
      66,
      22
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-391",
     "maxclass": "comment",
     "patching_rect": [
      20,
      2284,
      400,
      20
     ],
     "text": "slider = Library position (0\u2013122); Max sends it as program 1\u2013123",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-392",
     "maxclass": "comment",
     "patching_rect": [
      900,
      20,
      820,
      24
     ],
     "text": "OSC  \u2192  Milkymist RS  (UDP 127.0.0.1 : 4444)",
     "numinlets": 1,
     "numoutlets": 0,
     "fontsize": 16.0,
     "fontface": 1
    }
   },
   {
    "box": {
     "id": "obj-393",
     "maxclass": "comment",
     "patching_rect": [
      900,
      46,
      820,
      36
     ],
     "text": "Same Mac: leave as is. Another computer: change the address in the udpsend box. Values are 0.0\u20131.0; a message with no value is a button press.",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-394",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      86,
      160,
      22
     ],
     "text": "udpsend 127.0.0.1 4444",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-395",
     "maxclass": "newobj",
     "patching_rect": [
      1080,
      86,
      70,
      22
     ],
     "text": "r mm_osc",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-396",
     "maxclass": "comment",
     "patching_rect": [
      900,
      190,
      820,
      24
     ],
     "text": "A \u00b7 Controls for EVERY preset \u00b7 /mm/<id> \u00b7 from docs/CONTROLS.md",
     "numinlets": 1,
     "numoutlets": 0,
     "fontsize": 16.0,
     "fontface": 1
    }
   },
   {
    "box": {
     "id": "obj-397",
     "maxclass": "comment",
     "patching_rect": [
      900,
      220,
      68,
      34
     ],
     "text": "Zoom",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-398",
     "maxclass": "slider",
     "patching_rect": [
      900,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-399",
     "maxclass": "flonum",
     "patching_rect": [
      900,
      372,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-400",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      400,
      68,
      22
     ],
     "text": "prepend /mm/zoom",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-401",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      426,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-402",
     "maxclass": "newobj",
     "patching_rect": [
      926,
      256,
      42,
      22
     ],
     "text": "loadmess set 0.5",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-403",
     "maxclass": "comment",
     "patching_rect": [
      976,
      220,
      68,
      34
     ],
     "text": "Rotation",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-404",
     "maxclass": "slider",
     "patching_rect": [
      976,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-405",
     "maxclass": "flonum",
     "patching_rect": [
      976,
      372,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-406",
     "maxclass": "newobj",
     "patching_rect": [
      976,
      400,
      68,
      22
     ],
     "text": "prepend /mm/rotate",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-407",
     "maxclass": "newobj",
     "patching_rect": [
      976,
      426,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-408",
     "maxclass": "newobj",
     "patching_rect": [
      1002,
      256,
      42,
      22
     ],
     "text": "loadmess set 0.5",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-409",
     "maxclass": "comment",
     "patching_rect": [
      1052,
      220,
      68,
      34
     ],
     "text": "Move X",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-410",
     "maxclass": "slider",
     "patching_rect": [
      1052,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-411",
     "maxclass": "flonum",
     "patching_rect": [
      1052,
      372,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-412",
     "maxclass": "newobj",
     "patching_rect": [
      1052,
      400,
      68,
      22
     ],
     "text": "prepend /mm/moveX",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-413",
     "maxclass": "newobj",
     "patching_rect": [
      1052,
      426,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-414",
     "maxclass": "newobj",
     "patching_rect": [
      1078,
      256,
      42,
      22
     ],
     "text": "loadmess set 0.5",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-415",
     "maxclass": "comment",
     "patching_rect": [
      1128,
      220,
      68,
      34
     ],
     "text": "Move Y",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-416",
     "maxclass": "slider",
     "patching_rect": [
      1128,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-417",
     "maxclass": "flonum",
     "patching_rect": [
      1128,
      372,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-418",
     "maxclass": "newobj",
     "patching_rect": [
      1128,
      400,
      68,
      22
     ],
     "text": "prepend /mm/moveY",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-419",
     "maxclass": "newobj",
     "patching_rect": [
      1128,
      426,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-420",
     "maxclass": "newobj",
     "patching_rect": [
      1154,
      256,
      42,
      22
     ],
     "text": "loadmess set 0.5",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-421",
     "maxclass": "comment",
     "patching_rect": [
      1204,
      220,
      68,
      34
     ],
     "text": "Trails",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-422",
     "maxclass": "slider",
     "patching_rect": [
      1204,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-423",
     "maxclass": "flonum",
     "patching_rect": [
      1204,
      372,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-424",
     "maxclass": "newobj",
     "patching_rect": [
      1204,
      400,
      68,
      22
     ],
     "text": "prepend /mm/trails",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-425",
     "maxclass": "newobj",
     "patching_rect": [
      1204,
      426,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-426",
     "maxclass": "comment",
     "patching_rect": [
      1280,
      220,
      68,
      34
     ],
     "text": "Waveform brightness",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-427",
     "maxclass": "slider",
     "patching_rect": [
      1280,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-428",
     "maxclass": "flonum",
     "patching_rect": [
      1280,
      372,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-429",
     "maxclass": "newobj",
     "patching_rect": [
      1280,
      400,
      68,
      22
     ],
     "text": "prepend /mm/wave",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-430",
     "maxclass": "newobj",
     "patching_rect": [
      1280,
      426,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-431",
     "maxclass": "newobj",
     "patching_rect": [
      1306,
      256,
      42,
      22
     ],
     "text": "loadmess set 0.5",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-432",
     "maxclass": "comment",
     "patching_rect": [
      1356,
      220,
      68,
      34
     ],
     "text": "Camera mix",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-433",
     "maxclass": "slider",
     "patching_rect": [
      1356,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-434",
     "maxclass": "flonum",
     "patching_rect": [
      1356,
      372,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-435",
     "maxclass": "newobj",
     "patching_rect": [
      1356,
      400,
      68,
      22
     ],
     "text": "prepend /mm/camera",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-436",
     "maxclass": "newobj",
     "patching_rect": [
      1356,
      426,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-437",
     "maxclass": "comment",
     "patching_rect": [
      1432,
      220,
      68,
      34
     ],
     "text": "Echo",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-438",
     "maxclass": "slider",
     "patching_rect": [
      1432,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-439",
     "maxclass": "flonum",
     "patching_rect": [
      1432,
      372,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-440",
     "maxclass": "newobj",
     "patching_rect": [
      1432,
      400,
      68,
      22
     ],
     "text": "prepend /mm/echo",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-441",
     "maxclass": "newobj",
     "patching_rect": [
      1432,
      426,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-442",
     "maxclass": "comment",
     "patching_rect": [
      1508,
      220,
      68,
      34
     ],
     "text": "Auto-switch interval",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-443",
     "maxclass": "slider",
     "patching_rect": [
      1508,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-444",
     "maxclass": "flonum",
     "patching_rect": [
      1508,
      372,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-445",
     "maxclass": "newobj",
     "patching_rect": [
      1508,
      400,
      68,
      22
     ],
     "text": "prepend /mm/interval",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-446",
     "maxclass": "newobj",
     "patching_rect": [
      1508,
      426,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-447",
     "maxclass": "comment",
     "patching_rect": [
      1584,
      220,
      68,
      34
     ],
     "text": "Feedback size",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-448",
     "maxclass": "slider",
     "patching_rect": [
      1584,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-449",
     "maxclass": "flonum",
     "patching_rect": [
      1584,
      372,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-450",
     "maxclass": "newobj",
     "patching_rect": [
      1584,
      400,
      68,
      22
     ],
     "text": "prepend /mm/size",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-451",
     "maxclass": "newobj",
     "patching_rect": [
      1584,
      426,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-452",
     "maxclass": "comment",
     "patching_rect": [
      1660,
      220,
      68,
      34
     ],
     "text": "Audio gain",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-453",
     "maxclass": "slider",
     "patching_rect": [
      1660,
      256,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-454",
     "maxclass": "flonum",
     "patching_rect": [
      1660,
      372,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-455",
     "maxclass": "newobj",
     "patching_rect": [
      1660,
      400,
      68,
      22
     ],
     "text": "prepend /mm/gain",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-456",
     "maxclass": "newobj",
     "patching_rect": [
      1660,
      426,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-457",
     "maxclass": "newobj",
     "patching_rect": [
      1686,
      256,
      42,
      22
     ],
     "text": "loadmess set 0.5",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-458",
     "maxclass": "comment",
     "patching_rect": [
      900,
      460,
      400,
      20
     ],
     "text": "Buttons: click to send (no value = press).",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-459",
     "maxclass": "message",
     "patching_rect": [
      900,
      484,
      150,
      22
     ],
     "text": "/mm/prev",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-460",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      510,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-461",
     "maxclass": "message",
     "patching_rect": [
      1060,
      484,
      150,
      22
     ],
     "text": "/mm/next",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-462",
     "maxclass": "newobj",
     "patching_rect": [
      1060,
      510,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-463",
     "maxclass": "message",
     "patching_rect": [
      1220,
      484,
      150,
      22
     ],
     "text": "/mm/blackout",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-464",
     "maxclass": "newobj",
     "patching_rect": [
      1220,
      510,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-465",
     "maxclass": "message",
     "patching_rect": [
      1380,
      484,
      150,
      22
     ],
     "text": "/mm/title",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-466",
     "maxclass": "newobj",
     "patching_rect": [
      1380,
      510,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-467",
     "maxclass": "message",
     "patching_rect": [
      1540,
      484,
      150,
      22
     ],
     "text": "/mm/auto",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-468",
     "maxclass": "newobj",
     "patching_rect": [
      1540,
      510,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-469",
     "maxclass": "message",
     "patching_rect": [
      900,
      540,
      150,
      22
     ],
     "text": "/mm/random",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-470",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      566,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-471",
     "maxclass": "message",
     "patching_rect": [
      1060,
      540,
      150,
      22
     ],
     "text": "/mm/titles",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-472",
     "maxclass": "newobj",
     "patching_rect": [
      1060,
      566,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-473",
     "maxclass": "message",
     "patching_rect": [
      1220,
      540,
      150,
      22
     ],
     "text": "/mm/soften",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-474",
     "maxclass": "newobj",
     "patching_rect": [
      1220,
      566,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-475",
     "maxclass": "message",
     "patching_rect": [
      1380,
      540,
      150,
      22
     ],
     "text": "/mm/compare",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-476",
     "maxclass": "newobj",
     "patching_rect": [
      1380,
      566,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-477",
     "maxclass": "message",
     "patching_rect": [
      1540,
      540,
      150,
      22
     ],
     "text": "/mm/aspect",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-478",
     "maxclass": "newobj",
     "patching_rect": [
      1540,
      566,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-479",
     "maxclass": "message",
     "patching_rect": [
      900,
      596,
      150,
      22
     ],
     "text": "/mm/reset",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-480",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      622,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-481",
     "maxclass": "comment",
     "patching_rect": [
      900,
      830,
      820,
      24
     ],
     "text": "B \u00b7 demo/raindance's own controls \u00b7 /preset/<control> (play demo/raindance first)",
     "numinlets": 1,
     "numoutlets": 0,
     "fontsize": 16.0,
     "fontface": 1
    }
   },
   {
    "box": {
     "id": "obj-482",
     "maxclass": "comment",
     "patching_rect": [
      900,
      860,
      68,
      34
     ],
     "text": "fader1 \u2192 whirl",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-483",
     "maxclass": "slider",
     "patching_rect": [
      900,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-484",
     "maxclass": "flonum",
     "patching_rect": [
      900,
      1012,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-485",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      1040,
      68,
      22
     ],
     "text": "prepend /preset/fader1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-486",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      1066,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-487",
     "maxclass": "comment",
     "patching_rect": [
      976,
      860,
      68,
      34
     ],
     "text": "fader2 \u2192 growth",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-488",
     "maxclass": "slider",
     "patching_rect": [
      976,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-489",
     "maxclass": "flonum",
     "patching_rect": [
      976,
      1012,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-490",
     "maxclass": "newobj",
     "patching_rect": [
      976,
      1040,
      68,
      22
     ],
     "text": "prepend /preset/fader2",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-491",
     "maxclass": "newobj",
     "patching_rect": [
      976,
      1066,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-492",
     "maxclass": "comment",
     "patching_rect": [
      1052,
      860,
      68,
      34
     ],
     "text": "fader3 \u2192 radius",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-493",
     "maxclass": "slider",
     "patching_rect": [
      1052,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-494",
     "maxclass": "flonum",
     "patching_rect": [
      1052,
      1012,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-495",
     "maxclass": "newobj",
     "patching_rect": [
      1052,
      1040,
      68,
      22
     ],
     "text": "prepend /preset/fader3",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-496",
     "maxclass": "newobj",
     "patching_rect": [
      1052,
      1066,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-497",
     "maxclass": "comment",
     "patching_rect": [
      1128,
      860,
      68,
      34
     ],
     "text": "fader4 \u2192 sensitivity",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-498",
     "maxclass": "slider",
     "patching_rect": [
      1128,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-499",
     "maxclass": "flonum",
     "patching_rect": [
      1128,
      1012,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-500",
     "maxclass": "newobj",
     "patching_rect": [
      1128,
      1040,
      68,
      22
     ],
     "text": "prepend /preset/fader4",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-501",
     "maxclass": "newobj",
     "patching_rect": [
      1128,
      1066,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-502",
     "maxclass": "comment",
     "patching_rect": [
      1204,
      860,
      68,
      34
     ],
     "text": "fader5 \u2192 red",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-503",
     "maxclass": "slider",
     "patching_rect": [
      1204,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-504",
     "maxclass": "flonum",
     "patching_rect": [
      1204,
      1012,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-505",
     "maxclass": "newobj",
     "patching_rect": [
      1204,
      1040,
      68,
      22
     ],
     "text": "prepend /preset/fader5",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-506",
     "maxclass": "newobj",
     "patching_rect": [
      1204,
      1066,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-507",
     "maxclass": "comment",
     "patching_rect": [
      1280,
      860,
      68,
      34
     ],
     "text": "fader6 \u2192 green",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-508",
     "maxclass": "slider",
     "patching_rect": [
      1280,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-509",
     "maxclass": "flonum",
     "patching_rect": [
      1280,
      1012,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-510",
     "maxclass": "newobj",
     "patching_rect": [
      1280,
      1040,
      68,
      22
     ],
     "text": "prepend /preset/fader6",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-511",
     "maxclass": "newobj",
     "patching_rect": [
      1280,
      1066,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-512",
     "maxclass": "comment",
     "patching_rect": [
      1356,
      860,
      68,
      34
     ],
     "text": "fader7 \u2192 blue",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-513",
     "maxclass": "slider",
     "patching_rect": [
      1356,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-514",
     "maxclass": "flonum",
     "patching_rect": [
      1356,
      1012,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-515",
     "maxclass": "newobj",
     "patching_rect": [
      1356,
      1040,
      68,
      22
     ],
     "text": "prepend /preset/fader7",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-516",
     "maxclass": "newobj",
     "patching_rect": [
      1356,
      1066,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-517",
     "maxclass": "comment",
     "patching_rect": [
      1432,
      860,
      68,
      34
     ],
     "text": "fader8 \u2192 change",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-518",
     "maxclass": "slider",
     "patching_rect": [
      1432,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-519",
     "maxclass": "flonum",
     "patching_rect": [
      1432,
      1012,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-520",
     "maxclass": "newobj",
     "patching_rect": [
      1432,
      1040,
      68,
      22
     ],
     "text": "prepend /preset/fader8",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-521",
     "maxclass": "newobj",
     "patching_rect": [
      1432,
      1066,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-522",
     "maxclass": "comment",
     "patching_rect": [
      1508,
      860,
      68,
      34
     ],
     "text": "joy1x \u2192 xoff",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-523",
     "maxclass": "slider",
     "patching_rect": [
      1508,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-524",
     "maxclass": "flonum",
     "patching_rect": [
      1508,
      1012,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-525",
     "maxclass": "newobj",
     "patching_rect": [
      1508,
      1040,
      68,
      22
     ],
     "text": "prepend /preset/joy1x",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-526",
     "maxclass": "newobj",
     "patching_rect": [
      1508,
      1066,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-527",
     "maxclass": "comment",
     "patching_rect": [
      1584,
      860,
      68,
      34
     ],
     "text": "joy1y \u2192 yoff",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-528",
     "maxclass": "slider",
     "patching_rect": [
      1584,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-529",
     "maxclass": "flonum",
     "patching_rect": [
      1584,
      1012,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-530",
     "maxclass": "newobj",
     "patching_rect": [
      1584,
      1040,
      68,
      22
     ],
     "text": "prepend /preset/joy1y",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-531",
     "maxclass": "newobj",
     "patching_rect": [
      1584,
      1066,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-532",
     "maxclass": "comment",
     "patching_rect": [
      1660,
      860,
      68,
      34
     ],
     "text": "joy2x \u2192 xshift",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-533",
     "maxclass": "slider",
     "patching_rect": [
      1660,
      896,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-534",
     "maxclass": "flonum",
     "patching_rect": [
      1660,
      1012,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-535",
     "maxclass": "newobj",
     "patching_rect": [
      1660,
      1040,
      68,
      22
     ],
     "text": "prepend /preset/joy2x",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-536",
     "maxclass": "newobj",
     "patching_rect": [
      1660,
      1066,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-537",
     "maxclass": "comment",
     "patching_rect": [
      900,
      1100,
      68,
      34
     ],
     "text": "joy2y \u2192 yshift",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-538",
     "maxclass": "slider",
     "patching_rect": [
      900,
      1136,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-539",
     "maxclass": "flonum",
     "patching_rect": [
      900,
      1252,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-540",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      1280,
      68,
      22
     ],
     "text": "prepend /preset/joy2y",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-541",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      1306,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-542",
     "maxclass": "comment",
     "patching_rect": [
      900,
      1340,
      600,
      20
     ],
     "text": "Encoders take steps (+1 / \u22121). Buttons and switches: click = press.",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-543",
     "maxclass": "message",
     "patching_rect": [
      900,
      1364,
      74,
      22
     ],
     "text": "/preset/enc1 1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-544",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      1390,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-545",
     "maxclass": "message",
     "patching_rect": [
      978,
      1364,
      78,
      22
     ],
     "text": "/preset/enc1 -1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-546",
     "maxclass": "newobj",
     "patching_rect": [
      978,
      1390,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-547",
     "maxclass": "message",
     "patching_rect": [
      1060,
      1364,
      74,
      22
     ],
     "text": "/preset/enc2 1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-548",
     "maxclass": "newobj",
     "patching_rect": [
      1060,
      1390,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-549",
     "maxclass": "message",
     "patching_rect": [
      1138,
      1364,
      78,
      22
     ],
     "text": "/preset/enc2 -1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-550",
     "maxclass": "newobj",
     "patching_rect": [
      1138,
      1390,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-551",
     "maxclass": "message",
     "patching_rect": [
      1220,
      1364,
      74,
      22
     ],
     "text": "/preset/enc4 1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-552",
     "maxclass": "newobj",
     "patching_rect": [
      1220,
      1390,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-553",
     "maxclass": "message",
     "patching_rect": [
      1298,
      1364,
      78,
      22
     ],
     "text": "/preset/enc4 -1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-554",
     "maxclass": "newobj",
     "patching_rect": [
      1298,
      1390,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-555",
     "maxclass": "message",
     "patching_rect": [
      1380,
      1364,
      150,
      22
     ],
     "text": "/preset/enc1_push",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-556",
     "maxclass": "newobj",
     "patching_rect": [
      1380,
      1390,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-557",
     "maxclass": "message",
     "patching_rect": [
      1540,
      1364,
      150,
      22
     ],
     "text": "/preset/enc3_push",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-558",
     "maxclass": "newobj",
     "patching_rect": [
      1540,
      1390,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-559",
     "maxclass": "message",
     "patching_rect": [
      900,
      1420,
      150,
      22
     ],
     "text": "/preset/enc4_push",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-560",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      1446,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-561",
     "maxclass": "message",
     "patching_rect": [
      1060,
      1420,
      150,
      22
     ],
     "text": "/preset/green1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-562",
     "maxclass": "newobj",
     "patching_rect": [
      1060,
      1446,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-563",
     "maxclass": "message",
     "patching_rect": [
      1220,
      1420,
      150,
      22
     ],
     "text": "/preset/blue1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-564",
     "maxclass": "newobj",
     "patching_rect": [
      1220,
      1446,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-565",
     "maxclass": "message",
     "patching_rect": [
      1380,
      1420,
      150,
      22
     ],
     "text": "/preset/green2",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-566",
     "maxclass": "newobj",
     "patching_rect": [
      1380,
      1446,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-567",
     "maxclass": "message",
     "patching_rect": [
      1540,
      1420,
      150,
      22
     ],
     "text": "/preset/blue2",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-568",
     "maxclass": "newobj",
     "patching_rect": [
      1540,
      1446,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-569",
     "maxclass": "message",
     "patching_rect": [
      900,
      1476,
      150,
      22
     ],
     "text": "/preset/green3",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-570",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      1502,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-571",
     "maxclass": "message",
     "patching_rect": [
      1060,
      1476,
      150,
      22
     ],
     "text": "/preset/blue3",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-572",
     "maxclass": "newobj",
     "patching_rect": [
      1060,
      1502,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-573",
     "maxclass": "message",
     "patching_rect": [
      1220,
      1476,
      150,
      22
     ],
     "text": "/preset/green4",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-574",
     "maxclass": "newobj",
     "patching_rect": [
      1220,
      1502,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-575",
     "maxclass": "message",
     "patching_rect": [
      1380,
      1476,
      150,
      22
     ],
     "text": "/preset/blue4",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-576",
     "maxclass": "newobj",
     "patching_rect": [
      1380,
      1502,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-577",
     "maxclass": "message",
     "patching_rect": [
      1540,
      1476,
      150,
      22
     ],
     "text": "/preset/green8",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-578",
     "maxclass": "newobj",
     "patching_rect": [
      1540,
      1502,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-579",
     "maxclass": "message",
     "patching_rect": [
      900,
      1532,
      150,
      22
     ],
     "text": "/preset/fx1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-580",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      1558,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-581",
     "maxclass": "message",
     "patching_rect": [
      1060,
      1532,
      150,
      22
     ],
     "text": "/preset/fx2",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-582",
     "maxclass": "newobj",
     "patching_rect": [
      1060,
      1558,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-583",
     "maxclass": "comment",
     "patching_rect": [
      900,
      1608,
      820,
      24
     ],
     "text": "C \u00b7 /patch \u00b7 /osd \u00b7 /variable",
     "numinlets": 1,
     "numoutlets": 0,
     "fontsize": 16.0,
     "fontface": 1
    }
   },
   {
    "box": {
     "id": "obj-584",
     "maxclass": "comment",
     "patching_rect": [
      900,
      1634,
      300,
      20
     ],
     "text": "/patch n \u2192 play Library entry n (0 = first)",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-585",
     "maxclass": "slider",
     "patching_rect": [
      900,
      1658,
      240,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 123.0
    }
   },
   {
    "box": {
     "id": "obj-586",
     "maxclass": "number",
     "patching_rect": [
      1146,
      1658,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0
    }
   },
   {
    "box": {
     "id": "obj-587",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      1686,
      90,
      22
     ],
     "text": "prepend /patch",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-588",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      1712,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-589",
     "maxclass": "comment",
     "patching_rect": [
      1220,
      1634,
      300,
      20
     ],
     "text": "/osd text \u2192 on the output (type, Return)",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-590",
     "maxclass": "textedit",
     "patching_rect": [
      1220,
      1658,
      260,
      24
     ],
     "numinlets": 1,
     "numoutlets": 4,
     "outlettype": [
      "",
      "int",
      "",
      ""
     ],
     "parameter_enable": 0,
     "lines": 1,
     "keymode": 1
    }
   },
   {
    "box": {
     "id": "obj-591",
     "maxclass": "newobj",
     "patching_rect": [
      1220,
      1688,
      60,
      22
     ],
     "text": "tosymbol",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-592",
     "maxclass": "newobj",
     "patching_rect": [
      1220,
      1714,
      90,
      22
     ],
     "text": "prepend /osd",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-593",
     "maxclass": "newobj",
     "patching_rect": [
      1220,
      1740,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-594",
     "maxclass": "comment",
     "patching_rect": [
      900,
      1778,
      820,
      20
     ],
     "text": "/variable 1\u20134 \u2192 osc1\u2013osc4: only presets whose code reads them (tools/max/OSC test.fnp)",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-595",
     "maxclass": "comment",
     "patching_rect": [
      900,
      1802,
      82,
      34
     ],
     "text": "osc1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-596",
     "maxclass": "slider",
     "patching_rect": [
      900,
      1838,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-597",
     "maxclass": "flonum",
     "patching_rect": [
      900,
      1954,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-598",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      1982,
      82,
      22
     ],
     "text": "prepend /variable 1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-599",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      2008,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-600",
     "maxclass": "comment",
     "patching_rect": [
      990,
      1802,
      82,
      34
     ],
     "text": "osc2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-601",
     "maxclass": "slider",
     "patching_rect": [
      990,
      1838,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-602",
     "maxclass": "flonum",
     "patching_rect": [
      990,
      1954,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-603",
     "maxclass": "newobj",
     "patching_rect": [
      990,
      1982,
      82,
      22
     ],
     "text": "prepend /variable 2",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-604",
     "maxclass": "newobj",
     "patching_rect": [
      990,
      2008,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-605",
     "maxclass": "comment",
     "patching_rect": [
      1080,
      1802,
      82,
      34
     ],
     "text": "osc3",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-606",
     "maxclass": "slider",
     "patching_rect": [
      1080,
      1838,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-607",
     "maxclass": "flonum",
     "patching_rect": [
      1080,
      1954,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-608",
     "maxclass": "newobj",
     "patching_rect": [
      1080,
      1982,
      82,
      22
     ],
     "text": "prepend /variable 3",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-609",
     "maxclass": "newobj",
     "patching_rect": [
      1080,
      2008,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-610",
     "maxclass": "comment",
     "patching_rect": [
      1170,
      1802,
      82,
      34
     ],
     "text": "osc4",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-611",
     "maxclass": "slider",
     "patching_rect": [
      1170,
      1838,
      22,
      110
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "floatoutput": 1,
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-612",
     "maxclass": "flonum",
     "patching_rect": [
      1170,
      1954,
      56,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-613",
     "maxclass": "newobj",
     "patching_rect": [
      1170,
      1982,
      82,
      22
     ],
     "text": "prepend /variable 4",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-614",
     "maxclass": "newobj",
     "patching_rect": [
      1170,
      2008,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-615",
     "maxclass": "comment",
     "patching_rect": [
      20,
      2340,
      840,
      24
     ],
     "text": "E \u00b7 Preset parameters: MIDI channel 16, CC = parameter number (every preset)",
     "numinlets": 1,
     "numoutlets": 0,
     "fontsize": 16.0,
     "fontface": 1
    }
   },
   {
    "box": {
     "id": "obj-616",
     "maxclass": "comment",
     "patching_rect": [
      20,
      2366,
      840,
      20
     ],
     "text": "Each slider sends one parameter. Range and type from docs/CONTROLS.md. The Control tab section 4 shows them live.",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-617",
     "maxclass": "comment",
     "patching_rect": [
      20,
      2392,
      166,
      20
     ],
     "text": "1 sx \u00b7 0.8 \u2026 1.2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-618",
     "maxclass": "slider",
     "patching_rect": [
      20,
      2414,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-619",
     "maxclass": "number",
     "patching_rect": [
      136,
      2414,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-620",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      2436,
      86,
      20
     ],
     "text": "ctlout 1 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-621",
     "maxclass": "newobj",
     "patching_rect": [
      112,
      2436,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-622",
     "maxclass": "comment",
     "patching_rect": [
      190,
      2392,
      166,
      20
     ],
     "text": "2 sy \u00b7 0.8 \u2026 1.2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-623",
     "maxclass": "slider",
     "patching_rect": [
      190,
      2414,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-624",
     "maxclass": "number",
     "patching_rect": [
      306,
      2414,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-625",
     "maxclass": "newobj",
     "patching_rect": [
      190,
      2436,
      86,
      20
     ],
     "text": "ctlout 2 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-626",
     "maxclass": "newobj",
     "patching_rect": [
      282,
      2436,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-627",
     "maxclass": "comment",
     "patching_rect": [
      360,
      2392,
      166,
      20
     ],
     "text": "3 cx \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-628",
     "maxclass": "slider",
     "patching_rect": [
      360,
      2414,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-629",
     "maxclass": "number",
     "patching_rect": [
      476,
      2414,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-630",
     "maxclass": "newobj",
     "patching_rect": [
      360,
      2436,
      86,
      20
     ],
     "text": "ctlout 3 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-631",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      2436,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-632",
     "maxclass": "comment",
     "patching_rect": [
      530,
      2392,
      166,
      20
     ],
     "text": "4 cy \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-633",
     "maxclass": "slider",
     "patching_rect": [
      530,
      2414,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-634",
     "maxclass": "number",
     "patching_rect": [
      646,
      2414,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-635",
     "maxclass": "newobj",
     "patching_rect": [
      530,
      2436,
      86,
      20
     ],
     "text": "ctlout 4 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-636",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      2436,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-637",
     "maxclass": "comment",
     "patching_rect": [
      700,
      2392,
      166,
      20
     ],
     "text": "5 rot \u00b7 -0.2 \u2026 0.2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-638",
     "maxclass": "slider",
     "patching_rect": [
      700,
      2414,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-639",
     "maxclass": "number",
     "patching_rect": [
      816,
      2414,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-640",
     "maxclass": "newobj",
     "patching_rect": [
      700,
      2436,
      86,
      20
     ],
     "text": "ctlout 5 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-641",
     "maxclass": "newobj",
     "patching_rect": [
      792,
      2436,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-642",
     "maxclass": "comment",
     "patching_rect": [
      20,
      2470,
      166,
      20
     ],
     "text": "6 dx \u00b7 -0.05 \u2026 0.05",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-643",
     "maxclass": "slider",
     "patching_rect": [
      20,
      2492,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-644",
     "maxclass": "number",
     "patching_rect": [
      136,
      2492,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-645",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      2514,
      86,
      20
     ],
     "text": "ctlout 6 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-646",
     "maxclass": "newobj",
     "patching_rect": [
      112,
      2514,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-647",
     "maxclass": "comment",
     "patching_rect": [
      190,
      2470,
      166,
      20
     ],
     "text": "7 dy \u00b7 -0.05 \u2026 0.05",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-648",
     "maxclass": "slider",
     "patching_rect": [
      190,
      2492,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-649",
     "maxclass": "number",
     "patching_rect": [
      306,
      2492,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-650",
     "maxclass": "newobj",
     "patching_rect": [
      190,
      2514,
      86,
      20
     ],
     "text": "ctlout 7 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-651",
     "maxclass": "newobj",
     "patching_rect": [
      282,
      2514,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-652",
     "maxclass": "comment",
     "patching_rect": [
      360,
      2470,
      166,
      20
     ],
     "text": "8 zoom \u00b7 0.8 \u2026 1.2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-653",
     "maxclass": "slider",
     "patching_rect": [
      360,
      2492,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-654",
     "maxclass": "number",
     "patching_rect": [
      476,
      2492,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-655",
     "maxclass": "newobj",
     "patching_rect": [
      360,
      2514,
      86,
      20
     ],
     "text": "ctlout 8 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-656",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      2514,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-657",
     "maxclass": "comment",
     "patching_rect": [
      530,
      2470,
      166,
      20
     ],
     "text": "9 decay \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-658",
     "maxclass": "slider",
     "patching_rect": [
      530,
      2492,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-659",
     "maxclass": "number",
     "patching_rect": [
      646,
      2492,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-660",
     "maxclass": "newobj",
     "patching_rect": [
      530,
      2514,
      86,
      20
     ],
     "text": "ctlout 9 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-661",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      2514,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-662",
     "maxclass": "comment",
     "patching_rect": [
      700,
      2470,
      166,
      20
     ],
     "text": "10 wave_mode \u00b7 0 \u2026 7, 8 steps",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-663",
     "maxclass": "slider",
     "patching_rect": [
      700,
      2492,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 8.0
    }
   },
   {
    "box": {
     "id": "obj-664",
     "maxclass": "number",
     "patching_rect": [
      816,
      2492,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-665",
     "maxclass": "newobj",
     "patching_rect": [
      700,
      2514,
      86,
      20
     ],
     "text": "ctlout 10 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-666",
     "maxclass": "newobj",
     "patching_rect": [
      792,
      2514,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-667",
     "maxclass": "newobj",
     "patching_rect": [
      816,
      2514,
      1,
      1
     ],
     "text": "expr int($i1 * 127. / 7 + 0.5)",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-668",
     "maxclass": "comment",
     "patching_rect": [
      20,
      2548,
      166,
      20
     ],
     "text": "11 wave_scale \u00b7 0 \u2026 10",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-669",
     "maxclass": "slider",
     "patching_rect": [
      20,
      2570,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-670",
     "maxclass": "number",
     "patching_rect": [
      136,
      2570,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-671",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      2592,
      86,
      20
     ],
     "text": "ctlout 11 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-672",
     "maxclass": "newobj",
     "patching_rect": [
      112,
      2592,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-673",
     "maxclass": "comment",
     "patching_rect": [
      190,
      2548,
      166,
      20
     ],
     "text": "12 wave_additive \u00b7 on/off",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-674",
     "maxclass": "slider",
     "patching_rect": [
      190,
      2570,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 2.0
    }
   },
   {
    "box": {
     "id": "obj-675",
     "maxclass": "number",
     "patching_rect": [
      306,
      2570,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-676",
     "maxclass": "newobj",
     "patching_rect": [
      190,
      2592,
      86,
      20
     ],
     "text": "ctlout 12 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-677",
     "maxclass": "newobj",
     "patching_rect": [
      282,
      2592,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-678",
     "maxclass": "newobj",
     "patching_rect": [
      306,
      2592,
      1,
      1
     ],
     "text": "expr int($i1 * 127. / 1 + 0.5)",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-679",
     "maxclass": "comment",
     "patching_rect": [
      360,
      2548,
      166,
      20
     ],
     "text": "13 wave_usedots \u00b7 on/off",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-680",
     "maxclass": "slider",
     "patching_rect": [
      360,
      2570,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 2.0
    }
   },
   {
    "box": {
     "id": "obj-681",
     "maxclass": "number",
     "patching_rect": [
      476,
      2570,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-682",
     "maxclass": "newobj",
     "patching_rect": [
      360,
      2592,
      86,
      20
     ],
     "text": "ctlout 13 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-683",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      2592,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-684",
     "maxclass": "newobj",
     "patching_rect": [
      476,
      2592,
      1,
      1
     ],
     "text": "expr int($i1 * 127. / 1 + 0.5)",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-685",
     "maxclass": "comment",
     "patching_rect": [
      530,
      2548,
      166,
      20
     ],
     "text": "14 wave_brighten \u00b7 on/off",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-686",
     "maxclass": "slider",
     "patching_rect": [
      530,
      2570,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 2.0
    }
   },
   {
    "box": {
     "id": "obj-687",
     "maxclass": "number",
     "patching_rect": [
      646,
      2570,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-688",
     "maxclass": "newobj",
     "patching_rect": [
      530,
      2592,
      86,
      20
     ],
     "text": "ctlout 14 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-689",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      2592,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-690",
     "maxclass": "newobj",
     "patching_rect": [
      646,
      2592,
      1,
      1
     ],
     "text": "expr int($i1 * 127. / 1 + 0.5)",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-691",
     "maxclass": "comment",
     "patching_rect": [
      700,
      2548,
      166,
      20
     ],
     "text": "15 wave_thick \u00b7 on/off",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-692",
     "maxclass": "slider",
     "patching_rect": [
      700,
      2570,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 2.0
    }
   },
   {
    "box": {
     "id": "obj-693",
     "maxclass": "number",
     "patching_rect": [
      816,
      2570,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-694",
     "maxclass": "newobj",
     "patching_rect": [
      700,
      2592,
      86,
      20
     ],
     "text": "ctlout 15 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-695",
     "maxclass": "newobj",
     "patching_rect": [
      792,
      2592,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-696",
     "maxclass": "newobj",
     "patching_rect": [
      816,
      2592,
      1,
      1
     ],
     "text": "expr int($i1 * 127. / 1 + 0.5)",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-697",
     "maxclass": "comment",
     "patching_rect": [
      20,
      2626,
      166,
      20
     ],
     "text": "16 wave_x \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-698",
     "maxclass": "slider",
     "patching_rect": [
      20,
      2648,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-699",
     "maxclass": "number",
     "patching_rect": [
      136,
      2648,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-700",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      2670,
      86,
      20
     ],
     "text": "ctlout 16 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-701",
     "maxclass": "newobj",
     "patching_rect": [
      112,
      2670,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-702",
     "maxclass": "comment",
     "patching_rect": [
      190,
      2626,
      166,
      20
     ],
     "text": "17 wave_y \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-703",
     "maxclass": "slider",
     "patching_rect": [
      190,
      2648,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-704",
     "maxclass": "number",
     "patching_rect": [
      306,
      2648,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-705",
     "maxclass": "newobj",
     "patching_rect": [
      190,
      2670,
      86,
      20
     ],
     "text": "ctlout 17 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-706",
     "maxclass": "newobj",
     "patching_rect": [
      282,
      2670,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-707",
     "maxclass": "comment",
     "patching_rect": [
      360,
      2626,
      166,
      20
     ],
     "text": "18 wave_r \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-708",
     "maxclass": "slider",
     "patching_rect": [
      360,
      2648,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-709",
     "maxclass": "number",
     "patching_rect": [
      476,
      2648,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-710",
     "maxclass": "newobj",
     "patching_rect": [
      360,
      2670,
      86,
      20
     ],
     "text": "ctlout 18 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-711",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      2670,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-712",
     "maxclass": "comment",
     "patching_rect": [
      530,
      2626,
      166,
      20
     ],
     "text": "19 wave_g \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-713",
     "maxclass": "slider",
     "patching_rect": [
      530,
      2648,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-714",
     "maxclass": "number",
     "patching_rect": [
      646,
      2648,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-715",
     "maxclass": "newobj",
     "patching_rect": [
      530,
      2670,
      86,
      20
     ],
     "text": "ctlout 19 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-716",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      2670,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-717",
     "maxclass": "comment",
     "patching_rect": [
      700,
      2626,
      166,
      20
     ],
     "text": "20 wave_b \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-718",
     "maxclass": "slider",
     "patching_rect": [
      700,
      2648,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-719",
     "maxclass": "number",
     "patching_rect": [
      816,
      2648,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-720",
     "maxclass": "newobj",
     "patching_rect": [
      700,
      2670,
      86,
      20
     ],
     "text": "ctlout 20 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-721",
     "maxclass": "newobj",
     "patching_rect": [
      792,
      2670,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-722",
     "maxclass": "comment",
     "patching_rect": [
      20,
      2704,
      166,
      20
     ],
     "text": "21 wave_a \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-723",
     "maxclass": "slider",
     "patching_rect": [
      20,
      2726,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-724",
     "maxclass": "number",
     "patching_rect": [
      136,
      2726,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-725",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      2748,
      86,
      20
     ],
     "text": "ctlout 21 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-726",
     "maxclass": "newobj",
     "patching_rect": [
      112,
      2748,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-727",
     "maxclass": "comment",
     "patching_rect": [
      190,
      2704,
      166,
      20
     ],
     "text": "22 ob_size \u00b7 0 \u2026 0.2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-728",
     "maxclass": "slider",
     "patching_rect": [
      190,
      2726,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-729",
     "maxclass": "number",
     "patching_rect": [
      306,
      2726,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-730",
     "maxclass": "newobj",
     "patching_rect": [
      190,
      2748,
      86,
      20
     ],
     "text": "ctlout 22 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-731",
     "maxclass": "newobj",
     "patching_rect": [
      282,
      2748,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-732",
     "maxclass": "comment",
     "patching_rect": [
      360,
      2704,
      166,
      20
     ],
     "text": "23 ob_r \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-733",
     "maxclass": "slider",
     "patching_rect": [
      360,
      2726,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-734",
     "maxclass": "number",
     "patching_rect": [
      476,
      2726,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-735",
     "maxclass": "newobj",
     "patching_rect": [
      360,
      2748,
      86,
      20
     ],
     "text": "ctlout 23 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-736",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      2748,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-737",
     "maxclass": "comment",
     "patching_rect": [
      530,
      2704,
      166,
      20
     ],
     "text": "24 ob_g \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-738",
     "maxclass": "slider",
     "patching_rect": [
      530,
      2726,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-739",
     "maxclass": "number",
     "patching_rect": [
      646,
      2726,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-740",
     "maxclass": "newobj",
     "patching_rect": [
      530,
      2748,
      86,
      20
     ],
     "text": "ctlout 24 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-741",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      2748,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-742",
     "maxclass": "comment",
     "patching_rect": [
      700,
      2704,
      166,
      20
     ],
     "text": "25 ob_b \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-743",
     "maxclass": "slider",
     "patching_rect": [
      700,
      2726,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-744",
     "maxclass": "number",
     "patching_rect": [
      816,
      2726,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-745",
     "maxclass": "newobj",
     "patching_rect": [
      700,
      2748,
      86,
      20
     ],
     "text": "ctlout 25 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-746",
     "maxclass": "newobj",
     "patching_rect": [
      792,
      2748,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-747",
     "maxclass": "comment",
     "patching_rect": [
      20,
      2782,
      166,
      20
     ],
     "text": "26 ob_a \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-748",
     "maxclass": "slider",
     "patching_rect": [
      20,
      2804,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-749",
     "maxclass": "number",
     "patching_rect": [
      136,
      2804,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-750",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      2826,
      86,
      20
     ],
     "text": "ctlout 26 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-751",
     "maxclass": "newobj",
     "patching_rect": [
      112,
      2826,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-752",
     "maxclass": "comment",
     "patching_rect": [
      190,
      2782,
      166,
      20
     ],
     "text": "27 ib_size \u00b7 0 \u2026 0.2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-753",
     "maxclass": "slider",
     "patching_rect": [
      190,
      2804,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-754",
     "maxclass": "number",
     "patching_rect": [
      306,
      2804,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-755",
     "maxclass": "newobj",
     "patching_rect": [
      190,
      2826,
      86,
      20
     ],
     "text": "ctlout 27 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-756",
     "maxclass": "newobj",
     "patching_rect": [
      282,
      2826,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-757",
     "maxclass": "comment",
     "patching_rect": [
      360,
      2782,
      166,
      20
     ],
     "text": "28 ib_r \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-758",
     "maxclass": "slider",
     "patching_rect": [
      360,
      2804,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-759",
     "maxclass": "number",
     "patching_rect": [
      476,
      2804,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-760",
     "maxclass": "newobj",
     "patching_rect": [
      360,
      2826,
      86,
      20
     ],
     "text": "ctlout 28 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-761",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      2826,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-762",
     "maxclass": "comment",
     "patching_rect": [
      530,
      2782,
      166,
      20
     ],
     "text": "29 ib_g \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-763",
     "maxclass": "slider",
     "patching_rect": [
      530,
      2804,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-764",
     "maxclass": "number",
     "patching_rect": [
      646,
      2804,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-765",
     "maxclass": "newobj",
     "patching_rect": [
      530,
      2826,
      86,
      20
     ],
     "text": "ctlout 29 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-766",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      2826,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-767",
     "maxclass": "comment",
     "patching_rect": [
      700,
      2782,
      166,
      20
     ],
     "text": "30 ib_b \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-768",
     "maxclass": "slider",
     "patching_rect": [
      700,
      2804,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-769",
     "maxclass": "number",
     "patching_rect": [
      816,
      2804,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-770",
     "maxclass": "newobj",
     "patching_rect": [
      700,
      2826,
      86,
      20
     ],
     "text": "ctlout 30 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-771",
     "maxclass": "newobj",
     "patching_rect": [
      792,
      2826,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-772",
     "maxclass": "comment",
     "patching_rect": [
      20,
      2860,
      166,
      20
     ],
     "text": "31 ib_a \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-773",
     "maxclass": "slider",
     "patching_rect": [
      20,
      2882,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-774",
     "maxclass": "number",
     "patching_rect": [
      136,
      2882,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-775",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      2904,
      86,
      20
     ],
     "text": "ctlout 31 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-776",
     "maxclass": "newobj",
     "patching_rect": [
      112,
      2904,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-777",
     "maxclass": "comment",
     "patching_rect": [
      190,
      2860,
      166,
      20
     ],
     "text": "32 nMotionVectorsX \u00b7 0 \u2026 64, 65 steps",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-778",
     "maxclass": "slider",
     "patching_rect": [
      190,
      2882,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 65.0
    }
   },
   {
    "box": {
     "id": "obj-779",
     "maxclass": "number",
     "patching_rect": [
      306,
      2882,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-780",
     "maxclass": "newobj",
     "patching_rect": [
      190,
      2904,
      86,
      20
     ],
     "text": "ctlout 32 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-781",
     "maxclass": "newobj",
     "patching_rect": [
      282,
      2904,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-782",
     "maxclass": "newobj",
     "patching_rect": [
      306,
      2904,
      1,
      1
     ],
     "text": "expr int($i1 * 127. / 64 + 0.5)",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-783",
     "maxclass": "comment",
     "patching_rect": [
      360,
      2860,
      166,
      20
     ],
     "text": "33 nMotionVectorsY \u00b7 0 \u2026 48, 49 steps",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-784",
     "maxclass": "slider",
     "patching_rect": [
      360,
      2882,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 49.0
    }
   },
   {
    "box": {
     "id": "obj-785",
     "maxclass": "number",
     "patching_rect": [
      476,
      2882,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-786",
     "maxclass": "newobj",
     "patching_rect": [
      360,
      2904,
      86,
      20
     ],
     "text": "ctlout 33 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-787",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      2904,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-788",
     "maxclass": "newobj",
     "patching_rect": [
      476,
      2904,
      1,
      1
     ],
     "text": "expr int($i1 * 127. / 48 + 0.5)",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-789",
     "maxclass": "comment",
     "patching_rect": [
      530,
      2860,
      166,
      20
     ],
     "text": "34 mv_dx \u00b7 -0.1 \u2026 0.1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-790",
     "maxclass": "slider",
     "patching_rect": [
      530,
      2882,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-791",
     "maxclass": "number",
     "patching_rect": [
      646,
      2882,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-792",
     "maxclass": "newobj",
     "patching_rect": [
      530,
      2904,
      86,
      20
     ],
     "text": "ctlout 34 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-793",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      2904,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-794",
     "maxclass": "comment",
     "patching_rect": [
      700,
      2860,
      166,
      20
     ],
     "text": "35 mv_dy \u00b7 -0.1 \u2026 0.1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-795",
     "maxclass": "slider",
     "patching_rect": [
      700,
      2882,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-796",
     "maxclass": "number",
     "patching_rect": [
      816,
      2882,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-797",
     "maxclass": "newobj",
     "patching_rect": [
      700,
      2904,
      86,
      20
     ],
     "text": "ctlout 35 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-798",
     "maxclass": "newobj",
     "patching_rect": [
      792,
      2904,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-799",
     "maxclass": "comment",
     "patching_rect": [
      20,
      2938,
      166,
      20
     ],
     "text": "36 mv_l \u00b7 0 \u2026 5",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-800",
     "maxclass": "slider",
     "patching_rect": [
      20,
      2960,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-801",
     "maxclass": "number",
     "patching_rect": [
      136,
      2960,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-802",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      2982,
      86,
      20
     ],
     "text": "ctlout 36 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-803",
     "maxclass": "newobj",
     "patching_rect": [
      112,
      2982,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-804",
     "maxclass": "comment",
     "patching_rect": [
      190,
      2938,
      166,
      20
     ],
     "text": "37 mv_r \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-805",
     "maxclass": "slider",
     "patching_rect": [
      190,
      2960,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-806",
     "maxclass": "number",
     "patching_rect": [
      306,
      2960,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-807",
     "maxclass": "newobj",
     "patching_rect": [
      190,
      2982,
      86,
      20
     ],
     "text": "ctlout 37 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-808",
     "maxclass": "newobj",
     "patching_rect": [
      282,
      2982,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-809",
     "maxclass": "comment",
     "patching_rect": [
      360,
      2938,
      166,
      20
     ],
     "text": "38 mv_g \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-810",
     "maxclass": "slider",
     "patching_rect": [
      360,
      2960,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-811",
     "maxclass": "number",
     "patching_rect": [
      476,
      2960,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-812",
     "maxclass": "newobj",
     "patching_rect": [
      360,
      2982,
      86,
      20
     ],
     "text": "ctlout 38 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-813",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      2982,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-814",
     "maxclass": "comment",
     "patching_rect": [
      530,
      2938,
      166,
      20
     ],
     "text": "39 mv_b \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-815",
     "maxclass": "slider",
     "patching_rect": [
      530,
      2960,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-816",
     "maxclass": "number",
     "patching_rect": [
      646,
      2960,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-817",
     "maxclass": "newobj",
     "patching_rect": [
      530,
      2982,
      86,
      20
     ],
     "text": "ctlout 39 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-818",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      2982,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-819",
     "maxclass": "comment",
     "patching_rect": [
      700,
      2938,
      166,
      20
     ],
     "text": "40 mv_a \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-820",
     "maxclass": "slider",
     "patching_rect": [
      700,
      2960,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-821",
     "maxclass": "number",
     "patching_rect": [
      816,
      2960,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-822",
     "maxclass": "newobj",
     "patching_rect": [
      700,
      2982,
      86,
      20
     ],
     "text": "ctlout 40 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-823",
     "maxclass": "newobj",
     "patching_rect": [
      792,
      2982,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-824",
     "maxclass": "comment",
     "patching_rect": [
      20,
      3016,
      166,
      20
     ],
     "text": "41 bTexWrap \u00b7 on/off",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-825",
     "maxclass": "slider",
     "patching_rect": [
      20,
      3038,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 2.0
    }
   },
   {
    "box": {
     "id": "obj-826",
     "maxclass": "number",
     "patching_rect": [
      136,
      3038,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-827",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      3060,
      86,
      20
     ],
     "text": "ctlout 41 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-828",
     "maxclass": "newobj",
     "patching_rect": [
      112,
      3060,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-829",
     "maxclass": "newobj",
     "patching_rect": [
      136,
      3060,
      1,
      1
     ],
     "text": "expr int($i1 * 127. / 1 + 0.5)",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-830",
     "maxclass": "comment",
     "patching_rect": [
      190,
      3016,
      166,
      20
     ],
     "text": "42 warp \u00b7 0 \u2026 3",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-831",
     "maxclass": "slider",
     "patching_rect": [
      190,
      3038,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-832",
     "maxclass": "number",
     "patching_rect": [
      306,
      3038,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-833",
     "maxclass": "newobj",
     "patching_rect": [
      190,
      3060,
      86,
      20
     ],
     "text": "ctlout 42 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-834",
     "maxclass": "newobj",
     "patching_rect": [
      282,
      3060,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-835",
     "maxclass": "comment",
     "patching_rect": [
      360,
      3016,
      166,
      20
     ],
     "text": "43 fWarpAnimSpeed \u00b7 0 \u2026 5",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-836",
     "maxclass": "slider",
     "patching_rect": [
      360,
      3038,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-837",
     "maxclass": "number",
     "patching_rect": [
      476,
      3038,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-838",
     "maxclass": "newobj",
     "patching_rect": [
      360,
      3060,
      86,
      20
     ],
     "text": "ctlout 43 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-839",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      3060,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-840",
     "maxclass": "comment",
     "patching_rect": [
      530,
      3016,
      166,
      20
     ],
     "text": "44 fWarpScale \u00b7 0.1 \u2026 5",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-841",
     "maxclass": "slider",
     "patching_rect": [
      530,
      3038,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-842",
     "maxclass": "number",
     "patching_rect": [
      646,
      3038,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-843",
     "maxclass": "newobj",
     "patching_rect": [
      530,
      3060,
      86,
      20
     ],
     "text": "ctlout 44 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-844",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      3060,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-845",
     "maxclass": "comment",
     "patching_rect": [
      700,
      3016,
      166,
      20
     ],
     "text": "45 q1 \u00b7 -2 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-846",
     "maxclass": "slider",
     "patching_rect": [
      700,
      3038,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-847",
     "maxclass": "number",
     "patching_rect": [
      816,
      3038,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-848",
     "maxclass": "newobj",
     "patching_rect": [
      700,
      3060,
      86,
      20
     ],
     "text": "ctlout 45 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-849",
     "maxclass": "newobj",
     "patching_rect": [
      792,
      3060,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-850",
     "maxclass": "comment",
     "patching_rect": [
      20,
      3094,
      166,
      20
     ],
     "text": "46 q2 \u00b7 -2 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-851",
     "maxclass": "slider",
     "patching_rect": [
      20,
      3116,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-852",
     "maxclass": "number",
     "patching_rect": [
      136,
      3116,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-853",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      3138,
      86,
      20
     ],
     "text": "ctlout 46 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-854",
     "maxclass": "newobj",
     "patching_rect": [
      112,
      3138,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-855",
     "maxclass": "comment",
     "patching_rect": [
      190,
      3094,
      166,
      20
     ],
     "text": "47 q3 \u00b7 -2 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-856",
     "maxclass": "slider",
     "patching_rect": [
      190,
      3116,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-857",
     "maxclass": "number",
     "patching_rect": [
      306,
      3116,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-858",
     "maxclass": "newobj",
     "patching_rect": [
      190,
      3138,
      86,
      20
     ],
     "text": "ctlout 47 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-859",
     "maxclass": "newobj",
     "patching_rect": [
      282,
      3138,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-860",
     "maxclass": "comment",
     "patching_rect": [
      360,
      3094,
      166,
      20
     ],
     "text": "48 q4 \u00b7 -2 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-861",
     "maxclass": "slider",
     "patching_rect": [
      360,
      3116,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-862",
     "maxclass": "number",
     "patching_rect": [
      476,
      3116,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-863",
     "maxclass": "newobj",
     "patching_rect": [
      360,
      3138,
      86,
      20
     ],
     "text": "ctlout 48 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-864",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      3138,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-865",
     "maxclass": "comment",
     "patching_rect": [
      530,
      3094,
      166,
      20
     ],
     "text": "49 q5 \u00b7 -2 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-866",
     "maxclass": "slider",
     "patching_rect": [
      530,
      3116,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-867",
     "maxclass": "number",
     "patching_rect": [
      646,
      3116,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-868",
     "maxclass": "newobj",
     "patching_rect": [
      530,
      3138,
      86,
      20
     ],
     "text": "ctlout 49 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-869",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      3138,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-870",
     "maxclass": "comment",
     "patching_rect": [
      700,
      3094,
      166,
      20
     ],
     "text": "50 q6 \u00b7 -2 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-871",
     "maxclass": "slider",
     "patching_rect": [
      700,
      3116,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-872",
     "maxclass": "number",
     "patching_rect": [
      816,
      3116,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-873",
     "maxclass": "newobj",
     "patching_rect": [
      700,
      3138,
      86,
      20
     ],
     "text": "ctlout 50 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-874",
     "maxclass": "newobj",
     "patching_rect": [
      792,
      3138,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-875",
     "maxclass": "comment",
     "patching_rect": [
      20,
      3172,
      166,
      20
     ],
     "text": "51 q7 \u00b7 -2 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-876",
     "maxclass": "slider",
     "patching_rect": [
      20,
      3194,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-877",
     "maxclass": "number",
     "patching_rect": [
      136,
      3194,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-878",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      3216,
      86,
      20
     ],
     "text": "ctlout 51 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-879",
     "maxclass": "newobj",
     "patching_rect": [
      112,
      3216,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-880",
     "maxclass": "comment",
     "patching_rect": [
      190,
      3172,
      166,
      20
     ],
     "text": "52 q8 \u00b7 -2 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-881",
     "maxclass": "slider",
     "patching_rect": [
      190,
      3194,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-882",
     "maxclass": "number",
     "patching_rect": [
      306,
      3194,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-883",
     "maxclass": "newobj",
     "patching_rect": [
      190,
      3216,
      86,
      20
     ],
     "text": "ctlout 52 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-884",
     "maxclass": "newobj",
     "patching_rect": [
      282,
      3216,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-885",
     "maxclass": "comment",
     "patching_rect": [
      360,
      3172,
      166,
      20
     ],
     "text": "53 fVideoEchoAlpha \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-886",
     "maxclass": "slider",
     "patching_rect": [
      360,
      3194,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-887",
     "maxclass": "number",
     "patching_rect": [
      476,
      3194,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-888",
     "maxclass": "newobj",
     "patching_rect": [
      360,
      3216,
      86,
      20
     ],
     "text": "ctlout 53 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-889",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      3216,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-890",
     "maxclass": "comment",
     "patching_rect": [
      530,
      3172,
      166,
      20
     ],
     "text": "54 fVideoEchoZoom \u00b7 0.5 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-891",
     "maxclass": "slider",
     "patching_rect": [
      530,
      3194,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-892",
     "maxclass": "number",
     "patching_rect": [
      646,
      3194,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-893",
     "maxclass": "newobj",
     "patching_rect": [
      530,
      3216,
      86,
      20
     ],
     "text": "ctlout 54 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-894",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      3216,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-895",
     "maxclass": "comment",
     "patching_rect": [
      700,
      3172,
      166,
      20
     ],
     "text": "55 nVideoEchoOrientation \u00b7 0 \u2026 3, 4 steps",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-896",
     "maxclass": "slider",
     "patching_rect": [
      700,
      3194,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 4.0
    }
   },
   {
    "box": {
     "id": "obj-897",
     "maxclass": "number",
     "patching_rect": [
      816,
      3194,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-898",
     "maxclass": "newobj",
     "patching_rect": [
      700,
      3216,
      86,
      20
     ],
     "text": "ctlout 55 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-899",
     "maxclass": "newobj",
     "patching_rect": [
      792,
      3216,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-900",
     "maxclass": "newobj",
     "patching_rect": [
      816,
      3216,
      1,
      1
     ],
     "text": "expr int($i1 * 127. / 3 + 0.5)",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-901",
     "maxclass": "comment",
     "patching_rect": [
      20,
      3250,
      166,
      20
     ],
     "text": "56 dmx1 \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-902",
     "maxclass": "slider",
     "patching_rect": [
      20,
      3272,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-903",
     "maxclass": "number",
     "patching_rect": [
      136,
      3272,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-904",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      3294,
      86,
      20
     ],
     "text": "ctlout 56 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-905",
     "maxclass": "newobj",
     "patching_rect": [
      112,
      3294,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-906",
     "maxclass": "comment",
     "patching_rect": [
      190,
      3250,
      166,
      20
     ],
     "text": "57 dmx2 \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-907",
     "maxclass": "slider",
     "patching_rect": [
      190,
      3272,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-908",
     "maxclass": "number",
     "patching_rect": [
      306,
      3272,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-909",
     "maxclass": "newobj",
     "patching_rect": [
      190,
      3294,
      86,
      20
     ],
     "text": "ctlout 57 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-910",
     "maxclass": "newobj",
     "patching_rect": [
      282,
      3294,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-911",
     "maxclass": "comment",
     "patching_rect": [
      360,
      3250,
      166,
      20
     ],
     "text": "58 dmx3 \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-912",
     "maxclass": "slider",
     "patching_rect": [
      360,
      3272,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-913",
     "maxclass": "number",
     "patching_rect": [
      476,
      3272,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-914",
     "maxclass": "newobj",
     "patching_rect": [
      360,
      3294,
      86,
      20
     ],
     "text": "ctlout 58 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-915",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      3294,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-916",
     "maxclass": "comment",
     "patching_rect": [
      530,
      3250,
      166,
      20
     ],
     "text": "59 dmx4 \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-917",
     "maxclass": "slider",
     "patching_rect": [
      530,
      3272,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-918",
     "maxclass": "number",
     "patching_rect": [
      646,
      3272,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-919",
     "maxclass": "newobj",
     "patching_rect": [
      530,
      3294,
      86,
      20
     ],
     "text": "ctlout 59 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-920",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      3294,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-921",
     "maxclass": "comment",
     "patching_rect": [
      700,
      3250,
      166,
      20
     ],
     "text": "60 dmx5 \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-922",
     "maxclass": "slider",
     "patching_rect": [
      700,
      3272,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-923",
     "maxclass": "number",
     "patching_rect": [
      816,
      3272,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-924",
     "maxclass": "newobj",
     "patching_rect": [
      700,
      3294,
      86,
      20
     ],
     "text": "ctlout 60 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-925",
     "maxclass": "newobj",
     "patching_rect": [
      792,
      3294,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-926",
     "maxclass": "comment",
     "patching_rect": [
      20,
      3328,
      166,
      20
     ],
     "text": "61 dmx6 \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-927",
     "maxclass": "slider",
     "patching_rect": [
      20,
      3350,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-928",
     "maxclass": "number",
     "patching_rect": [
      136,
      3350,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-929",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      3372,
      86,
      20
     ],
     "text": "ctlout 61 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-930",
     "maxclass": "newobj",
     "patching_rect": [
      112,
      3372,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-931",
     "maxclass": "comment",
     "patching_rect": [
      190,
      3328,
      166,
      20
     ],
     "text": "62 dmx7 \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-932",
     "maxclass": "slider",
     "patching_rect": [
      190,
      3350,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-933",
     "maxclass": "number",
     "patching_rect": [
      306,
      3350,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-934",
     "maxclass": "newobj",
     "patching_rect": [
      190,
      3372,
      86,
      20
     ],
     "text": "ctlout 62 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-935",
     "maxclass": "newobj",
     "patching_rect": [
      282,
      3372,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-936",
     "maxclass": "comment",
     "patching_rect": [
      360,
      3328,
      166,
      20
     ],
     "text": "63 dmx8 \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-937",
     "maxclass": "slider",
     "patching_rect": [
      360,
      3350,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-938",
     "maxclass": "number",
     "patching_rect": [
      476,
      3350,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-939",
     "maxclass": "newobj",
     "patching_rect": [
      360,
      3372,
      86,
      20
     ],
     "text": "ctlout 63 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-940",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      3372,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-941",
     "maxclass": "comment",
     "patching_rect": [
      530,
      3328,
      166,
      20
     ],
     "text": "64 video_a \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-942",
     "maxclass": "slider",
     "patching_rect": [
      530,
      3350,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-943",
     "maxclass": "number",
     "patching_rect": [
      646,
      3350,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-944",
     "maxclass": "newobj",
     "patching_rect": [
      530,
      3372,
      86,
      20
     ],
     "text": "ctlout 64 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-945",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      3372,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-946",
     "maxclass": "comment",
     "patching_rect": [
      700,
      3328,
      166,
      20
     ],
     "text": "65 image1_a \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-947",
     "maxclass": "slider",
     "patching_rect": [
      700,
      3350,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-948",
     "maxclass": "number",
     "patching_rect": [
      816,
      3350,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-949",
     "maxclass": "newobj",
     "patching_rect": [
      700,
      3372,
      86,
      20
     ],
     "text": "ctlout 65 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-950",
     "maxclass": "newobj",
     "patching_rect": [
      792,
      3372,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-951",
     "maxclass": "comment",
     "patching_rect": [
      20,
      3406,
      166,
      20
     ],
     "text": "66 image1_x \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-952",
     "maxclass": "slider",
     "patching_rect": [
      20,
      3428,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-953",
     "maxclass": "number",
     "patching_rect": [
      136,
      3428,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-954",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      3450,
      86,
      20
     ],
     "text": "ctlout 66 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-955",
     "maxclass": "newobj",
     "patching_rect": [
      112,
      3450,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-956",
     "maxclass": "comment",
     "patching_rect": [
      190,
      3406,
      166,
      20
     ],
     "text": "67 image1_y \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-957",
     "maxclass": "slider",
     "patching_rect": [
      190,
      3428,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-958",
     "maxclass": "number",
     "patching_rect": [
      306,
      3428,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-959",
     "maxclass": "newobj",
     "patching_rect": [
      190,
      3450,
      86,
      20
     ],
     "text": "ctlout 67 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-960",
     "maxclass": "newobj",
     "patching_rect": [
      282,
      3450,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-961",
     "maxclass": "comment",
     "patching_rect": [
      360,
      3406,
      166,
      20
     ],
     "text": "68 image1_zoom \u00b7 0 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-962",
     "maxclass": "slider",
     "patching_rect": [
      360,
      3428,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-963",
     "maxclass": "number",
     "patching_rect": [
      476,
      3428,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-964",
     "maxclass": "newobj",
     "patching_rect": [
      360,
      3450,
      86,
      20
     ],
     "text": "ctlout 68 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-965",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      3450,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-966",
     "maxclass": "comment",
     "patching_rect": [
      530,
      3406,
      166,
      20
     ],
     "text": "69 image1_index \u00b7 0 \u2026 8, 9 steps",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-967",
     "maxclass": "slider",
     "patching_rect": [
      530,
      3428,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 9.0
    }
   },
   {
    "box": {
     "id": "obj-968",
     "maxclass": "number",
     "patching_rect": [
      646,
      3428,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-969",
     "maxclass": "newobj",
     "patching_rect": [
      530,
      3450,
      86,
      20
     ],
     "text": "ctlout 69 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-970",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      3450,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-971",
     "maxclass": "newobj",
     "patching_rect": [
      646,
      3450,
      1,
      1
     ],
     "text": "expr int($i1 * 127. / 8 + 0.5)",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-972",
     "maxclass": "comment",
     "patching_rect": [
      700,
      3406,
      166,
      20
     ],
     "text": "70 image2_a \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-973",
     "maxclass": "slider",
     "patching_rect": [
      700,
      3428,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-974",
     "maxclass": "number",
     "patching_rect": [
      816,
      3428,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-975",
     "maxclass": "newobj",
     "patching_rect": [
      700,
      3450,
      86,
      20
     ],
     "text": "ctlout 70 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-976",
     "maxclass": "newobj",
     "patching_rect": [
      792,
      3450,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-977",
     "maxclass": "comment",
     "patching_rect": [
      20,
      3484,
      166,
      20
     ],
     "text": "71 image2_x \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-978",
     "maxclass": "slider",
     "patching_rect": [
      20,
      3506,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-979",
     "maxclass": "number",
     "patching_rect": [
      136,
      3506,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-980",
     "maxclass": "newobj",
     "patching_rect": [
      20,
      3528,
      86,
      20
     ],
     "text": "ctlout 71 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-981",
     "maxclass": "newobj",
     "patching_rect": [
      112,
      3528,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-982",
     "maxclass": "comment",
     "patching_rect": [
      190,
      3484,
      166,
      20
     ],
     "text": "72 image2_y \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-983",
     "maxclass": "slider",
     "patching_rect": [
      190,
      3506,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-984",
     "maxclass": "number",
     "patching_rect": [
      306,
      3506,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-985",
     "maxclass": "newobj",
     "patching_rect": [
      190,
      3528,
      86,
      20
     ],
     "text": "ctlout 72 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-986",
     "maxclass": "newobj",
     "patching_rect": [
      282,
      3528,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-987",
     "maxclass": "comment",
     "patching_rect": [
      360,
      3484,
      166,
      20
     ],
     "text": "73 image2_zoom \u00b7 0 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-988",
     "maxclass": "slider",
     "patching_rect": [
      360,
      3506,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 128.0
    }
   },
   {
    "box": {
     "id": "obj-989",
     "maxclass": "number",
     "patching_rect": [
      476,
      3506,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-990",
     "maxclass": "newobj",
     "patching_rect": [
      360,
      3528,
      86,
      20
     ],
     "text": "ctlout 73 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-991",
     "maxclass": "newobj",
     "patching_rect": [
      452,
      3528,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-992",
     "maxclass": "comment",
     "patching_rect": [
      530,
      3484,
      166,
      20
     ],
     "text": "74 image2_index \u00b7 0 \u2026 8, 9 steps",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-993",
     "maxclass": "slider",
     "patching_rect": [
      530,
      3506,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 9.0
    }
   },
   {
    "box": {
     "id": "obj-994",
     "maxclass": "number",
     "patching_rect": [
      646,
      3506,
      46,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "minimum": 0,
     "maximum": 127
    }
   },
   {
    "box": {
     "id": "obj-995",
     "maxclass": "newobj",
     "patching_rect": [
      530,
      3528,
      86,
      20
     ],
     "text": "ctlout 74 16",
     "numinlets": 3,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-996",
     "maxclass": "newobj",
     "patching_rect": [
      622,
      3528,
      66,
      20
     ],
     "text": "r mm_port",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-997",
     "maxclass": "newobj",
     "patching_rect": [
      646,
      3528,
      1,
      1
     ],
     "text": "expr int($i1 * 127. / 8 + 0.5)",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-998",
     "maxclass": "comment",
     "patching_rect": [
      900,
      2078,
      840,
      24
     ],
     "text": "D \u00b7 Preset parameters: /param/<name> 0.0\u20131.0 (every preset)",
     "numinlets": 1,
     "numoutlets": 0,
     "fontsize": 16.0,
     "fontface": 1
    }
   },
   {
    "box": {
     "id": "obj-999",
     "maxclass": "message",
     "patching_rect": [
      900,
      2104,
      110,
      22
     ],
     "text": "/param/reset",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1000",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      2130,
      66,
      22
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1001",
     "maxclass": "comment",
     "patching_rect": [
      900,
      2162,
      166,
      20
     ],
     "text": "sx \u00b7 0.8 \u2026 1.2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1002",
     "maxclass": "slider",
     "patching_rect": [
      900,
      2184,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1003",
     "maxclass": "flonum",
     "patching_rect": [
      1016,
      2184,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1004",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      2206,
      110,
      20
     ],
     "text": "prepend /param/sx",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1005",
     "maxclass": "newobj",
     "patching_rect": [
      1014,
      2206,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1006",
     "maxclass": "comment",
     "patching_rect": [
      1070,
      2162,
      166,
      20
     ],
     "text": "sy \u00b7 0.8 \u2026 1.2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1007",
     "maxclass": "slider",
     "patching_rect": [
      1070,
      2184,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1008",
     "maxclass": "flonum",
     "patching_rect": [
      1186,
      2184,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1009",
     "maxclass": "newobj",
     "patching_rect": [
      1070,
      2206,
      110,
      20
     ],
     "text": "prepend /param/sy",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1010",
     "maxclass": "newobj",
     "patching_rect": [
      1184,
      2206,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1011",
     "maxclass": "comment",
     "patching_rect": [
      1240,
      2162,
      166,
      20
     ],
     "text": "cx \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1012",
     "maxclass": "slider",
     "patching_rect": [
      1240,
      2184,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1013",
     "maxclass": "flonum",
     "patching_rect": [
      1356,
      2184,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1014",
     "maxclass": "newobj",
     "patching_rect": [
      1240,
      2206,
      110,
      20
     ],
     "text": "prepend /param/cx",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1015",
     "maxclass": "newobj",
     "patching_rect": [
      1354,
      2206,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1016",
     "maxclass": "comment",
     "patching_rect": [
      1410,
      2162,
      166,
      20
     ],
     "text": "cy \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1017",
     "maxclass": "slider",
     "patching_rect": [
      1410,
      2184,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1018",
     "maxclass": "flonum",
     "patching_rect": [
      1526,
      2184,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1019",
     "maxclass": "newobj",
     "patching_rect": [
      1410,
      2206,
      110,
      20
     ],
     "text": "prepend /param/cy",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1020",
     "maxclass": "newobj",
     "patching_rect": [
      1524,
      2206,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1021",
     "maxclass": "comment",
     "patching_rect": [
      1580,
      2162,
      166,
      20
     ],
     "text": "rot \u00b7 -0.2 \u2026 0.2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1022",
     "maxclass": "slider",
     "patching_rect": [
      1580,
      2184,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1023",
     "maxclass": "flonum",
     "patching_rect": [
      1696,
      2184,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1024",
     "maxclass": "newobj",
     "patching_rect": [
      1580,
      2206,
      110,
      20
     ],
     "text": "prepend /param/rot",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1025",
     "maxclass": "newobj",
     "patching_rect": [
      1694,
      2206,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1026",
     "maxclass": "comment",
     "patching_rect": [
      900,
      2240,
      166,
      20
     ],
     "text": "dx \u00b7 -0.05 \u2026 0.05",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1027",
     "maxclass": "slider",
     "patching_rect": [
      900,
      2262,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1028",
     "maxclass": "flonum",
     "patching_rect": [
      1016,
      2262,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1029",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      2284,
      110,
      20
     ],
     "text": "prepend /param/dx",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1030",
     "maxclass": "newobj",
     "patching_rect": [
      1014,
      2284,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1031",
     "maxclass": "comment",
     "patching_rect": [
      1070,
      2240,
      166,
      20
     ],
     "text": "dy \u00b7 -0.05 \u2026 0.05",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1032",
     "maxclass": "slider",
     "patching_rect": [
      1070,
      2262,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1033",
     "maxclass": "flonum",
     "patching_rect": [
      1186,
      2262,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1034",
     "maxclass": "newobj",
     "patching_rect": [
      1070,
      2284,
      110,
      20
     ],
     "text": "prepend /param/dy",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1035",
     "maxclass": "newobj",
     "patching_rect": [
      1184,
      2284,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1036",
     "maxclass": "comment",
     "patching_rect": [
      1240,
      2240,
      166,
      20
     ],
     "text": "zoom \u00b7 0.8 \u2026 1.2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1037",
     "maxclass": "slider",
     "patching_rect": [
      1240,
      2262,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1038",
     "maxclass": "flonum",
     "patching_rect": [
      1356,
      2262,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1039",
     "maxclass": "newobj",
     "patching_rect": [
      1240,
      2284,
      110,
      20
     ],
     "text": "prepend /param/zoom",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1040",
     "maxclass": "newobj",
     "patching_rect": [
      1354,
      2284,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1041",
     "maxclass": "comment",
     "patching_rect": [
      1410,
      2240,
      166,
      20
     ],
     "text": "decay \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1042",
     "maxclass": "slider",
     "patching_rect": [
      1410,
      2262,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1043",
     "maxclass": "flonum",
     "patching_rect": [
      1526,
      2262,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1044",
     "maxclass": "newobj",
     "patching_rect": [
      1410,
      2284,
      110,
      20
     ],
     "text": "prepend /param/decay",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1045",
     "maxclass": "newobj",
     "patching_rect": [
      1524,
      2284,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1046",
     "maxclass": "comment",
     "patching_rect": [
      1580,
      2240,
      166,
      20
     ],
     "text": "wave_mode \u00b7 0 \u2026 7, 8 steps",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1047",
     "maxclass": "slider",
     "patching_rect": [
      1580,
      2262,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 8.0
    }
   },
   {
    "box": {
     "id": "obj-1048",
     "maxclass": "newobj",
     "patching_rect": [
      1696,
      2284,
      1,
      1
     ],
     "text": "expr $i1 / 7.",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-1049",
     "maxclass": "flonum",
     "patching_rect": [
      1696,
      2262,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1050",
     "maxclass": "newobj",
     "patching_rect": [
      1580,
      2284,
      110,
      20
     ],
     "text": "prepend /param/wave_mode",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1051",
     "maxclass": "newobj",
     "patching_rect": [
      1694,
      2284,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1052",
     "maxclass": "comment",
     "patching_rect": [
      900,
      2318,
      166,
      20
     ],
     "text": "wave_scale \u00b7 0 \u2026 10",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1053",
     "maxclass": "slider",
     "patching_rect": [
      900,
      2340,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1054",
     "maxclass": "flonum",
     "patching_rect": [
      1016,
      2340,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1055",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      2362,
      110,
      20
     ],
     "text": "prepend /param/wave_scale",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1056",
     "maxclass": "newobj",
     "patching_rect": [
      1014,
      2362,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1057",
     "maxclass": "comment",
     "patching_rect": [
      1070,
      2318,
      166,
      20
     ],
     "text": "wave_additive \u00b7 on/off",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1058",
     "maxclass": "slider",
     "patching_rect": [
      1070,
      2340,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 2.0
    }
   },
   {
    "box": {
     "id": "obj-1059",
     "maxclass": "newobj",
     "patching_rect": [
      1186,
      2362,
      1,
      1
     ],
     "text": "expr $i1 / 1.",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-1060",
     "maxclass": "flonum",
     "patching_rect": [
      1186,
      2340,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1061",
     "maxclass": "newobj",
     "patching_rect": [
      1070,
      2362,
      110,
      20
     ],
     "text": "prepend /param/wave_additive",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1062",
     "maxclass": "newobj",
     "patching_rect": [
      1184,
      2362,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1063",
     "maxclass": "comment",
     "patching_rect": [
      1240,
      2318,
      166,
      20
     ],
     "text": "wave_usedots \u00b7 on/off",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1064",
     "maxclass": "slider",
     "patching_rect": [
      1240,
      2340,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 2.0
    }
   },
   {
    "box": {
     "id": "obj-1065",
     "maxclass": "newobj",
     "patching_rect": [
      1356,
      2362,
      1,
      1
     ],
     "text": "expr $i1 / 1.",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-1066",
     "maxclass": "flonum",
     "patching_rect": [
      1356,
      2340,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1067",
     "maxclass": "newobj",
     "patching_rect": [
      1240,
      2362,
      110,
      20
     ],
     "text": "prepend /param/wave_usedots",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1068",
     "maxclass": "newobj",
     "patching_rect": [
      1354,
      2362,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1069",
     "maxclass": "comment",
     "patching_rect": [
      1410,
      2318,
      166,
      20
     ],
     "text": "wave_brighten \u00b7 on/off",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1070",
     "maxclass": "slider",
     "patching_rect": [
      1410,
      2340,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 2.0
    }
   },
   {
    "box": {
     "id": "obj-1071",
     "maxclass": "newobj",
     "patching_rect": [
      1526,
      2362,
      1,
      1
     ],
     "text": "expr $i1 / 1.",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-1072",
     "maxclass": "flonum",
     "patching_rect": [
      1526,
      2340,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1073",
     "maxclass": "newobj",
     "patching_rect": [
      1410,
      2362,
      110,
      20
     ],
     "text": "prepend /param/wave_brighten",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1074",
     "maxclass": "newobj",
     "patching_rect": [
      1524,
      2362,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1075",
     "maxclass": "comment",
     "patching_rect": [
      1580,
      2318,
      166,
      20
     ],
     "text": "wave_thick \u00b7 on/off",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1076",
     "maxclass": "slider",
     "patching_rect": [
      1580,
      2340,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 2.0
    }
   },
   {
    "box": {
     "id": "obj-1077",
     "maxclass": "newobj",
     "patching_rect": [
      1696,
      2362,
      1,
      1
     ],
     "text": "expr $i1 / 1.",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-1078",
     "maxclass": "flonum",
     "patching_rect": [
      1696,
      2340,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1079",
     "maxclass": "newobj",
     "patching_rect": [
      1580,
      2362,
      110,
      20
     ],
     "text": "prepend /param/wave_thick",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1080",
     "maxclass": "newobj",
     "patching_rect": [
      1694,
      2362,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1081",
     "maxclass": "comment",
     "patching_rect": [
      900,
      2396,
      166,
      20
     ],
     "text": "wave_x \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1082",
     "maxclass": "slider",
     "patching_rect": [
      900,
      2418,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1083",
     "maxclass": "flonum",
     "patching_rect": [
      1016,
      2418,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1084",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      2440,
      110,
      20
     ],
     "text": "prepend /param/wave_x",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1085",
     "maxclass": "newobj",
     "patching_rect": [
      1014,
      2440,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1086",
     "maxclass": "comment",
     "patching_rect": [
      1070,
      2396,
      166,
      20
     ],
     "text": "wave_y \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1087",
     "maxclass": "slider",
     "patching_rect": [
      1070,
      2418,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1088",
     "maxclass": "flonum",
     "patching_rect": [
      1186,
      2418,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1089",
     "maxclass": "newobj",
     "patching_rect": [
      1070,
      2440,
      110,
      20
     ],
     "text": "prepend /param/wave_y",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1090",
     "maxclass": "newobj",
     "patching_rect": [
      1184,
      2440,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1091",
     "maxclass": "comment",
     "patching_rect": [
      1240,
      2396,
      166,
      20
     ],
     "text": "wave_r \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1092",
     "maxclass": "slider",
     "patching_rect": [
      1240,
      2418,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1093",
     "maxclass": "flonum",
     "patching_rect": [
      1356,
      2418,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1094",
     "maxclass": "newobj",
     "patching_rect": [
      1240,
      2440,
      110,
      20
     ],
     "text": "prepend /param/wave_r",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1095",
     "maxclass": "newobj",
     "patching_rect": [
      1354,
      2440,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1096",
     "maxclass": "comment",
     "patching_rect": [
      1410,
      2396,
      166,
      20
     ],
     "text": "wave_g \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1097",
     "maxclass": "slider",
     "patching_rect": [
      1410,
      2418,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1098",
     "maxclass": "flonum",
     "patching_rect": [
      1526,
      2418,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1099",
     "maxclass": "newobj",
     "patching_rect": [
      1410,
      2440,
      110,
      20
     ],
     "text": "prepend /param/wave_g",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1100",
     "maxclass": "newobj",
     "patching_rect": [
      1524,
      2440,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1101",
     "maxclass": "comment",
     "patching_rect": [
      1580,
      2396,
      166,
      20
     ],
     "text": "wave_b \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1102",
     "maxclass": "slider",
     "patching_rect": [
      1580,
      2418,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1103",
     "maxclass": "flonum",
     "patching_rect": [
      1696,
      2418,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1104",
     "maxclass": "newobj",
     "patching_rect": [
      1580,
      2440,
      110,
      20
     ],
     "text": "prepend /param/wave_b",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1105",
     "maxclass": "newobj",
     "patching_rect": [
      1694,
      2440,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1106",
     "maxclass": "comment",
     "patching_rect": [
      900,
      2474,
      166,
      20
     ],
     "text": "wave_a \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1107",
     "maxclass": "slider",
     "patching_rect": [
      900,
      2496,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1108",
     "maxclass": "flonum",
     "patching_rect": [
      1016,
      2496,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1109",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      2518,
      110,
      20
     ],
     "text": "prepend /param/wave_a",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1110",
     "maxclass": "newobj",
     "patching_rect": [
      1014,
      2518,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1111",
     "maxclass": "comment",
     "patching_rect": [
      1070,
      2474,
      166,
      20
     ],
     "text": "ob_size \u00b7 0 \u2026 0.2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1112",
     "maxclass": "slider",
     "patching_rect": [
      1070,
      2496,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1113",
     "maxclass": "flonum",
     "patching_rect": [
      1186,
      2496,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1114",
     "maxclass": "newobj",
     "patching_rect": [
      1070,
      2518,
      110,
      20
     ],
     "text": "prepend /param/ob_size",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1115",
     "maxclass": "newobj",
     "patching_rect": [
      1184,
      2518,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1116",
     "maxclass": "comment",
     "patching_rect": [
      1240,
      2474,
      166,
      20
     ],
     "text": "ob_r \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1117",
     "maxclass": "slider",
     "patching_rect": [
      1240,
      2496,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1118",
     "maxclass": "flonum",
     "patching_rect": [
      1356,
      2496,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1119",
     "maxclass": "newobj",
     "patching_rect": [
      1240,
      2518,
      110,
      20
     ],
     "text": "prepend /param/ob_r",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1120",
     "maxclass": "newobj",
     "patching_rect": [
      1354,
      2518,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1121",
     "maxclass": "comment",
     "patching_rect": [
      1410,
      2474,
      166,
      20
     ],
     "text": "ob_g \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1122",
     "maxclass": "slider",
     "patching_rect": [
      1410,
      2496,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1123",
     "maxclass": "flonum",
     "patching_rect": [
      1526,
      2496,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1124",
     "maxclass": "newobj",
     "patching_rect": [
      1410,
      2518,
      110,
      20
     ],
     "text": "prepend /param/ob_g",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1125",
     "maxclass": "newobj",
     "patching_rect": [
      1524,
      2518,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1126",
     "maxclass": "comment",
     "patching_rect": [
      1580,
      2474,
      166,
      20
     ],
     "text": "ob_b \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1127",
     "maxclass": "slider",
     "patching_rect": [
      1580,
      2496,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1128",
     "maxclass": "flonum",
     "patching_rect": [
      1696,
      2496,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1129",
     "maxclass": "newobj",
     "patching_rect": [
      1580,
      2518,
      110,
      20
     ],
     "text": "prepend /param/ob_b",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1130",
     "maxclass": "newobj",
     "patching_rect": [
      1694,
      2518,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1131",
     "maxclass": "comment",
     "patching_rect": [
      900,
      2552,
      166,
      20
     ],
     "text": "ob_a \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1132",
     "maxclass": "slider",
     "patching_rect": [
      900,
      2574,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1133",
     "maxclass": "flonum",
     "patching_rect": [
      1016,
      2574,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1134",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      2596,
      110,
      20
     ],
     "text": "prepend /param/ob_a",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1135",
     "maxclass": "newobj",
     "patching_rect": [
      1014,
      2596,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1136",
     "maxclass": "comment",
     "patching_rect": [
      1070,
      2552,
      166,
      20
     ],
     "text": "ib_size \u00b7 0 \u2026 0.2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1137",
     "maxclass": "slider",
     "patching_rect": [
      1070,
      2574,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1138",
     "maxclass": "flonum",
     "patching_rect": [
      1186,
      2574,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1139",
     "maxclass": "newobj",
     "patching_rect": [
      1070,
      2596,
      110,
      20
     ],
     "text": "prepend /param/ib_size",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1140",
     "maxclass": "newobj",
     "patching_rect": [
      1184,
      2596,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1141",
     "maxclass": "comment",
     "patching_rect": [
      1240,
      2552,
      166,
      20
     ],
     "text": "ib_r \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1142",
     "maxclass": "slider",
     "patching_rect": [
      1240,
      2574,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1143",
     "maxclass": "flonum",
     "patching_rect": [
      1356,
      2574,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1144",
     "maxclass": "newobj",
     "patching_rect": [
      1240,
      2596,
      110,
      20
     ],
     "text": "prepend /param/ib_r",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1145",
     "maxclass": "newobj",
     "patching_rect": [
      1354,
      2596,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1146",
     "maxclass": "comment",
     "patching_rect": [
      1410,
      2552,
      166,
      20
     ],
     "text": "ib_g \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1147",
     "maxclass": "slider",
     "patching_rect": [
      1410,
      2574,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1148",
     "maxclass": "flonum",
     "patching_rect": [
      1526,
      2574,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1149",
     "maxclass": "newobj",
     "patching_rect": [
      1410,
      2596,
      110,
      20
     ],
     "text": "prepend /param/ib_g",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1150",
     "maxclass": "newobj",
     "patching_rect": [
      1524,
      2596,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1151",
     "maxclass": "comment",
     "patching_rect": [
      1580,
      2552,
      166,
      20
     ],
     "text": "ib_b \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1152",
     "maxclass": "slider",
     "patching_rect": [
      1580,
      2574,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1153",
     "maxclass": "flonum",
     "patching_rect": [
      1696,
      2574,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1154",
     "maxclass": "newobj",
     "patching_rect": [
      1580,
      2596,
      110,
      20
     ],
     "text": "prepend /param/ib_b",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1155",
     "maxclass": "newobj",
     "patching_rect": [
      1694,
      2596,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1156",
     "maxclass": "comment",
     "patching_rect": [
      900,
      2630,
      166,
      20
     ],
     "text": "ib_a \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1157",
     "maxclass": "slider",
     "patching_rect": [
      900,
      2652,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1158",
     "maxclass": "flonum",
     "patching_rect": [
      1016,
      2652,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1159",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      2674,
      110,
      20
     ],
     "text": "prepend /param/ib_a",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1160",
     "maxclass": "newobj",
     "patching_rect": [
      1014,
      2674,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1161",
     "maxclass": "comment",
     "patching_rect": [
      1070,
      2630,
      166,
      20
     ],
     "text": "nMotionVectorsX \u00b7 0 \u2026 64, 65 steps",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1162",
     "maxclass": "slider",
     "patching_rect": [
      1070,
      2652,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 65.0
    }
   },
   {
    "box": {
     "id": "obj-1163",
     "maxclass": "newobj",
     "patching_rect": [
      1186,
      2674,
      1,
      1
     ],
     "text": "expr $i1 / 64.",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-1164",
     "maxclass": "flonum",
     "patching_rect": [
      1186,
      2652,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1165",
     "maxclass": "newobj",
     "patching_rect": [
      1070,
      2674,
      110,
      20
     ],
     "text": "prepend /param/nMotionVectorsX",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1166",
     "maxclass": "newobj",
     "patching_rect": [
      1184,
      2674,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1167",
     "maxclass": "comment",
     "patching_rect": [
      1240,
      2630,
      166,
      20
     ],
     "text": "nMotionVectorsY \u00b7 0 \u2026 48, 49 steps",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1168",
     "maxclass": "slider",
     "patching_rect": [
      1240,
      2652,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 49.0
    }
   },
   {
    "box": {
     "id": "obj-1169",
     "maxclass": "newobj",
     "patching_rect": [
      1356,
      2674,
      1,
      1
     ],
     "text": "expr $i1 / 48.",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-1170",
     "maxclass": "flonum",
     "patching_rect": [
      1356,
      2652,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1171",
     "maxclass": "newobj",
     "patching_rect": [
      1240,
      2674,
      110,
      20
     ],
     "text": "prepend /param/nMotionVectorsY",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1172",
     "maxclass": "newobj",
     "patching_rect": [
      1354,
      2674,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1173",
     "maxclass": "comment",
     "patching_rect": [
      1410,
      2630,
      166,
      20
     ],
     "text": "mv_dx \u00b7 -0.1 \u2026 0.1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1174",
     "maxclass": "slider",
     "patching_rect": [
      1410,
      2652,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1175",
     "maxclass": "flonum",
     "patching_rect": [
      1526,
      2652,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1176",
     "maxclass": "newobj",
     "patching_rect": [
      1410,
      2674,
      110,
      20
     ],
     "text": "prepend /param/mv_dx",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1177",
     "maxclass": "newobj",
     "patching_rect": [
      1524,
      2674,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1178",
     "maxclass": "comment",
     "patching_rect": [
      1580,
      2630,
      166,
      20
     ],
     "text": "mv_dy \u00b7 -0.1 \u2026 0.1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1179",
     "maxclass": "slider",
     "patching_rect": [
      1580,
      2652,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1180",
     "maxclass": "flonum",
     "patching_rect": [
      1696,
      2652,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1181",
     "maxclass": "newobj",
     "patching_rect": [
      1580,
      2674,
      110,
      20
     ],
     "text": "prepend /param/mv_dy",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1182",
     "maxclass": "newobj",
     "patching_rect": [
      1694,
      2674,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1183",
     "maxclass": "comment",
     "patching_rect": [
      900,
      2708,
      166,
      20
     ],
     "text": "mv_l \u00b7 0 \u2026 5",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1184",
     "maxclass": "slider",
     "patching_rect": [
      900,
      2730,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1185",
     "maxclass": "flonum",
     "patching_rect": [
      1016,
      2730,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1186",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      2752,
      110,
      20
     ],
     "text": "prepend /param/mv_l",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1187",
     "maxclass": "newobj",
     "patching_rect": [
      1014,
      2752,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1188",
     "maxclass": "comment",
     "patching_rect": [
      1070,
      2708,
      166,
      20
     ],
     "text": "mv_r \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1189",
     "maxclass": "slider",
     "patching_rect": [
      1070,
      2730,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1190",
     "maxclass": "flonum",
     "patching_rect": [
      1186,
      2730,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1191",
     "maxclass": "newobj",
     "patching_rect": [
      1070,
      2752,
      110,
      20
     ],
     "text": "prepend /param/mv_r",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1192",
     "maxclass": "newobj",
     "patching_rect": [
      1184,
      2752,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1193",
     "maxclass": "comment",
     "patching_rect": [
      1240,
      2708,
      166,
      20
     ],
     "text": "mv_g \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1194",
     "maxclass": "slider",
     "patching_rect": [
      1240,
      2730,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1195",
     "maxclass": "flonum",
     "patching_rect": [
      1356,
      2730,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1196",
     "maxclass": "newobj",
     "patching_rect": [
      1240,
      2752,
      110,
      20
     ],
     "text": "prepend /param/mv_g",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1197",
     "maxclass": "newobj",
     "patching_rect": [
      1354,
      2752,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1198",
     "maxclass": "comment",
     "patching_rect": [
      1410,
      2708,
      166,
      20
     ],
     "text": "mv_b \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1199",
     "maxclass": "slider",
     "patching_rect": [
      1410,
      2730,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1200",
     "maxclass": "flonum",
     "patching_rect": [
      1526,
      2730,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1201",
     "maxclass": "newobj",
     "patching_rect": [
      1410,
      2752,
      110,
      20
     ],
     "text": "prepend /param/mv_b",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1202",
     "maxclass": "newobj",
     "patching_rect": [
      1524,
      2752,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1203",
     "maxclass": "comment",
     "patching_rect": [
      1580,
      2708,
      166,
      20
     ],
     "text": "mv_a \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1204",
     "maxclass": "slider",
     "patching_rect": [
      1580,
      2730,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1205",
     "maxclass": "flonum",
     "patching_rect": [
      1696,
      2730,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1206",
     "maxclass": "newobj",
     "patching_rect": [
      1580,
      2752,
      110,
      20
     ],
     "text": "prepend /param/mv_a",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1207",
     "maxclass": "newobj",
     "patching_rect": [
      1694,
      2752,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1208",
     "maxclass": "comment",
     "patching_rect": [
      900,
      2786,
      166,
      20
     ],
     "text": "bTexWrap \u00b7 on/off",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1209",
     "maxclass": "slider",
     "patching_rect": [
      900,
      2808,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 2.0
    }
   },
   {
    "box": {
     "id": "obj-1210",
     "maxclass": "newobj",
     "patching_rect": [
      1016,
      2830,
      1,
      1
     ],
     "text": "expr $i1 / 1.",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-1211",
     "maxclass": "flonum",
     "patching_rect": [
      1016,
      2808,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1212",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      2830,
      110,
      20
     ],
     "text": "prepend /param/bTexWrap",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1213",
     "maxclass": "newobj",
     "patching_rect": [
      1014,
      2830,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1214",
     "maxclass": "comment",
     "patching_rect": [
      1070,
      2786,
      166,
      20
     ],
     "text": "warp \u00b7 0 \u2026 3",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1215",
     "maxclass": "slider",
     "patching_rect": [
      1070,
      2808,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1216",
     "maxclass": "flonum",
     "patching_rect": [
      1186,
      2808,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1217",
     "maxclass": "newobj",
     "patching_rect": [
      1070,
      2830,
      110,
      20
     ],
     "text": "prepend /param/warp",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1218",
     "maxclass": "newobj",
     "patching_rect": [
      1184,
      2830,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1219",
     "maxclass": "comment",
     "patching_rect": [
      1240,
      2786,
      166,
      20
     ],
     "text": "fWarpAnimSpeed \u00b7 0 \u2026 5",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1220",
     "maxclass": "slider",
     "patching_rect": [
      1240,
      2808,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1221",
     "maxclass": "flonum",
     "patching_rect": [
      1356,
      2808,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1222",
     "maxclass": "newobj",
     "patching_rect": [
      1240,
      2830,
      110,
      20
     ],
     "text": "prepend /param/fWarpAnimSpeed",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1223",
     "maxclass": "newobj",
     "patching_rect": [
      1354,
      2830,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1224",
     "maxclass": "comment",
     "patching_rect": [
      1410,
      2786,
      166,
      20
     ],
     "text": "fWarpScale \u00b7 0.1 \u2026 5",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1225",
     "maxclass": "slider",
     "patching_rect": [
      1410,
      2808,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1226",
     "maxclass": "flonum",
     "patching_rect": [
      1526,
      2808,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1227",
     "maxclass": "newobj",
     "patching_rect": [
      1410,
      2830,
      110,
      20
     ],
     "text": "prepend /param/fWarpScale",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1228",
     "maxclass": "newobj",
     "patching_rect": [
      1524,
      2830,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1229",
     "maxclass": "comment",
     "patching_rect": [
      1580,
      2786,
      166,
      20
     ],
     "text": "q1 \u00b7 -2 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1230",
     "maxclass": "slider",
     "patching_rect": [
      1580,
      2808,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1231",
     "maxclass": "flonum",
     "patching_rect": [
      1696,
      2808,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1232",
     "maxclass": "newobj",
     "patching_rect": [
      1580,
      2830,
      110,
      20
     ],
     "text": "prepend /param/q1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1233",
     "maxclass": "newobj",
     "patching_rect": [
      1694,
      2830,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1234",
     "maxclass": "comment",
     "patching_rect": [
      900,
      2864,
      166,
      20
     ],
     "text": "q2 \u00b7 -2 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1235",
     "maxclass": "slider",
     "patching_rect": [
      900,
      2886,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1236",
     "maxclass": "flonum",
     "patching_rect": [
      1016,
      2886,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1237",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      2908,
      110,
      20
     ],
     "text": "prepend /param/q2",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1238",
     "maxclass": "newobj",
     "patching_rect": [
      1014,
      2908,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1239",
     "maxclass": "comment",
     "patching_rect": [
      1070,
      2864,
      166,
      20
     ],
     "text": "q3 \u00b7 -2 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1240",
     "maxclass": "slider",
     "patching_rect": [
      1070,
      2886,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1241",
     "maxclass": "flonum",
     "patching_rect": [
      1186,
      2886,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1242",
     "maxclass": "newobj",
     "patching_rect": [
      1070,
      2908,
      110,
      20
     ],
     "text": "prepend /param/q3",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1243",
     "maxclass": "newobj",
     "patching_rect": [
      1184,
      2908,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1244",
     "maxclass": "comment",
     "patching_rect": [
      1240,
      2864,
      166,
      20
     ],
     "text": "q4 \u00b7 -2 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1245",
     "maxclass": "slider",
     "patching_rect": [
      1240,
      2886,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1246",
     "maxclass": "flonum",
     "patching_rect": [
      1356,
      2886,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1247",
     "maxclass": "newobj",
     "patching_rect": [
      1240,
      2908,
      110,
      20
     ],
     "text": "prepend /param/q4",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1248",
     "maxclass": "newobj",
     "patching_rect": [
      1354,
      2908,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1249",
     "maxclass": "comment",
     "patching_rect": [
      1410,
      2864,
      166,
      20
     ],
     "text": "q5 \u00b7 -2 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1250",
     "maxclass": "slider",
     "patching_rect": [
      1410,
      2886,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1251",
     "maxclass": "flonum",
     "patching_rect": [
      1526,
      2886,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1252",
     "maxclass": "newobj",
     "patching_rect": [
      1410,
      2908,
      110,
      20
     ],
     "text": "prepend /param/q5",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1253",
     "maxclass": "newobj",
     "patching_rect": [
      1524,
      2908,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1254",
     "maxclass": "comment",
     "patching_rect": [
      1580,
      2864,
      166,
      20
     ],
     "text": "q6 \u00b7 -2 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1255",
     "maxclass": "slider",
     "patching_rect": [
      1580,
      2886,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1256",
     "maxclass": "flonum",
     "patching_rect": [
      1696,
      2886,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1257",
     "maxclass": "newobj",
     "patching_rect": [
      1580,
      2908,
      110,
      20
     ],
     "text": "prepend /param/q6",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1258",
     "maxclass": "newobj",
     "patching_rect": [
      1694,
      2908,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1259",
     "maxclass": "comment",
     "patching_rect": [
      900,
      2942,
      166,
      20
     ],
     "text": "q7 \u00b7 -2 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1260",
     "maxclass": "slider",
     "patching_rect": [
      900,
      2964,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1261",
     "maxclass": "flonum",
     "patching_rect": [
      1016,
      2964,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1262",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      2986,
      110,
      20
     ],
     "text": "prepend /param/q7",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1263",
     "maxclass": "newobj",
     "patching_rect": [
      1014,
      2986,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1264",
     "maxclass": "comment",
     "patching_rect": [
      1070,
      2942,
      166,
      20
     ],
     "text": "q8 \u00b7 -2 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1265",
     "maxclass": "slider",
     "patching_rect": [
      1070,
      2964,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1266",
     "maxclass": "flonum",
     "patching_rect": [
      1186,
      2964,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1267",
     "maxclass": "newobj",
     "patching_rect": [
      1070,
      2986,
      110,
      20
     ],
     "text": "prepend /param/q8",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1268",
     "maxclass": "newobj",
     "patching_rect": [
      1184,
      2986,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1269",
     "maxclass": "comment",
     "patching_rect": [
      1240,
      2942,
      166,
      20
     ],
     "text": "fVideoEchoAlpha \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1270",
     "maxclass": "slider",
     "patching_rect": [
      1240,
      2964,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1271",
     "maxclass": "flonum",
     "patching_rect": [
      1356,
      2964,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1272",
     "maxclass": "newobj",
     "patching_rect": [
      1240,
      2986,
      110,
      20
     ],
     "text": "prepend /param/fVideoEchoAlpha",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1273",
     "maxclass": "newobj",
     "patching_rect": [
      1354,
      2986,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1274",
     "maxclass": "comment",
     "patching_rect": [
      1410,
      2942,
      166,
      20
     ],
     "text": "fVideoEchoZoom \u00b7 0.5 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1275",
     "maxclass": "slider",
     "patching_rect": [
      1410,
      2964,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1276",
     "maxclass": "flonum",
     "patching_rect": [
      1526,
      2964,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1277",
     "maxclass": "newobj",
     "patching_rect": [
      1410,
      2986,
      110,
      20
     ],
     "text": "prepend /param/fVideoEchoZoom",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1278",
     "maxclass": "newobj",
     "patching_rect": [
      1524,
      2986,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1279",
     "maxclass": "comment",
     "patching_rect": [
      1580,
      2942,
      166,
      20
     ],
     "text": "nVideoEchoOrientation \u00b7 0 \u2026 3, 4 steps",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1280",
     "maxclass": "slider",
     "patching_rect": [
      1580,
      2964,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 4.0
    }
   },
   {
    "box": {
     "id": "obj-1281",
     "maxclass": "newobj",
     "patching_rect": [
      1696,
      2986,
      1,
      1
     ],
     "text": "expr $i1 / 3.",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-1282",
     "maxclass": "flonum",
     "patching_rect": [
      1696,
      2964,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1283",
     "maxclass": "newobj",
     "patching_rect": [
      1580,
      2986,
      110,
      20
     ],
     "text": "prepend /param/nVideoEchoOrientation",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1284",
     "maxclass": "newobj",
     "patching_rect": [
      1694,
      2986,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1285",
     "maxclass": "comment",
     "patching_rect": [
      900,
      3020,
      166,
      20
     ],
     "text": "dmx1 \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1286",
     "maxclass": "slider",
     "patching_rect": [
      900,
      3042,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1287",
     "maxclass": "flonum",
     "patching_rect": [
      1016,
      3042,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1288",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      3064,
      110,
      20
     ],
     "text": "prepend /param/dmx1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1289",
     "maxclass": "newobj",
     "patching_rect": [
      1014,
      3064,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1290",
     "maxclass": "comment",
     "patching_rect": [
      1070,
      3020,
      166,
      20
     ],
     "text": "dmx2 \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1291",
     "maxclass": "slider",
     "patching_rect": [
      1070,
      3042,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1292",
     "maxclass": "flonum",
     "patching_rect": [
      1186,
      3042,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1293",
     "maxclass": "newobj",
     "patching_rect": [
      1070,
      3064,
      110,
      20
     ],
     "text": "prepend /param/dmx2",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1294",
     "maxclass": "newobj",
     "patching_rect": [
      1184,
      3064,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1295",
     "maxclass": "comment",
     "patching_rect": [
      1240,
      3020,
      166,
      20
     ],
     "text": "dmx3 \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1296",
     "maxclass": "slider",
     "patching_rect": [
      1240,
      3042,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1297",
     "maxclass": "flonum",
     "patching_rect": [
      1356,
      3042,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1298",
     "maxclass": "newobj",
     "patching_rect": [
      1240,
      3064,
      110,
      20
     ],
     "text": "prepend /param/dmx3",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1299",
     "maxclass": "newobj",
     "patching_rect": [
      1354,
      3064,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1300",
     "maxclass": "comment",
     "patching_rect": [
      1410,
      3020,
      166,
      20
     ],
     "text": "dmx4 \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1301",
     "maxclass": "slider",
     "patching_rect": [
      1410,
      3042,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1302",
     "maxclass": "flonum",
     "patching_rect": [
      1526,
      3042,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1303",
     "maxclass": "newobj",
     "patching_rect": [
      1410,
      3064,
      110,
      20
     ],
     "text": "prepend /param/dmx4",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1304",
     "maxclass": "newobj",
     "patching_rect": [
      1524,
      3064,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1305",
     "maxclass": "comment",
     "patching_rect": [
      1580,
      3020,
      166,
      20
     ],
     "text": "dmx5 \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1306",
     "maxclass": "slider",
     "patching_rect": [
      1580,
      3042,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1307",
     "maxclass": "flonum",
     "patching_rect": [
      1696,
      3042,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1308",
     "maxclass": "newobj",
     "patching_rect": [
      1580,
      3064,
      110,
      20
     ],
     "text": "prepend /param/dmx5",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1309",
     "maxclass": "newobj",
     "patching_rect": [
      1694,
      3064,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1310",
     "maxclass": "comment",
     "patching_rect": [
      900,
      3098,
      166,
      20
     ],
     "text": "dmx6 \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1311",
     "maxclass": "slider",
     "patching_rect": [
      900,
      3120,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1312",
     "maxclass": "flonum",
     "patching_rect": [
      1016,
      3120,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1313",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      3142,
      110,
      20
     ],
     "text": "prepend /param/dmx6",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1314",
     "maxclass": "newobj",
     "patching_rect": [
      1014,
      3142,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1315",
     "maxclass": "comment",
     "patching_rect": [
      1070,
      3098,
      166,
      20
     ],
     "text": "dmx7 \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1316",
     "maxclass": "slider",
     "patching_rect": [
      1070,
      3120,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1317",
     "maxclass": "flonum",
     "patching_rect": [
      1186,
      3120,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1318",
     "maxclass": "newobj",
     "patching_rect": [
      1070,
      3142,
      110,
      20
     ],
     "text": "prepend /param/dmx7",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1319",
     "maxclass": "newobj",
     "patching_rect": [
      1184,
      3142,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1320",
     "maxclass": "comment",
     "patching_rect": [
      1240,
      3098,
      166,
      20
     ],
     "text": "dmx8 \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1321",
     "maxclass": "slider",
     "patching_rect": [
      1240,
      3120,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1322",
     "maxclass": "flonum",
     "patching_rect": [
      1356,
      3120,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1323",
     "maxclass": "newobj",
     "patching_rect": [
      1240,
      3142,
      110,
      20
     ],
     "text": "prepend /param/dmx8",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1324",
     "maxclass": "newobj",
     "patching_rect": [
      1354,
      3142,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1325",
     "maxclass": "comment",
     "patching_rect": [
      1410,
      3098,
      166,
      20
     ],
     "text": "video_a \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1326",
     "maxclass": "slider",
     "patching_rect": [
      1410,
      3120,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1327",
     "maxclass": "flonum",
     "patching_rect": [
      1526,
      3120,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1328",
     "maxclass": "newobj",
     "patching_rect": [
      1410,
      3142,
      110,
      20
     ],
     "text": "prepend /param/video_a",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1329",
     "maxclass": "newobj",
     "patching_rect": [
      1524,
      3142,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1330",
     "maxclass": "comment",
     "patching_rect": [
      1580,
      3098,
      166,
      20
     ],
     "text": "image1_a \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1331",
     "maxclass": "slider",
     "patching_rect": [
      1580,
      3120,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1332",
     "maxclass": "flonum",
     "patching_rect": [
      1696,
      3120,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1333",
     "maxclass": "newobj",
     "patching_rect": [
      1580,
      3142,
      110,
      20
     ],
     "text": "prepend /param/image1_a",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1334",
     "maxclass": "newobj",
     "patching_rect": [
      1694,
      3142,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1335",
     "maxclass": "comment",
     "patching_rect": [
      900,
      3176,
      166,
      20
     ],
     "text": "image1_x \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1336",
     "maxclass": "slider",
     "patching_rect": [
      900,
      3198,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1337",
     "maxclass": "flonum",
     "patching_rect": [
      1016,
      3198,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1338",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      3220,
      110,
      20
     ],
     "text": "prepend /param/image1_x",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1339",
     "maxclass": "newobj",
     "patching_rect": [
      1014,
      3220,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1340",
     "maxclass": "comment",
     "patching_rect": [
      1070,
      3176,
      166,
      20
     ],
     "text": "image1_y \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1341",
     "maxclass": "slider",
     "patching_rect": [
      1070,
      3198,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1342",
     "maxclass": "flonum",
     "patching_rect": [
      1186,
      3198,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1343",
     "maxclass": "newobj",
     "patching_rect": [
      1070,
      3220,
      110,
      20
     ],
     "text": "prepend /param/image1_y",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1344",
     "maxclass": "newobj",
     "patching_rect": [
      1184,
      3220,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1345",
     "maxclass": "comment",
     "patching_rect": [
      1240,
      3176,
      166,
      20
     ],
     "text": "image1_zoom \u00b7 0 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1346",
     "maxclass": "slider",
     "patching_rect": [
      1240,
      3198,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1347",
     "maxclass": "flonum",
     "patching_rect": [
      1356,
      3198,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1348",
     "maxclass": "newobj",
     "patching_rect": [
      1240,
      3220,
      110,
      20
     ],
     "text": "prepend /param/image1_zoom",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1349",
     "maxclass": "newobj",
     "patching_rect": [
      1354,
      3220,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1350",
     "maxclass": "comment",
     "patching_rect": [
      1410,
      3176,
      166,
      20
     ],
     "text": "image1_index \u00b7 0 \u2026 8, 9 steps",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1351",
     "maxclass": "slider",
     "patching_rect": [
      1410,
      3198,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 9.0
    }
   },
   {
    "box": {
     "id": "obj-1352",
     "maxclass": "newobj",
     "patching_rect": [
      1526,
      3220,
      1,
      1
     ],
     "text": "expr $i1 / 8.",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-1353",
     "maxclass": "flonum",
     "patching_rect": [
      1526,
      3198,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1354",
     "maxclass": "newobj",
     "patching_rect": [
      1410,
      3220,
      110,
      20
     ],
     "text": "prepend /param/image1_index",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1355",
     "maxclass": "newobj",
     "patching_rect": [
      1524,
      3220,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1356",
     "maxclass": "comment",
     "patching_rect": [
      1580,
      3176,
      166,
      20
     ],
     "text": "image2_a \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1357",
     "maxclass": "slider",
     "patching_rect": [
      1580,
      3198,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1358",
     "maxclass": "flonum",
     "patching_rect": [
      1696,
      3198,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1359",
     "maxclass": "newobj",
     "patching_rect": [
      1580,
      3220,
      110,
      20
     ],
     "text": "prepend /param/image2_a",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1360",
     "maxclass": "newobj",
     "patching_rect": [
      1694,
      3220,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1361",
     "maxclass": "comment",
     "patching_rect": [
      900,
      3254,
      166,
      20
     ],
     "text": "image2_x \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1362",
     "maxclass": "slider",
     "patching_rect": [
      900,
      3276,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1363",
     "maxclass": "flonum",
     "patching_rect": [
      1016,
      3276,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1364",
     "maxclass": "newobj",
     "patching_rect": [
      900,
      3298,
      110,
      20
     ],
     "text": "prepend /param/image2_x",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1365",
     "maxclass": "newobj",
     "patching_rect": [
      1014,
      3298,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1366",
     "maxclass": "comment",
     "patching_rect": [
      1070,
      3254,
      166,
      20
     ],
     "text": "image2_y \u00b7 0 \u2026 1",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1367",
     "maxclass": "slider",
     "patching_rect": [
      1070,
      3276,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1368",
     "maxclass": "flonum",
     "patching_rect": [
      1186,
      3276,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1369",
     "maxclass": "newobj",
     "patching_rect": [
      1070,
      3298,
      110,
      20
     ],
     "text": "prepend /param/image2_y",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1370",
     "maxclass": "newobj",
     "patching_rect": [
      1184,
      3298,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1371",
     "maxclass": "comment",
     "patching_rect": [
      1240,
      3254,
      166,
      20
     ],
     "text": "image2_zoom \u00b7 0 \u2026 2",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1372",
     "maxclass": "slider",
     "patching_rect": [
      1240,
      3276,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 1.0,
     "floatoutput": 1
    }
   },
   {
    "box": {
     "id": "obj-1373",
     "maxclass": "flonum",
     "patching_rect": [
      1356,
      3276,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1374",
     "maxclass": "newobj",
     "patching_rect": [
      1240,
      3298,
      110,
      20
     ],
     "text": "prepend /param/image2_zoom",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1375",
     "maxclass": "newobj",
     "patching_rect": [
      1354,
      3298,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "obj-1376",
     "maxclass": "comment",
     "patching_rect": [
      1410,
      3254,
      166,
      20
     ],
     "text": "image2_index \u00b7 0 \u2026 8, 9 steps",
     "numinlets": 1,
     "numoutlets": 0,
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-1377",
     "maxclass": "slider",
     "patching_rect": [
      1410,
      3276,
      112,
      18
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "size": 9.0
    }
   },
   {
    "box": {
     "id": "obj-1378",
     "maxclass": "newobj",
     "patching_rect": [
      1526,
      3298,
      1,
      1
     ],
     "text": "expr $i1 / 8.",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "hidden": 1
    }
   },
   {
    "box": {
     "id": "obj-1379",
     "maxclass": "flonum",
     "patching_rect": [
      1526,
      3276,
      50,
      18
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "parameter_enable": 0,
     "format": 6,
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "obj-1380",
     "maxclass": "newobj",
     "patching_rect": [
      1410,
      3298,
      110,
      20
     ],
     "text": "prepend /param/image2_index",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "obj-1381",
     "maxclass": "newobj",
     "patching_rect": [
      1524,
      3298,
      52,
      20
     ],
     "text": "s mm_osc",
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   }
  ],
  "lines": [
   {
    "patchline": {
     "source": [
      "obj-3",
      0
     ],
     "destination": [
      "obj-6",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-4",
      0
     ],
     "destination": [
      "obj-6",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-6",
      0
     ],
     "destination": [
      "obj-7",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-7",
      1
     ],
     "destination": [
      "obj-9",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-9",
      0
     ],
     "destination": [
      "obj-10",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-13",
      0
     ],
     "destination": [
      "obj-14",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-14",
      0
     ],
     "destination": [
      "obj-15",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-16",
      0
     ],
     "destination": [
      "obj-15",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-17",
      0
     ],
     "destination": [
      "obj-13",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-19",
      0
     ],
     "destination": [
      "obj-20",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-20",
      0
     ],
     "destination": [
      "obj-21",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-22",
      0
     ],
     "destination": [
      "obj-21",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-23",
      0
     ],
     "destination": [
      "obj-19",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-25",
      0
     ],
     "destination": [
      "obj-26",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-26",
      0
     ],
     "destination": [
      "obj-27",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-28",
      0
     ],
     "destination": [
      "obj-27",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-29",
      0
     ],
     "destination": [
      "obj-25",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-31",
      0
     ],
     "destination": [
      "obj-32",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-32",
      0
     ],
     "destination": [
      "obj-33",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-34",
      0
     ],
     "destination": [
      "obj-33",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-35",
      0
     ],
     "destination": [
      "obj-31",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-37",
      0
     ],
     "destination": [
      "obj-38",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-38",
      0
     ],
     "destination": [
      "obj-39",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-40",
      0
     ],
     "destination": [
      "obj-39",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-42",
      0
     ],
     "destination": [
      "obj-43",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-43",
      0
     ],
     "destination": [
      "obj-44",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-45",
      0
     ],
     "destination": [
      "obj-44",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-46",
      0
     ],
     "destination": [
      "obj-42",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-48",
      0
     ],
     "destination": [
      "obj-49",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-49",
      0
     ],
     "destination": [
      "obj-50",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-51",
      0
     ],
     "destination": [
      "obj-50",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-53",
      0
     ],
     "destination": [
      "obj-54",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-54",
      0
     ],
     "destination": [
      "obj-55",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-56",
      0
     ],
     "destination": [
      "obj-55",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-58",
      0
     ],
     "destination": [
      "obj-59",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-59",
      0
     ],
     "destination": [
      "obj-60",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-61",
      0
     ],
     "destination": [
      "obj-60",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-63",
      0
     ],
     "destination": [
      "obj-64",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-64",
      0
     ],
     "destination": [
      "obj-65",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-66",
      0
     ],
     "destination": [
      "obj-65",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-68",
      0
     ],
     "destination": [
      "obj-69",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-69",
      0
     ],
     "destination": [
      "obj-70",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-71",
      0
     ],
     "destination": [
      "obj-70",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-72",
      0
     ],
     "destination": [
      "obj-68",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-74",
      0
     ],
     "destination": [
      "obj-75",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-75",
      0
     ],
     "destination": [
      "obj-76",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-75",
      1
     ],
     "destination": [
      "obj-76",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-77",
      0
     ],
     "destination": [
      "obj-76",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-79",
      0
     ],
     "destination": [
      "obj-80",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-80",
      0
     ],
     "destination": [
      "obj-81",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-80",
      1
     ],
     "destination": [
      "obj-81",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-82",
      0
     ],
     "destination": [
      "obj-81",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-84",
      0
     ],
     "destination": [
      "obj-85",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-85",
      0
     ],
     "destination": [
      "obj-86",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-85",
      1
     ],
     "destination": [
      "obj-86",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-87",
      0
     ],
     "destination": [
      "obj-86",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-89",
      0
     ],
     "destination": [
      "obj-90",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-90",
      0
     ],
     "destination": [
      "obj-91",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-90",
      1
     ],
     "destination": [
      "obj-91",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-92",
      0
     ],
     "destination": [
      "obj-91",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-94",
      0
     ],
     "destination": [
      "obj-95",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-95",
      0
     ],
     "destination": [
      "obj-96",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-95",
      1
     ],
     "destination": [
      "obj-96",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-97",
      0
     ],
     "destination": [
      "obj-96",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-99",
      0
     ],
     "destination": [
      "obj-100",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-100",
      0
     ],
     "destination": [
      "obj-101",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-100",
      1
     ],
     "destination": [
      "obj-101",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-102",
      0
     ],
     "destination": [
      "obj-101",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-104",
      0
     ],
     "destination": [
      "obj-105",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-105",
      0
     ],
     "destination": [
      "obj-106",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-105",
      1
     ],
     "destination": [
      "obj-106",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-107",
      0
     ],
     "destination": [
      "obj-106",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-109",
      0
     ],
     "destination": [
      "obj-110",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-110",
      0
     ],
     "destination": [
      "obj-111",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-110",
      1
     ],
     "destination": [
      "obj-111",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-112",
      0
     ],
     "destination": [
      "obj-111",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-114",
      0
     ],
     "destination": [
      "obj-115",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-115",
      0
     ],
     "destination": [
      "obj-116",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-115",
      1
     ],
     "destination": [
      "obj-116",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-117",
      0
     ],
     "destination": [
      "obj-116",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-119",
      0
     ],
     "destination": [
      "obj-120",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-120",
      0
     ],
     "destination": [
      "obj-121",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-120",
      1
     ],
     "destination": [
      "obj-121",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-122",
      0
     ],
     "destination": [
      "obj-121",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-124",
      0
     ],
     "destination": [
      "obj-125",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-125",
      0
     ],
     "destination": [
      "obj-126",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-125",
      1
     ],
     "destination": [
      "obj-126",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-127",
      0
     ],
     "destination": [
      "obj-126",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-131",
      0
     ],
     "destination": [
      "obj-132",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-132",
      0
     ],
     "destination": [
      "obj-133",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-134",
      0
     ],
     "destination": [
      "obj-133",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-136",
      0
     ],
     "destination": [
      "obj-137",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-137",
      0
     ],
     "destination": [
      "obj-138",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-139",
      0
     ],
     "destination": [
      "obj-138",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-141",
      0
     ],
     "destination": [
      "obj-142",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-142",
      0
     ],
     "destination": [
      "obj-143",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-144",
      0
     ],
     "destination": [
      "obj-143",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-146",
      0
     ],
     "destination": [
      "obj-147",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-147",
      0
     ],
     "destination": [
      "obj-148",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-149",
      0
     ],
     "destination": [
      "obj-148",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-151",
      0
     ],
     "destination": [
      "obj-152",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-152",
      0
     ],
     "destination": [
      "obj-153",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-154",
      0
     ],
     "destination": [
      "obj-153",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-156",
      0
     ],
     "destination": [
      "obj-157",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-157",
      0
     ],
     "destination": [
      "obj-158",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-159",
      0
     ],
     "destination": [
      "obj-158",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-161",
      0
     ],
     "destination": [
      "obj-162",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-162",
      0
     ],
     "destination": [
      "obj-163",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-164",
      0
     ],
     "destination": [
      "obj-163",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-166",
      0
     ],
     "destination": [
      "obj-167",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-167",
      0
     ],
     "destination": [
      "obj-168",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-169",
      0
     ],
     "destination": [
      "obj-168",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-172",
      0
     ],
     "destination": [
      "obj-175",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-173",
      0
     ],
     "destination": [
      "obj-175",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-176",
      0
     ],
     "destination": [
      "obj-175",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-177",
      0
     ],
     "destination": [
      "obj-178",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-178",
      1
     ],
     "destination": [
      "obj-179",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-178",
      0
     ],
     "destination": [
      "obj-179",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-179",
      0
     ],
     "destination": [
      "obj-180",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-180",
      0
     ],
     "destination": [
      "obj-175",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-182",
      0
     ],
     "destination": [
      "obj-183",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-183",
      0
     ],
     "destination": [
      "obj-184",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-185",
      0
     ],
     "destination": [
      "obj-184",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-187",
      0
     ],
     "destination": [
      "obj-190",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-188",
      0
     ],
     "destination": [
      "obj-190",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-191",
      0
     ],
     "destination": [
      "obj-190",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-192",
      0
     ],
     "destination": [
      "obj-193",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-193",
      1
     ],
     "destination": [
      "obj-194",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-193",
      0
     ],
     "destination": [
      "obj-194",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-194",
      0
     ],
     "destination": [
      "obj-195",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-195",
      0
     ],
     "destination": [
      "obj-190",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-197",
      0
     ],
     "destination": [
      "obj-198",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-198",
      0
     ],
     "destination": [
      "obj-199",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-200",
      0
     ],
     "destination": [
      "obj-199",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-202",
      0
     ],
     "destination": [
      "obj-205",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-203",
      0
     ],
     "destination": [
      "obj-205",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-206",
      0
     ],
     "destination": [
      "obj-205",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-207",
      0
     ],
     "destination": [
      "obj-208",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-208",
      1
     ],
     "destination": [
      "obj-209",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-208",
      0
     ],
     "destination": [
      "obj-209",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-209",
      0
     ],
     "destination": [
      "obj-210",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-210",
      0
     ],
     "destination": [
      "obj-205",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-212",
      0
     ],
     "destination": [
      "obj-213",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-213",
      0
     ],
     "destination": [
      "obj-214",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-215",
      0
     ],
     "destination": [
      "obj-214",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-217",
      0
     ],
     "destination": [
      "obj-220",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-218",
      0
     ],
     "destination": [
      "obj-220",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-221",
      0
     ],
     "destination": [
      "obj-220",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-222",
      0
     ],
     "destination": [
      "obj-223",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-223",
      1
     ],
     "destination": [
      "obj-224",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-223",
      0
     ],
     "destination": [
      "obj-224",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-224",
      0
     ],
     "destination": [
      "obj-225",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-225",
      0
     ],
     "destination": [
      "obj-220",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-227",
      0
     ],
     "destination": [
      "obj-228",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-228",
      0
     ],
     "destination": [
      "obj-229",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-230",
      0
     ],
     "destination": [
      "obj-229",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-233",
      0
     ],
     "destination": [
      "obj-234",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-234",
      0
     ],
     "destination": [
      "obj-235",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-236",
      0
     ],
     "destination": [
      "obj-235",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-238",
      0
     ],
     "destination": [
      "obj-239",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-239",
      0
     ],
     "destination": [
      "obj-240",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-241",
      0
     ],
     "destination": [
      "obj-240",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-243",
      0
     ],
     "destination": [
      "obj-244",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-244",
      0
     ],
     "destination": [
      "obj-245",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-246",
      0
     ],
     "destination": [
      "obj-245",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-248",
      0
     ],
     "destination": [
      "obj-249",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-249",
      0
     ],
     "destination": [
      "obj-250",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-251",
      0
     ],
     "destination": [
      "obj-250",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-253",
      0
     ],
     "destination": [
      "obj-254",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-254",
      0
     ],
     "destination": [
      "obj-255",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-256",
      0
     ],
     "destination": [
      "obj-255",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-258",
      0
     ],
     "destination": [
      "obj-259",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-259",
      0
     ],
     "destination": [
      "obj-260",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-261",
      0
     ],
     "destination": [
      "obj-260",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-263",
      0
     ],
     "destination": [
      "obj-264",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-264",
      0
     ],
     "destination": [
      "obj-265",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-266",
      0
     ],
     "destination": [
      "obj-265",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-268",
      0
     ],
     "destination": [
      "obj-269",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-269",
      0
     ],
     "destination": [
      "obj-270",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-271",
      0
     ],
     "destination": [
      "obj-270",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-273",
      0
     ],
     "destination": [
      "obj-274",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-274",
      0
     ],
     "destination": [
      "obj-275",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-276",
      0
     ],
     "destination": [
      "obj-275",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-278",
      0
     ],
     "destination": [
      "obj-279",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-279",
      0
     ],
     "destination": [
      "obj-280",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-281",
      0
     ],
     "destination": [
      "obj-280",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-283",
      0
     ],
     "destination": [
      "obj-284",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-284",
      0
     ],
     "destination": [
      "obj-285",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-286",
      0
     ],
     "destination": [
      "obj-285",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-288",
      0
     ],
     "destination": [
      "obj-289",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-289",
      0
     ],
     "destination": [
      "obj-290",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-291",
      0
     ],
     "destination": [
      "obj-290",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-293",
      0
     ],
     "destination": [
      "obj-294",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-294",
      0
     ],
     "destination": [
      "obj-295",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-296",
      0
     ],
     "destination": [
      "obj-295",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-298",
      0
     ],
     "destination": [
      "obj-299",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-299",
      0
     ],
     "destination": [
      "obj-300",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-301",
      0
     ],
     "destination": [
      "obj-300",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-303",
      0
     ],
     "destination": [
      "obj-304",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-304",
      0
     ],
     "destination": [
      "obj-305",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-306",
      0
     ],
     "destination": [
      "obj-305",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-308",
      0
     ],
     "destination": [
      "obj-309",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-309",
      0
     ],
     "destination": [
      "obj-310",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-311",
      0
     ],
     "destination": [
      "obj-310",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-314",
      0
     ],
     "destination": [
      "obj-315",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-315",
      0
     ],
     "destination": [
      "obj-316",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-317",
      0
     ],
     "destination": [
      "obj-316",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-319",
      0
     ],
     "destination": [
      "obj-320",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-320",
      0
     ],
     "destination": [
      "obj-321",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-322",
      0
     ],
     "destination": [
      "obj-321",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-324",
      0
     ],
     "destination": [
      "obj-325",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-325",
      0
     ],
     "destination": [
      "obj-326",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-327",
      0
     ],
     "destination": [
      "obj-326",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-329",
      0
     ],
     "destination": [
      "obj-330",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-330",
      0
     ],
     "destination": [
      "obj-331",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-332",
      0
     ],
     "destination": [
      "obj-331",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-334",
      0
     ],
     "destination": [
      "obj-335",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-335",
      0
     ],
     "destination": [
      "obj-336",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-337",
      0
     ],
     "destination": [
      "obj-336",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-339",
      0
     ],
     "destination": [
      "obj-340",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-340",
      0
     ],
     "destination": [
      "obj-341",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-342",
      0
     ],
     "destination": [
      "obj-341",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-345",
      0
     ],
     "destination": [
      "obj-346",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-346",
      0
     ],
     "destination": [
      "obj-347",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-348",
      0
     ],
     "destination": [
      "obj-347",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-350",
      0
     ],
     "destination": [
      "obj-351",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-351",
      0
     ],
     "destination": [
      "obj-352",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-353",
      0
     ],
     "destination": [
      "obj-352",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-355",
      0
     ],
     "destination": [
      "obj-356",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-356",
      0
     ],
     "destination": [
      "obj-357",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-358",
      0
     ],
     "destination": [
      "obj-357",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-360",
      0
     ],
     "destination": [
      "obj-361",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-361",
      0
     ],
     "destination": [
      "obj-362",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-363",
      0
     ],
     "destination": [
      "obj-362",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-365",
      0
     ],
     "destination": [
      "obj-366",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-366",
      0
     ],
     "destination": [
      "obj-367",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-368",
      0
     ],
     "destination": [
      "obj-367",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-370",
      0
     ],
     "destination": [
      "obj-371",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-371",
      0
     ],
     "destination": [
      "obj-372",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-373",
      0
     ],
     "destination": [
      "obj-372",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-375",
      0
     ],
     "destination": [
      "obj-376",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-376",
      0
     ],
     "destination": [
      "obj-377",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-378",
      0
     ],
     "destination": [
      "obj-377",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-380",
      0
     ],
     "destination": [
      "obj-381",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-381",
      0
     ],
     "destination": [
      "obj-382",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-383",
      0
     ],
     "destination": [
      "obj-382",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-386",
      0
     ],
     "destination": [
      "obj-388",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-388",
      0
     ],
     "destination": [
      "obj-387",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-387",
      0
     ],
     "destination": [
      "obj-389",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-390",
      0
     ],
     "destination": [
      "obj-389",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-395",
      0
     ],
     "destination": [
      "obj-394",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-398",
      0
     ],
     "destination": [
      "obj-399",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-399",
      0
     ],
     "destination": [
      "obj-400",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-400",
      0
     ],
     "destination": [
      "obj-401",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-402",
      0
     ],
     "destination": [
      "obj-398",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-404",
      0
     ],
     "destination": [
      "obj-405",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-405",
      0
     ],
     "destination": [
      "obj-406",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-406",
      0
     ],
     "destination": [
      "obj-407",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-408",
      0
     ],
     "destination": [
      "obj-404",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-410",
      0
     ],
     "destination": [
      "obj-411",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-411",
      0
     ],
     "destination": [
      "obj-412",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-412",
      0
     ],
     "destination": [
      "obj-413",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-414",
      0
     ],
     "destination": [
      "obj-410",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-416",
      0
     ],
     "destination": [
      "obj-417",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-417",
      0
     ],
     "destination": [
      "obj-418",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-418",
      0
     ],
     "destination": [
      "obj-419",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-420",
      0
     ],
     "destination": [
      "obj-416",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-422",
      0
     ],
     "destination": [
      "obj-423",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-423",
      0
     ],
     "destination": [
      "obj-424",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-424",
      0
     ],
     "destination": [
      "obj-425",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-427",
      0
     ],
     "destination": [
      "obj-428",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-428",
      0
     ],
     "destination": [
      "obj-429",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-429",
      0
     ],
     "destination": [
      "obj-430",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-431",
      0
     ],
     "destination": [
      "obj-427",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-433",
      0
     ],
     "destination": [
      "obj-434",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-434",
      0
     ],
     "destination": [
      "obj-435",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-435",
      0
     ],
     "destination": [
      "obj-436",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-438",
      0
     ],
     "destination": [
      "obj-439",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-439",
      0
     ],
     "destination": [
      "obj-440",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-440",
      0
     ],
     "destination": [
      "obj-441",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-443",
      0
     ],
     "destination": [
      "obj-444",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-444",
      0
     ],
     "destination": [
      "obj-445",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-445",
      0
     ],
     "destination": [
      "obj-446",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-448",
      0
     ],
     "destination": [
      "obj-449",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-449",
      0
     ],
     "destination": [
      "obj-450",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-450",
      0
     ],
     "destination": [
      "obj-451",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-453",
      0
     ],
     "destination": [
      "obj-454",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-454",
      0
     ],
     "destination": [
      "obj-455",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-455",
      0
     ],
     "destination": [
      "obj-456",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-457",
      0
     ],
     "destination": [
      "obj-453",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-459",
      0
     ],
     "destination": [
      "obj-460",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-461",
      0
     ],
     "destination": [
      "obj-462",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-463",
      0
     ],
     "destination": [
      "obj-464",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-465",
      0
     ],
     "destination": [
      "obj-466",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-467",
      0
     ],
     "destination": [
      "obj-468",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-469",
      0
     ],
     "destination": [
      "obj-470",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-471",
      0
     ],
     "destination": [
      "obj-472",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-473",
      0
     ],
     "destination": [
      "obj-474",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-475",
      0
     ],
     "destination": [
      "obj-476",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-477",
      0
     ],
     "destination": [
      "obj-478",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-479",
      0
     ],
     "destination": [
      "obj-480",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-483",
      0
     ],
     "destination": [
      "obj-484",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-484",
      0
     ],
     "destination": [
      "obj-485",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-485",
      0
     ],
     "destination": [
      "obj-486",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-488",
      0
     ],
     "destination": [
      "obj-489",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-489",
      0
     ],
     "destination": [
      "obj-490",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-490",
      0
     ],
     "destination": [
      "obj-491",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-493",
      0
     ],
     "destination": [
      "obj-494",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-494",
      0
     ],
     "destination": [
      "obj-495",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-495",
      0
     ],
     "destination": [
      "obj-496",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-498",
      0
     ],
     "destination": [
      "obj-499",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-499",
      0
     ],
     "destination": [
      "obj-500",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-500",
      0
     ],
     "destination": [
      "obj-501",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-503",
      0
     ],
     "destination": [
      "obj-504",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-504",
      0
     ],
     "destination": [
      "obj-505",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-505",
      0
     ],
     "destination": [
      "obj-506",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-508",
      0
     ],
     "destination": [
      "obj-509",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-509",
      0
     ],
     "destination": [
      "obj-510",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-510",
      0
     ],
     "destination": [
      "obj-511",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-513",
      0
     ],
     "destination": [
      "obj-514",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-514",
      0
     ],
     "destination": [
      "obj-515",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-515",
      0
     ],
     "destination": [
      "obj-516",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-518",
      0
     ],
     "destination": [
      "obj-519",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-519",
      0
     ],
     "destination": [
      "obj-520",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-520",
      0
     ],
     "destination": [
      "obj-521",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-523",
      0
     ],
     "destination": [
      "obj-524",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-524",
      0
     ],
     "destination": [
      "obj-525",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-525",
      0
     ],
     "destination": [
      "obj-526",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-528",
      0
     ],
     "destination": [
      "obj-529",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-529",
      0
     ],
     "destination": [
      "obj-530",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-530",
      0
     ],
     "destination": [
      "obj-531",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-533",
      0
     ],
     "destination": [
      "obj-534",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-534",
      0
     ],
     "destination": [
      "obj-535",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-535",
      0
     ],
     "destination": [
      "obj-536",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-538",
      0
     ],
     "destination": [
      "obj-539",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-539",
      0
     ],
     "destination": [
      "obj-540",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-540",
      0
     ],
     "destination": [
      "obj-541",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-543",
      0
     ],
     "destination": [
      "obj-544",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-545",
      0
     ],
     "destination": [
      "obj-546",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-547",
      0
     ],
     "destination": [
      "obj-548",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-549",
      0
     ],
     "destination": [
      "obj-550",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-551",
      0
     ],
     "destination": [
      "obj-552",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-553",
      0
     ],
     "destination": [
      "obj-554",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-555",
      0
     ],
     "destination": [
      "obj-556",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-557",
      0
     ],
     "destination": [
      "obj-558",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-559",
      0
     ],
     "destination": [
      "obj-560",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-561",
      0
     ],
     "destination": [
      "obj-562",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-563",
      0
     ],
     "destination": [
      "obj-564",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-565",
      0
     ],
     "destination": [
      "obj-566",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-567",
      0
     ],
     "destination": [
      "obj-568",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-569",
      0
     ],
     "destination": [
      "obj-570",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-571",
      0
     ],
     "destination": [
      "obj-572",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-573",
      0
     ],
     "destination": [
      "obj-574",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-575",
      0
     ],
     "destination": [
      "obj-576",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-577",
      0
     ],
     "destination": [
      "obj-578",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-579",
      0
     ],
     "destination": [
      "obj-580",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-581",
      0
     ],
     "destination": [
      "obj-582",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-585",
      0
     ],
     "destination": [
      "obj-586",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-586",
      0
     ],
     "destination": [
      "obj-587",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-587",
      0
     ],
     "destination": [
      "obj-588",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-590",
      0
     ],
     "destination": [
      "obj-591",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-591",
      0
     ],
     "destination": [
      "obj-592",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-592",
      0
     ],
     "destination": [
      "obj-593",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-596",
      0
     ],
     "destination": [
      "obj-597",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-597",
      0
     ],
     "destination": [
      "obj-598",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-598",
      0
     ],
     "destination": [
      "obj-599",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-601",
      0
     ],
     "destination": [
      "obj-602",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-602",
      0
     ],
     "destination": [
      "obj-603",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-603",
      0
     ],
     "destination": [
      "obj-604",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-606",
      0
     ],
     "destination": [
      "obj-607",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-607",
      0
     ],
     "destination": [
      "obj-608",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-608",
      0
     ],
     "destination": [
      "obj-609",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-611",
      0
     ],
     "destination": [
      "obj-612",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-612",
      0
     ],
     "destination": [
      "obj-613",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-613",
      0
     ],
     "destination": [
      "obj-614",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-618",
      0
     ],
     "destination": [
      "obj-619",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-619",
      0
     ],
     "destination": [
      "obj-620",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-621",
      0
     ],
     "destination": [
      "obj-620",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-623",
      0
     ],
     "destination": [
      "obj-624",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-624",
      0
     ],
     "destination": [
      "obj-625",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-626",
      0
     ],
     "destination": [
      "obj-625",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-628",
      0
     ],
     "destination": [
      "obj-629",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-629",
      0
     ],
     "destination": [
      "obj-630",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-631",
      0
     ],
     "destination": [
      "obj-630",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-633",
      0
     ],
     "destination": [
      "obj-634",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-634",
      0
     ],
     "destination": [
      "obj-635",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-636",
      0
     ],
     "destination": [
      "obj-635",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-638",
      0
     ],
     "destination": [
      "obj-639",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-639",
      0
     ],
     "destination": [
      "obj-640",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-641",
      0
     ],
     "destination": [
      "obj-640",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-643",
      0
     ],
     "destination": [
      "obj-644",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-644",
      0
     ],
     "destination": [
      "obj-645",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-646",
      0
     ],
     "destination": [
      "obj-645",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-648",
      0
     ],
     "destination": [
      "obj-649",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-649",
      0
     ],
     "destination": [
      "obj-650",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-651",
      0
     ],
     "destination": [
      "obj-650",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-653",
      0
     ],
     "destination": [
      "obj-654",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-654",
      0
     ],
     "destination": [
      "obj-655",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-656",
      0
     ],
     "destination": [
      "obj-655",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-658",
      0
     ],
     "destination": [
      "obj-659",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-659",
      0
     ],
     "destination": [
      "obj-660",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-661",
      0
     ],
     "destination": [
      "obj-660",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-663",
      0
     ],
     "destination": [
      "obj-667",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-667",
      0
     ],
     "destination": [
      "obj-664",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-664",
      0
     ],
     "destination": [
      "obj-665",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-666",
      0
     ],
     "destination": [
      "obj-665",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-669",
      0
     ],
     "destination": [
      "obj-670",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-670",
      0
     ],
     "destination": [
      "obj-671",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-672",
      0
     ],
     "destination": [
      "obj-671",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-674",
      0
     ],
     "destination": [
      "obj-678",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-678",
      0
     ],
     "destination": [
      "obj-675",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-675",
      0
     ],
     "destination": [
      "obj-676",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-677",
      0
     ],
     "destination": [
      "obj-676",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-680",
      0
     ],
     "destination": [
      "obj-684",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-684",
      0
     ],
     "destination": [
      "obj-681",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-681",
      0
     ],
     "destination": [
      "obj-682",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-683",
      0
     ],
     "destination": [
      "obj-682",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-686",
      0
     ],
     "destination": [
      "obj-690",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-690",
      0
     ],
     "destination": [
      "obj-687",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-687",
      0
     ],
     "destination": [
      "obj-688",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-689",
      0
     ],
     "destination": [
      "obj-688",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-692",
      0
     ],
     "destination": [
      "obj-696",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-696",
      0
     ],
     "destination": [
      "obj-693",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-693",
      0
     ],
     "destination": [
      "obj-694",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-695",
      0
     ],
     "destination": [
      "obj-694",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-698",
      0
     ],
     "destination": [
      "obj-699",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-699",
      0
     ],
     "destination": [
      "obj-700",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-701",
      0
     ],
     "destination": [
      "obj-700",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-703",
      0
     ],
     "destination": [
      "obj-704",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-704",
      0
     ],
     "destination": [
      "obj-705",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-706",
      0
     ],
     "destination": [
      "obj-705",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-708",
      0
     ],
     "destination": [
      "obj-709",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-709",
      0
     ],
     "destination": [
      "obj-710",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-711",
      0
     ],
     "destination": [
      "obj-710",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-713",
      0
     ],
     "destination": [
      "obj-714",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-714",
      0
     ],
     "destination": [
      "obj-715",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-716",
      0
     ],
     "destination": [
      "obj-715",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-718",
      0
     ],
     "destination": [
      "obj-719",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-719",
      0
     ],
     "destination": [
      "obj-720",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-721",
      0
     ],
     "destination": [
      "obj-720",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-723",
      0
     ],
     "destination": [
      "obj-724",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-724",
      0
     ],
     "destination": [
      "obj-725",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-726",
      0
     ],
     "destination": [
      "obj-725",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-728",
      0
     ],
     "destination": [
      "obj-729",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-729",
      0
     ],
     "destination": [
      "obj-730",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-731",
      0
     ],
     "destination": [
      "obj-730",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-733",
      0
     ],
     "destination": [
      "obj-734",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-734",
      0
     ],
     "destination": [
      "obj-735",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-736",
      0
     ],
     "destination": [
      "obj-735",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-738",
      0
     ],
     "destination": [
      "obj-739",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-739",
      0
     ],
     "destination": [
      "obj-740",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-741",
      0
     ],
     "destination": [
      "obj-740",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-743",
      0
     ],
     "destination": [
      "obj-744",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-744",
      0
     ],
     "destination": [
      "obj-745",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-746",
      0
     ],
     "destination": [
      "obj-745",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-748",
      0
     ],
     "destination": [
      "obj-749",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-749",
      0
     ],
     "destination": [
      "obj-750",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-751",
      0
     ],
     "destination": [
      "obj-750",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-753",
      0
     ],
     "destination": [
      "obj-754",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-754",
      0
     ],
     "destination": [
      "obj-755",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-756",
      0
     ],
     "destination": [
      "obj-755",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-758",
      0
     ],
     "destination": [
      "obj-759",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-759",
      0
     ],
     "destination": [
      "obj-760",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-761",
      0
     ],
     "destination": [
      "obj-760",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-763",
      0
     ],
     "destination": [
      "obj-764",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-764",
      0
     ],
     "destination": [
      "obj-765",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-766",
      0
     ],
     "destination": [
      "obj-765",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-768",
      0
     ],
     "destination": [
      "obj-769",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-769",
      0
     ],
     "destination": [
      "obj-770",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-771",
      0
     ],
     "destination": [
      "obj-770",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-773",
      0
     ],
     "destination": [
      "obj-774",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-774",
      0
     ],
     "destination": [
      "obj-775",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-776",
      0
     ],
     "destination": [
      "obj-775",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-778",
      0
     ],
     "destination": [
      "obj-782",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-782",
      0
     ],
     "destination": [
      "obj-779",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-779",
      0
     ],
     "destination": [
      "obj-780",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-781",
      0
     ],
     "destination": [
      "obj-780",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-784",
      0
     ],
     "destination": [
      "obj-788",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-788",
      0
     ],
     "destination": [
      "obj-785",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-785",
      0
     ],
     "destination": [
      "obj-786",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-787",
      0
     ],
     "destination": [
      "obj-786",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-790",
      0
     ],
     "destination": [
      "obj-791",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-791",
      0
     ],
     "destination": [
      "obj-792",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-793",
      0
     ],
     "destination": [
      "obj-792",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-795",
      0
     ],
     "destination": [
      "obj-796",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-796",
      0
     ],
     "destination": [
      "obj-797",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-798",
      0
     ],
     "destination": [
      "obj-797",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-800",
      0
     ],
     "destination": [
      "obj-801",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-801",
      0
     ],
     "destination": [
      "obj-802",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-803",
      0
     ],
     "destination": [
      "obj-802",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-805",
      0
     ],
     "destination": [
      "obj-806",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-806",
      0
     ],
     "destination": [
      "obj-807",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-808",
      0
     ],
     "destination": [
      "obj-807",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-810",
      0
     ],
     "destination": [
      "obj-811",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-811",
      0
     ],
     "destination": [
      "obj-812",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-813",
      0
     ],
     "destination": [
      "obj-812",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-815",
      0
     ],
     "destination": [
      "obj-816",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-816",
      0
     ],
     "destination": [
      "obj-817",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-818",
      0
     ],
     "destination": [
      "obj-817",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-820",
      0
     ],
     "destination": [
      "obj-821",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-821",
      0
     ],
     "destination": [
      "obj-822",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-823",
      0
     ],
     "destination": [
      "obj-822",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-825",
      0
     ],
     "destination": [
      "obj-829",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-829",
      0
     ],
     "destination": [
      "obj-826",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-826",
      0
     ],
     "destination": [
      "obj-827",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-828",
      0
     ],
     "destination": [
      "obj-827",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-831",
      0
     ],
     "destination": [
      "obj-832",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-832",
      0
     ],
     "destination": [
      "obj-833",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-834",
      0
     ],
     "destination": [
      "obj-833",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-836",
      0
     ],
     "destination": [
      "obj-837",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-837",
      0
     ],
     "destination": [
      "obj-838",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-839",
      0
     ],
     "destination": [
      "obj-838",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-841",
      0
     ],
     "destination": [
      "obj-842",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-842",
      0
     ],
     "destination": [
      "obj-843",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-844",
      0
     ],
     "destination": [
      "obj-843",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-846",
      0
     ],
     "destination": [
      "obj-847",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-847",
      0
     ],
     "destination": [
      "obj-848",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-849",
      0
     ],
     "destination": [
      "obj-848",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-851",
      0
     ],
     "destination": [
      "obj-852",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-852",
      0
     ],
     "destination": [
      "obj-853",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-854",
      0
     ],
     "destination": [
      "obj-853",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-856",
      0
     ],
     "destination": [
      "obj-857",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-857",
      0
     ],
     "destination": [
      "obj-858",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-859",
      0
     ],
     "destination": [
      "obj-858",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-861",
      0
     ],
     "destination": [
      "obj-862",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-862",
      0
     ],
     "destination": [
      "obj-863",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-864",
      0
     ],
     "destination": [
      "obj-863",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-866",
      0
     ],
     "destination": [
      "obj-867",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-867",
      0
     ],
     "destination": [
      "obj-868",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-869",
      0
     ],
     "destination": [
      "obj-868",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-871",
      0
     ],
     "destination": [
      "obj-872",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-872",
      0
     ],
     "destination": [
      "obj-873",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-874",
      0
     ],
     "destination": [
      "obj-873",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-876",
      0
     ],
     "destination": [
      "obj-877",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-877",
      0
     ],
     "destination": [
      "obj-878",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-879",
      0
     ],
     "destination": [
      "obj-878",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-881",
      0
     ],
     "destination": [
      "obj-882",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-882",
      0
     ],
     "destination": [
      "obj-883",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-884",
      0
     ],
     "destination": [
      "obj-883",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-886",
      0
     ],
     "destination": [
      "obj-887",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-887",
      0
     ],
     "destination": [
      "obj-888",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-889",
      0
     ],
     "destination": [
      "obj-888",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-891",
      0
     ],
     "destination": [
      "obj-892",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-892",
      0
     ],
     "destination": [
      "obj-893",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-894",
      0
     ],
     "destination": [
      "obj-893",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-896",
      0
     ],
     "destination": [
      "obj-900",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-900",
      0
     ],
     "destination": [
      "obj-897",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-897",
      0
     ],
     "destination": [
      "obj-898",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-899",
      0
     ],
     "destination": [
      "obj-898",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-902",
      0
     ],
     "destination": [
      "obj-903",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-903",
      0
     ],
     "destination": [
      "obj-904",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-905",
      0
     ],
     "destination": [
      "obj-904",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-907",
      0
     ],
     "destination": [
      "obj-908",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-908",
      0
     ],
     "destination": [
      "obj-909",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-910",
      0
     ],
     "destination": [
      "obj-909",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-912",
      0
     ],
     "destination": [
      "obj-913",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-913",
      0
     ],
     "destination": [
      "obj-914",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-915",
      0
     ],
     "destination": [
      "obj-914",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-917",
      0
     ],
     "destination": [
      "obj-918",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-918",
      0
     ],
     "destination": [
      "obj-919",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-920",
      0
     ],
     "destination": [
      "obj-919",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-922",
      0
     ],
     "destination": [
      "obj-923",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-923",
      0
     ],
     "destination": [
      "obj-924",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-925",
      0
     ],
     "destination": [
      "obj-924",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-927",
      0
     ],
     "destination": [
      "obj-928",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-928",
      0
     ],
     "destination": [
      "obj-929",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-930",
      0
     ],
     "destination": [
      "obj-929",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-932",
      0
     ],
     "destination": [
      "obj-933",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-933",
      0
     ],
     "destination": [
      "obj-934",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-935",
      0
     ],
     "destination": [
      "obj-934",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-937",
      0
     ],
     "destination": [
      "obj-938",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-938",
      0
     ],
     "destination": [
      "obj-939",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-940",
      0
     ],
     "destination": [
      "obj-939",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-942",
      0
     ],
     "destination": [
      "obj-943",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-943",
      0
     ],
     "destination": [
      "obj-944",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-945",
      0
     ],
     "destination": [
      "obj-944",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-947",
      0
     ],
     "destination": [
      "obj-948",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-948",
      0
     ],
     "destination": [
      "obj-949",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-950",
      0
     ],
     "destination": [
      "obj-949",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-952",
      0
     ],
     "destination": [
      "obj-953",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-953",
      0
     ],
     "destination": [
      "obj-954",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-955",
      0
     ],
     "destination": [
      "obj-954",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-957",
      0
     ],
     "destination": [
      "obj-958",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-958",
      0
     ],
     "destination": [
      "obj-959",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-960",
      0
     ],
     "destination": [
      "obj-959",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-962",
      0
     ],
     "destination": [
      "obj-963",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-963",
      0
     ],
     "destination": [
      "obj-964",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-965",
      0
     ],
     "destination": [
      "obj-964",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-967",
      0
     ],
     "destination": [
      "obj-971",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-971",
      0
     ],
     "destination": [
      "obj-968",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-968",
      0
     ],
     "destination": [
      "obj-969",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-970",
      0
     ],
     "destination": [
      "obj-969",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-973",
      0
     ],
     "destination": [
      "obj-974",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-974",
      0
     ],
     "destination": [
      "obj-975",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-976",
      0
     ],
     "destination": [
      "obj-975",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-978",
      0
     ],
     "destination": [
      "obj-979",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-979",
      0
     ],
     "destination": [
      "obj-980",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-981",
      0
     ],
     "destination": [
      "obj-980",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-983",
      0
     ],
     "destination": [
      "obj-984",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-984",
      0
     ],
     "destination": [
      "obj-985",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-986",
      0
     ],
     "destination": [
      "obj-985",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-988",
      0
     ],
     "destination": [
      "obj-989",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-989",
      0
     ],
     "destination": [
      "obj-990",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-991",
      0
     ],
     "destination": [
      "obj-990",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-993",
      0
     ],
     "destination": [
      "obj-997",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-997",
      0
     ],
     "destination": [
      "obj-994",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-994",
      0
     ],
     "destination": [
      "obj-995",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-996",
      0
     ],
     "destination": [
      "obj-995",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-999",
      0
     ],
     "destination": [
      "obj-1000",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1002",
      0
     ],
     "destination": [
      "obj-1003",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1003",
      0
     ],
     "destination": [
      "obj-1004",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1004",
      0
     ],
     "destination": [
      "obj-1005",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1007",
      0
     ],
     "destination": [
      "obj-1008",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1008",
      0
     ],
     "destination": [
      "obj-1009",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1009",
      0
     ],
     "destination": [
      "obj-1010",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1012",
      0
     ],
     "destination": [
      "obj-1013",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1013",
      0
     ],
     "destination": [
      "obj-1014",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1014",
      0
     ],
     "destination": [
      "obj-1015",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1017",
      0
     ],
     "destination": [
      "obj-1018",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1018",
      0
     ],
     "destination": [
      "obj-1019",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1019",
      0
     ],
     "destination": [
      "obj-1020",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1022",
      0
     ],
     "destination": [
      "obj-1023",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1023",
      0
     ],
     "destination": [
      "obj-1024",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1024",
      0
     ],
     "destination": [
      "obj-1025",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1027",
      0
     ],
     "destination": [
      "obj-1028",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1028",
      0
     ],
     "destination": [
      "obj-1029",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1029",
      0
     ],
     "destination": [
      "obj-1030",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1032",
      0
     ],
     "destination": [
      "obj-1033",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1033",
      0
     ],
     "destination": [
      "obj-1034",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1034",
      0
     ],
     "destination": [
      "obj-1035",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1037",
      0
     ],
     "destination": [
      "obj-1038",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1038",
      0
     ],
     "destination": [
      "obj-1039",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1039",
      0
     ],
     "destination": [
      "obj-1040",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1042",
      0
     ],
     "destination": [
      "obj-1043",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1043",
      0
     ],
     "destination": [
      "obj-1044",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1044",
      0
     ],
     "destination": [
      "obj-1045",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1047",
      0
     ],
     "destination": [
      "obj-1048",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1048",
      0
     ],
     "destination": [
      "obj-1049",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1049",
      0
     ],
     "destination": [
      "obj-1050",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1050",
      0
     ],
     "destination": [
      "obj-1051",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1053",
      0
     ],
     "destination": [
      "obj-1054",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1054",
      0
     ],
     "destination": [
      "obj-1055",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1055",
      0
     ],
     "destination": [
      "obj-1056",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1058",
      0
     ],
     "destination": [
      "obj-1059",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1059",
      0
     ],
     "destination": [
      "obj-1060",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1060",
      0
     ],
     "destination": [
      "obj-1061",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1061",
      0
     ],
     "destination": [
      "obj-1062",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1064",
      0
     ],
     "destination": [
      "obj-1065",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1065",
      0
     ],
     "destination": [
      "obj-1066",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1066",
      0
     ],
     "destination": [
      "obj-1067",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1067",
      0
     ],
     "destination": [
      "obj-1068",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1070",
      0
     ],
     "destination": [
      "obj-1071",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1071",
      0
     ],
     "destination": [
      "obj-1072",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1072",
      0
     ],
     "destination": [
      "obj-1073",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1073",
      0
     ],
     "destination": [
      "obj-1074",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1076",
      0
     ],
     "destination": [
      "obj-1077",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1077",
      0
     ],
     "destination": [
      "obj-1078",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1078",
      0
     ],
     "destination": [
      "obj-1079",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1079",
      0
     ],
     "destination": [
      "obj-1080",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1082",
      0
     ],
     "destination": [
      "obj-1083",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1083",
      0
     ],
     "destination": [
      "obj-1084",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1084",
      0
     ],
     "destination": [
      "obj-1085",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1087",
      0
     ],
     "destination": [
      "obj-1088",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1088",
      0
     ],
     "destination": [
      "obj-1089",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1089",
      0
     ],
     "destination": [
      "obj-1090",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1092",
      0
     ],
     "destination": [
      "obj-1093",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1093",
      0
     ],
     "destination": [
      "obj-1094",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1094",
      0
     ],
     "destination": [
      "obj-1095",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1097",
      0
     ],
     "destination": [
      "obj-1098",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1098",
      0
     ],
     "destination": [
      "obj-1099",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1099",
      0
     ],
     "destination": [
      "obj-1100",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1102",
      0
     ],
     "destination": [
      "obj-1103",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1103",
      0
     ],
     "destination": [
      "obj-1104",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1104",
      0
     ],
     "destination": [
      "obj-1105",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1107",
      0
     ],
     "destination": [
      "obj-1108",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1108",
      0
     ],
     "destination": [
      "obj-1109",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1109",
      0
     ],
     "destination": [
      "obj-1110",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1112",
      0
     ],
     "destination": [
      "obj-1113",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1113",
      0
     ],
     "destination": [
      "obj-1114",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1114",
      0
     ],
     "destination": [
      "obj-1115",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1117",
      0
     ],
     "destination": [
      "obj-1118",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1118",
      0
     ],
     "destination": [
      "obj-1119",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1119",
      0
     ],
     "destination": [
      "obj-1120",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1122",
      0
     ],
     "destination": [
      "obj-1123",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1123",
      0
     ],
     "destination": [
      "obj-1124",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1124",
      0
     ],
     "destination": [
      "obj-1125",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1127",
      0
     ],
     "destination": [
      "obj-1128",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1128",
      0
     ],
     "destination": [
      "obj-1129",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1129",
      0
     ],
     "destination": [
      "obj-1130",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1132",
      0
     ],
     "destination": [
      "obj-1133",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1133",
      0
     ],
     "destination": [
      "obj-1134",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1134",
      0
     ],
     "destination": [
      "obj-1135",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1137",
      0
     ],
     "destination": [
      "obj-1138",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1138",
      0
     ],
     "destination": [
      "obj-1139",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1139",
      0
     ],
     "destination": [
      "obj-1140",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1142",
      0
     ],
     "destination": [
      "obj-1143",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1143",
      0
     ],
     "destination": [
      "obj-1144",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1144",
      0
     ],
     "destination": [
      "obj-1145",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1147",
      0
     ],
     "destination": [
      "obj-1148",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1148",
      0
     ],
     "destination": [
      "obj-1149",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1149",
      0
     ],
     "destination": [
      "obj-1150",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1152",
      0
     ],
     "destination": [
      "obj-1153",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1153",
      0
     ],
     "destination": [
      "obj-1154",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1154",
      0
     ],
     "destination": [
      "obj-1155",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1157",
      0
     ],
     "destination": [
      "obj-1158",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1158",
      0
     ],
     "destination": [
      "obj-1159",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1159",
      0
     ],
     "destination": [
      "obj-1160",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1162",
      0
     ],
     "destination": [
      "obj-1163",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1163",
      0
     ],
     "destination": [
      "obj-1164",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1164",
      0
     ],
     "destination": [
      "obj-1165",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1165",
      0
     ],
     "destination": [
      "obj-1166",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1168",
      0
     ],
     "destination": [
      "obj-1169",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1169",
      0
     ],
     "destination": [
      "obj-1170",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1170",
      0
     ],
     "destination": [
      "obj-1171",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1171",
      0
     ],
     "destination": [
      "obj-1172",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1174",
      0
     ],
     "destination": [
      "obj-1175",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1175",
      0
     ],
     "destination": [
      "obj-1176",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1176",
      0
     ],
     "destination": [
      "obj-1177",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1179",
      0
     ],
     "destination": [
      "obj-1180",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1180",
      0
     ],
     "destination": [
      "obj-1181",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1181",
      0
     ],
     "destination": [
      "obj-1182",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1184",
      0
     ],
     "destination": [
      "obj-1185",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1185",
      0
     ],
     "destination": [
      "obj-1186",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1186",
      0
     ],
     "destination": [
      "obj-1187",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1189",
      0
     ],
     "destination": [
      "obj-1190",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1190",
      0
     ],
     "destination": [
      "obj-1191",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1191",
      0
     ],
     "destination": [
      "obj-1192",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1194",
      0
     ],
     "destination": [
      "obj-1195",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1195",
      0
     ],
     "destination": [
      "obj-1196",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1196",
      0
     ],
     "destination": [
      "obj-1197",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1199",
      0
     ],
     "destination": [
      "obj-1200",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1200",
      0
     ],
     "destination": [
      "obj-1201",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1201",
      0
     ],
     "destination": [
      "obj-1202",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1204",
      0
     ],
     "destination": [
      "obj-1205",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1205",
      0
     ],
     "destination": [
      "obj-1206",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1206",
      0
     ],
     "destination": [
      "obj-1207",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1209",
      0
     ],
     "destination": [
      "obj-1210",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1210",
      0
     ],
     "destination": [
      "obj-1211",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1211",
      0
     ],
     "destination": [
      "obj-1212",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1212",
      0
     ],
     "destination": [
      "obj-1213",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1215",
      0
     ],
     "destination": [
      "obj-1216",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1216",
      0
     ],
     "destination": [
      "obj-1217",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1217",
      0
     ],
     "destination": [
      "obj-1218",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1220",
      0
     ],
     "destination": [
      "obj-1221",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1221",
      0
     ],
     "destination": [
      "obj-1222",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1222",
      0
     ],
     "destination": [
      "obj-1223",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1225",
      0
     ],
     "destination": [
      "obj-1226",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1226",
      0
     ],
     "destination": [
      "obj-1227",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1227",
      0
     ],
     "destination": [
      "obj-1228",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1230",
      0
     ],
     "destination": [
      "obj-1231",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1231",
      0
     ],
     "destination": [
      "obj-1232",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1232",
      0
     ],
     "destination": [
      "obj-1233",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1235",
      0
     ],
     "destination": [
      "obj-1236",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1236",
      0
     ],
     "destination": [
      "obj-1237",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1237",
      0
     ],
     "destination": [
      "obj-1238",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1240",
      0
     ],
     "destination": [
      "obj-1241",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1241",
      0
     ],
     "destination": [
      "obj-1242",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1242",
      0
     ],
     "destination": [
      "obj-1243",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1245",
      0
     ],
     "destination": [
      "obj-1246",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1246",
      0
     ],
     "destination": [
      "obj-1247",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1247",
      0
     ],
     "destination": [
      "obj-1248",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1250",
      0
     ],
     "destination": [
      "obj-1251",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1251",
      0
     ],
     "destination": [
      "obj-1252",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1252",
      0
     ],
     "destination": [
      "obj-1253",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1255",
      0
     ],
     "destination": [
      "obj-1256",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1256",
      0
     ],
     "destination": [
      "obj-1257",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1257",
      0
     ],
     "destination": [
      "obj-1258",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1260",
      0
     ],
     "destination": [
      "obj-1261",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1261",
      0
     ],
     "destination": [
      "obj-1262",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1262",
      0
     ],
     "destination": [
      "obj-1263",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1265",
      0
     ],
     "destination": [
      "obj-1266",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1266",
      0
     ],
     "destination": [
      "obj-1267",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1267",
      0
     ],
     "destination": [
      "obj-1268",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1270",
      0
     ],
     "destination": [
      "obj-1271",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1271",
      0
     ],
     "destination": [
      "obj-1272",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1272",
      0
     ],
     "destination": [
      "obj-1273",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1275",
      0
     ],
     "destination": [
      "obj-1276",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1276",
      0
     ],
     "destination": [
      "obj-1277",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1277",
      0
     ],
     "destination": [
      "obj-1278",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1280",
      0
     ],
     "destination": [
      "obj-1281",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1281",
      0
     ],
     "destination": [
      "obj-1282",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1282",
      0
     ],
     "destination": [
      "obj-1283",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1283",
      0
     ],
     "destination": [
      "obj-1284",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1286",
      0
     ],
     "destination": [
      "obj-1287",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1287",
      0
     ],
     "destination": [
      "obj-1288",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1288",
      0
     ],
     "destination": [
      "obj-1289",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1291",
      0
     ],
     "destination": [
      "obj-1292",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1292",
      0
     ],
     "destination": [
      "obj-1293",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1293",
      0
     ],
     "destination": [
      "obj-1294",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1296",
      0
     ],
     "destination": [
      "obj-1297",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1297",
      0
     ],
     "destination": [
      "obj-1298",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1298",
      0
     ],
     "destination": [
      "obj-1299",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1301",
      0
     ],
     "destination": [
      "obj-1302",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1302",
      0
     ],
     "destination": [
      "obj-1303",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1303",
      0
     ],
     "destination": [
      "obj-1304",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1306",
      0
     ],
     "destination": [
      "obj-1307",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1307",
      0
     ],
     "destination": [
      "obj-1308",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1308",
      0
     ],
     "destination": [
      "obj-1309",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1311",
      0
     ],
     "destination": [
      "obj-1312",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1312",
      0
     ],
     "destination": [
      "obj-1313",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1313",
      0
     ],
     "destination": [
      "obj-1314",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1316",
      0
     ],
     "destination": [
      "obj-1317",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1317",
      0
     ],
     "destination": [
      "obj-1318",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1318",
      0
     ],
     "destination": [
      "obj-1319",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1321",
      0
     ],
     "destination": [
      "obj-1322",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1322",
      0
     ],
     "destination": [
      "obj-1323",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1323",
      0
     ],
     "destination": [
      "obj-1324",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1326",
      0
     ],
     "destination": [
      "obj-1327",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1327",
      0
     ],
     "destination": [
      "obj-1328",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1328",
      0
     ],
     "destination": [
      "obj-1329",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1331",
      0
     ],
     "destination": [
      "obj-1332",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1332",
      0
     ],
     "destination": [
      "obj-1333",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1333",
      0
     ],
     "destination": [
      "obj-1334",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1336",
      0
     ],
     "destination": [
      "obj-1337",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1337",
      0
     ],
     "destination": [
      "obj-1338",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1338",
      0
     ],
     "destination": [
      "obj-1339",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1341",
      0
     ],
     "destination": [
      "obj-1342",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1342",
      0
     ],
     "destination": [
      "obj-1343",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1343",
      0
     ],
     "destination": [
      "obj-1344",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1346",
      0
     ],
     "destination": [
      "obj-1347",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1347",
      0
     ],
     "destination": [
      "obj-1348",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1348",
      0
     ],
     "destination": [
      "obj-1349",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1351",
      0
     ],
     "destination": [
      "obj-1352",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1352",
      0
     ],
     "destination": [
      "obj-1353",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1353",
      0
     ],
     "destination": [
      "obj-1354",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1354",
      0
     ],
     "destination": [
      "obj-1355",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1357",
      0
     ],
     "destination": [
      "obj-1358",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1358",
      0
     ],
     "destination": [
      "obj-1359",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1359",
      0
     ],
     "destination": [
      "obj-1360",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1362",
      0
     ],
     "destination": [
      "obj-1363",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1363",
      0
     ],
     "destination": [
      "obj-1364",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1364",
      0
     ],
     "destination": [
      "obj-1365",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1367",
      0
     ],
     "destination": [
      "obj-1368",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1368",
      0
     ],
     "destination": [
      "obj-1369",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1369",
      0
     ],
     "destination": [
      "obj-1370",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1372",
      0
     ],
     "destination": [
      "obj-1373",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1373",
      0
     ],
     "destination": [
      "obj-1374",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1374",
      0
     ],
     "destination": [
      "obj-1375",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1377",
      0
     ],
     "destination": [
      "obj-1378",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1378",
      0
     ],
     "destination": [
      "obj-1379",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1379",
      0
     ],
     "destination": [
      "obj-1380",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1380",
      0
     ],
     "destination": [
      "obj-1381",
      0
     ]
    }
   }
  ],
  "dependency_cache": [],
  "autosave": 0
 }
}