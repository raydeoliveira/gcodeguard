; Relative extrusion (M83) is selected before absolute positioning (G90).
; Marlin 2.x switches the extruder back to absolute on G90 and feeds 1 mm in total;
; Marlin 1.x, Prusa firmware, Klipper and RepRapFirmware keep it relative and feed 3 mm.
M140 S60
M104 S200
G28
M190 S60
M109 S200
M83
G90
G1 X10 Y10 Z0.2 F3000
G1 X30 E1 F1200
G1 X50 E1
G1 X70 E1
M104 S0
M140 S0
M84
