# Full-height models from the successful O1.50 fit

Both models use the current best geometry:

```text
major diameter:   22.5 mm
minor diameter:   18.0 mm
pitch:             6.35 mm
radial clearance:  1.50 mm per side
crest width:       1.9 mm
root width:        1.1 mm
thread direction:  right-hand
entry chamfer:      3.0 mm
```

## Print first

`stl/full-models/full-height-fit-sleeve-P6_35-C1_50.stl`

This is a 36 mm-tall open round sleeve covering about 5.7 turns. It has no label and no unsupported cap. Print with the chamfered entry on the build plate. After printing, approach the peg with that chamfered face. Stop if resistance increases progressively or the sleeve sheds wood dust.

## Print after the sleeve succeeds

`stl/full-models/full-hex-spherical-cap-P6_35-C1_50.stl`

This is the finished hex spherical cap. Its 40 mm body provides approximately 37 mm of internal threaded depth below the flat ceiling, leaving extra headroom above the photographed thread so the cap should not bottom out on the deformed top.

## 70 × 70 mm cut-pole ball cap

`stl/full-models/70mm-cut-pole-ball-cap-P6_35-C1_50.stl`

This version follows the supplied wooden-knob reference with a configurable superellipsoid exterior. Its final maximum width and overall height are both exactly 70 mm. The top flat is 14 mm across. The structural bottom flat is 38 mm across so the 31.5 mm chamfered cavity mouth retains approximately 3 mm of surrounding material. `ball_exponent=2` is elliptical; larger values such as 6 or 10 produce progressively fuller sides and sharper transitions into the pole flats.

The cavity provides approximately 37 mm of internal depth. Its flat ceiling is a bridge when printed entry-side down and may require tuned bridging or removable support.
