# Second-stage threaded trial rings

Every file under `stl/trial-rings/` contains exactly one labeled ring. All rings use the provisional measured profile unless the filename says otherwise:

```text
major diameter: 22.5 mm
minor diameter: 18.0 mm
crest width:    1.9 mm
root width:     1.1 mm
right-hand thread
```

The rings are 14 mm tall—slightly more than two turns—and have a 45° entry chamfer. Files under `stl/trial-rings-top-down/` are already exported **top-down**: the original model's top face is on the build plate, the chamfered thread entry faces upward, and the side label is inverted together with the ring. Use PLA/PLA+, 0.20 mm layers, three perimeters, slow internal walls, and elephant-foot compensation if available.

## 1. Pitch first

Folder: `stl/trial-rings/01-pitch/`

These seven rings use a deliberately loose 0.8 mm radial clearance. Begin with `P6.35`, then compare adjacent values. A pitch match should advance for at least two turns with consistent effort. A wrong pitch usually starts and then binds progressively. Do not force a ring onto the wood.

Report the pitch that travels farthest and whether its smaller/larger neighbor binds sooner.

## 2. Clearance second

Folder: `stl/trial-rings/02-clearance/`

Use these only after confirming that 6.35 mm is the best pitch. Start with `C0.90` and work downward. Select the smallest clearance that screws on smoothly without scraping or requiring force.

`C0.30` means 0.30 mm radial clearance per side, or 0.60 mm added cavity diameter.

## 3. Core-diameter check

Folder: `stl/trial-rings/03-core/`

The nominal C0.60 ring already uses an 18.0 mm minor/core diameter. The `M17.5` and `M18.5` rings vary only that measurement. If changing the core diameter materially improves fit, report which one; otherwise keep 18.0 mm.

Stop immediately if a ring sheds wood dust, catches damaged fibers, or requires leverage. The objective is a repeatable fit, not the tightest possible ring.

## Recommended current set: chamfered, normal orientation

Folder: `stl/trial-rings-chamfered/`

These are the current recommended files. Print them in their supplied normal orientation: the 3 mm chamfered entry is on the build plate, and the label is on the vertical side. The larger chamfer has proven sufficient, so no top-down rotation is needed.

## 4. Oversize starter rings

Folder: `stl/trial-rings-top-down/04-oversize-starter/`

Use this set if none of the original rings can get past the deformed top thread. Rings `O1.00` through `O2.50` use that much radial clearance per side and a larger 3 mm entry chamfer. Start with the largest (`O2.50`) and work downward. The oversized chamfer should pass the damaged crest before the regular internal thread begins.

`L1.50` is a deliberately loose **left-hand** diagnostic. Try it only without force. If it advances while the right-hand `O1.50` does not, the peg is left-hand and the main generator direction must be changed.

## 5. Pitch with successful starter clearance

Folder: `stl/trial-rings-top-down/05-pitch-oversize/`

This set keeps the successful 1.50 mm radial clearance and 3 mm entry chamfer, while varying only pitch from 6.20 to 6.50 mm. Start with `P6.35`. Compare how far each ring advances and whether resistance increases with every turn. The best pitch should remain consistent after passing the deformed top section.
