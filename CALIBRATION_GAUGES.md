# 3D-printed wooden-thread calibration gauges

The first-stage kit narrows the unknown geometry without screwing a tight test part onto fragile wood. Source: [`wooden_thread_calibration_gauges.scad`](wooden_thread_calibration_gauges.scad).

Every calibration model is exported as one STL per gauge:

- `stl/calibration/forks/` — 9 individual diameter forks
- `stl/calibration/pitch-combs/` — 13 individual pitch combs

Import only the gauges you want and use the slicer's auto-arrange function. Merged multi-gauge STL plates are intentionally not included.

## Diameter forks

Choose individual files from `stl/calibration/forks/` and print them flat with labels upward. The set covers 20–28 mm in 1 mm steps.

Lay the fork **flat and horizontal, parallel to the tabletop**, with its label facing upward. At a mid-height crest, slide the open mouth horizontally around the peg and stop at resistance—never snap, bend, or force it. Photograph this from above so the circular seat and peg cross-section are visible. At several crest levels, record:

- Smallest fork that passes freely
- Largest fork that does not pass
- Any locations where the result changes

A fork **passes** when the peg enters the circular seat with no bending, spreading, or pressure. If only the flared tips enter, that is not a pass. Start with the largest fork and work downward. The flat face must remain parallel to the tabletop; standing the fork vertically against the thread profile does **not** measure diameter.

The circular seat measures the outside crest envelope, so this primarily bounds **major diameter**.

## Pitch combs

Choose individual files from `stl/calibration/pitch-combs/` and print them flat with labels upward. The set covers 3.50–6.50 mm in 0.25 mm steps.

Labels use the compact form `P5`, meaning 5 mm pitch, so every character remains supported by the comb body.

![Hold the pitch comb vertically so all repeated teeth align with the wooden thread](docs/images/use-pitch-comb.png)

Hold a comb lightly against a clear side of the peg, parallel to its axis. The correct pitch should nest against six repeated turns simultaneously. Do not choose a comb from a single matching groove. Photograph the best match and the adjacent smaller/larger candidates in place.

Start with 5.00 mm, then compare the neighboring 4.75 and 5.25 mm combs. A good match touches repeatedly from top to bottom without the alignment progressively drifting. Small gaps caused by damaged wood are acceptable; steadily increasing misalignment means the pitch is wrong. Do not tilt the comb to manufacture a match.

The comb profile uses the current approximate 3 mm thread depth and 1.8 mm crest width. Those values affect how deeply it nests, but the repeated alignment still identifies pitch.

## Printing

- PLA or PLA+, 0.20 mm layers
- 3 perimeters
- No support
- Avoid elephant-foot expansion into the fork openings; use slicer compensation if available
- Confirm labels face upward in the slicer

These are coarse go/no-go gauges, not precision instruments. Once you send the fork bounds and best pitch, a smaller second-stage matrix of threaded rings can vary major diameter, minor diameter, crest/root width, and clearance around the observed values.
