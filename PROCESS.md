# Reconstructing an irregular wooden thread: complete process log

This document records how the photographed wooden furniture thread was measured indirectly, modeled, calibrated by printing, and developed into a 70 mm decorative cap. It includes mistakes and rejected approaches because those decisions are useful when repeating the work or adapting it to a different irregular thread.

The current generator is [`wooden_thread_sleeve.scad`](wooden_thread_sleeve.scad). The reusable physical-gauge source is [`wooden_thread_calibration_gauges.scad`](wooden_thread_calibration_gauges.scad).

## 1. Objective and constraints

The object was an old, coarse wooden male thread attached to furniture. It was visibly irregular and damaged near the exposed top turn. The desired part was a 3D-printed female sleeve/cap that could screw on without damaging the wood, eventually using a decorative 70 × 70 mm exterior based on a photographed wooden knob.

Important constraints:

- No assumption that the thread followed ISO, metric, ACME, or another standard.
- The wooden peg could not conveniently be placed in a conventional measuring setup.
- Photographs had perspective and shadows in the roots.
- The wood varied from turn to turn.
- A technically exact but tight nominal match was less useful than a safe, repeatable printed fit.
- Every STL needed to be manifold and, for gauges, contain one model per file.
- The final printer context was a Creality K1 Max with a 0.4 mm nozzle.

## 2. Thread model chosen

We modeled a custom trapezoidal thread instead of fitting a standard thread designation.

The five physical profile values are:

```text
major_diameter  crest-to-crest diameter
minor_diameter  root-to-root/core diameter
pitch           axial travel per turn
crest_width     high flat measured parallel to the peg axis
root_width      low flat measured parallel to the peg axis
```

The internal cavity is constructed from:

1. A cylinder at `minor_radius`.
2. A swept helical trapezoidal ridge extending to `major_radius`.
3. A 45° entry chamfer.

The ridge's outer flat is `crest_width`. Its base is `pitch - root_width`. This preserves the measured trapezoidal character rather than substituting a triangular ISO profile.

Clearance is radial and applied once per side:

```text
cavity major diameter = major_diameter + 2 × radial_clearance
cavity minor diameter = minor_diameter + 2 × radial_clearance
```

This distinction remained important throughout the project: measurements describe the wood; clearance describes the desired printed fit.

## 3. Initial photographic evidence

The first two photographs provided a clear side view and an angled view. They established:

- Approximately five visible coarse turns.
- Flat or blunt crests rather than sharp triangular peaks.
- Deep, irregular roots.
- Significant wear and deformation at the topmost turn.
- A likely right-hand thread, later supported by successful right-hand trial parts.

Photographs alone could give reasonable ratios but not trustworthy absolute scale. In particular, root shadows made the minor diameter less certain than the major diameter or pitch.

### General lesson

Use photographs to understand profile type, irregularity, thread hand, and approximate ratios. Use a known physical reference or printed go/no-go gauges for absolute scale.

## 4. Documentation-image attempt

The first project-local SVG diagrams were technically deterministic but not sufficiently readable or useful. A later external image model produced a clearer combined PNG poster, which was split into three focused images for the README.

This did not affect geometry, but it produced two process lessons:

- Technical labels are more useful when diagrams are reviewed at the exact README display width.
- Generated imagery should not be trusted as dimensional evidence. It is explanatory only.

The later gauge-usage illustrations also introduced an important error: the diameter fork was shown vertically. That orientation does not measure the cross-sectional diameter of a vertical peg. The written instructions were subsequently corrected.

## 5. First-stage physical gauges

We created two kinds of 3D-printed gauges.

### 5.1 Diameter forks

Open U-shaped go/no-go forks covered 20–28 mm. The corrected geometry uses one continuous rectangular blank with a circular seat and tangent open throat. Earlier geometry used mismatched hull and subtraction centers, creating detached curved pieces. That version was rejected and every fork was regenerated as a connected genus-0 manifold.

Correct use:

- Keep the flat fork parallel to the tabletop.
- Slide it horizontally around a mid-height crest.
- Approach through the open mouth without bending or snapping the fork over the wood.
- A pass requires the peg to reach the circular seat freely.
- Repeat at several crest levels because the wood is irregular.

Incorrect use:

- Standing the fork vertically against the side silhouette. That compares the opening with axial thread features, not diameter.

Observed result:

```text
21 mm  did not fit
22 mm  fit tightly
23 mm  fit with a freer feel
```

Decision:

```text
major_diameter = 22.5 mm
estimated uncertainty ≈ ±0.4 mm
```

We kept `22.5` as the physical measurement and later adjusted fit with `radial_clearance` rather than inflating the measured diameter.

### 5.2 Pitch combs

Pitch combs covered 3.50–6.50 mm. Each comb exposed six repeated trapezoidal notches so accumulated alignment could be judged over several turns.

Design corrections:

- Full labels such as `3.5 mm pitch` extended beyond short comb bodies and created disconnected letters.
- Labels were shortened to forms such as `P3.5`.
- Every individual comb was regenerated and verified as genus 0.

Correct use:

- Hold the comb vertically, parallel to the peg axis.
- Align multiple repeated crests, not one convenient groove.
- Reject a candidate if alignment progressively drifts from top to bottom.
- Allow isolated gaps caused by damaged wood.
- Do not tilt the comb to manufacture a match.

Photographic comparison showed:

```text
P6.0   too small; cumulative misalignment
P6.25  good repeated alignment
P6.5   also locally plausible because the wood is irregular
```

Decision:

```text
pitch = 6.35 mm
observed local range ≈ 6.25–6.50 mm
```

This is an average intended to minimize accumulated error across the visible turns.

## 6. Inferring the remaining profile

With pitch providing scale in the close-up photographs, the side silhouette suggested a radial thread depth of approximately 2.2–2.4 mm per side.

Combining that with the 22.5 mm major diameter gave a minor diameter close to 18 mm:

```text
minor_diameter ≈ 22.5 - 2 × 2.25 = 18.0 mm
```

Axial crest/root proportions supported these provisional values:

```text
minor_diameter = 18.0 mm
crest_width    = 1.9 mm
root_width     = 1.1 mm
```

Confidence levels at this stage:

| Parameter | Value | Confidence | Basis |
|---|---:|---|---|
| Major diameter | 22.5 mm | High | Physical go/no-go forks |
| Pitch | 6.35 mm | Medium-high | Multi-turn comb photographs |
| Minor diameter | 18.0 mm | Medium | Scaled side profile and thread depth |
| Crest width | 1.9 mm | Medium | Scaled side profile |
| Root width | 1.1 mm | Medium-low | Shadowed roots and conservative choice |
| Thread hand | Right | Medium-high | Photographs and successful right-hand ring |

## 7. Trial-ring strategy and what failed

Initial rings varied pitch, clearance, and core diameter. They were 14 mm tall, slightly over two turns, so a wrong pitch would bind progressively rather than appearing acceptable after partial engagement.

The initial pitch rings used only 0.8 mm radial clearance. None fit. This did not prove the pitch was wrong because the topmost wooden turn was enlarged/deformed and prevented the rings from starting.

### Print-orientation detour

We tried moving labels between top, bottom, and side faces and exporting top-down rings to keep first-layer defects away from the entry thread.

Problems encountered:

- Face labels became confusing when models were flipped.
- Side labels could create small unsupported starts.
- Repeated mirrored/inverted label versions added complexity without improving the functional thread.
- The first-layer issue was better solved geometrically with a larger chamfer.

Decision:

- Stop using top-down rings as the recommended workflow.
- Print in normal orientation.
- Use a larger entry chamfer.
- Remove labels entirely from full-height functional prototypes.

Folders under `stl/trial-rings/` and `stl/trial-rings-top-down/` are historical experiments. The later `stl/trial-rings-chamfered/` branch is more representative, though the finished models no longer need labels.

## 8. Oversize starter rings and the decisive result

The oversize starter set held the profile and pitch at their provisional values while increasing radial clearance and entry chamfer:

```text
pitch = 6.35 mm
entry_chamfer = 3.0 mm
radial clearance candidates = 1.00–2.50 mm per side
```

The 3 mm chamfer successfully passed the damaged top turn. This proved the main obstruction had been thread entry, not necessarily pitch.

Observed result:

```text
C1.25 / O1.25  fit, but tightly
C1.50 / O1.50  fit normally and smoothly
```

Decision:

```text
radial_clearance = 1.50 mm per side
entry_chamfer    = 3.00 mm
```

This clearance is large in conventional machined-thread terms, but it is justified by the irregular wood, deformation, printer tolerances, and the requirement not to damage the original part.

The resulting nominal cavity diameters are:

```text
major cavity diameter = 22.5 + 2 × 1.5 = 25.5 mm
minor cavity diameter = 18.0 + 2 × 1.5 = 21.0 mm
chamfer mouth diameter = 25.5 + 2 × 3.0 = 31.5 mm
```

### General lesson

If no threaded gauge starts, do not immediately change pitch. Separate entry failure from steady-state thread failure by adding a generous lead-in and clearance first.

## 9. Full-height fit sleeve

Once O1.50 fit normally, we stopped expanding the test matrix and created a 36 mm-tall open sleeve:

```text
major_diameter   = 22.5
minor_diameter   = 18.0
pitch            = 6.35
crest_width      = 1.9
root_width       = 1.1
radial_clearance = 1.5
entry_chamfer    = 3.0
sleeve_height    = 36
end_style        = "open"
```

The sleeve covers approximately:

```text
36 / 6.35 ≈ 5.67 turns
```

User feedback: the full sleeve looked good. This was the strongest whole-thread validation before moving to decorative exteriors.

Recommended functional prototype:

[`stl/full-models/full-height-fit-sleeve-P6_35-C1_50.stl`](stl/full-models/full-height-fit-sleeve-P6_35-C1_50.stl)

## 10. Manifold-geometry corrections

Several geometry details were necessary for reliable OpenSCAD exports.

### 10.1 Helical side faces

The swept helical quads are not perfectly planar. Leaving them as quadrilaterals caused renderer-dependent triangulation. They were replaced by explicit triangle pairs.

### 10.2 Ridge/core overlap

The helical ridge initially met the minor-radius cylinder at an exactly coincident surface. This produced a non-manifold intermediate set and implausible topology. The hidden ridge base was moved inward by `epsilon`, creating genuine volumetric overlap.

### 10.3 Hex-to-round transition

The first custom polyhedron loft contained many collinear boundary vertices and triggered repair warnings. It was replaced by a convex hull between a thin hexagonal slice and a thin circular slice.

### 10.4 Label connectivity

Raised text begins slightly inside the supporting surface (`epsilon` overlap) so it belongs to the same component. Labels extending beyond a body were shortened or eliminated.

### 10.5 Validation rule

An STL was accepted only if:

- The file was non-empty.
- OpenSCAD completed successfully.
- The final object reported `Status: NoError`.
- Logs contained no conversion-failed, invalid-mesh, or non-manifold diagnostics.

The automated suite is [`tests/smoke.sh`](tests/smoke.sh).

## 11. Decorative exterior development

The first finished forms were a hex spherical cap and a simple cut-pole ball. The photographic reference, however, was fuller through the sides and flatter near the poles than a sphere.

### 11.1 Rejected sine/sphere-like profile

The first 70 × 70 mm body used a sine-based radius profile. It read visually as an egg or sphere and was rejected.

### 11.2 Superellipsoid interpretation

The desired form was described mathematically as approximately:

```text
x^n + y^n + z^n <= 1
```

For the rotational model, the profile uses the corresponding Lᵖ superellipse:

```text
(r / maximum_radius)^n + |t|^n = 1
```

The profile is remapped independently above and below the equator so it reaches explicit pole-flat radii while preserving exact final bounds.

Current exterior constants:

```text
ball_width              = 70 mm
ball_height             = 70 mm
ball_top_flat_radius    = 7 mm   (14 mm diameter)
ball_bottom_flat_radius = 19 mm  (38 mm diameter)
```

The bottom flat cannot simply copy the smaller neck in the wooden reference. The printed cap's chamfer mouth is 31.5 mm across, so a 38 mm bottom flat is required to preserve approximately 3 mm of material around the opening.

Exponent behavior:

| Exponent | Visual character |
|---:|---|
| 2 | Ellipsoid-like; softest shoulders |
| 2.5 | Intermediate candidate |
| 3 | Fuller sides, still rounded |
| 4 | Noticeably superellipsoidal |
| 5 | Approaching rounded-box character |
| 6 | Too square/full for the stated preference |
| 10 | Strong rounded-cylinder/box character; rejected |

The current candidate set is under [`stl/full-models/superellipsoid-variants/`](stl/full-models/superellipsoid-variants/). Exponent 2.5 was requested as the intermediate comparison; a final aesthetic selection had not yet been explicitly confirmed when this log was written.

## 12. Current best-known final parameters

These values reproduce the functional geometry that led to the successful full sleeve:

```scad
major_diameter = 22.5;
minor_diameter = 18.0;
pitch = 6.35;
crest_width = 1.9;
root_width = 1.1;

radial_clearance = 1.5;
thread_direction = "right";
entry_chamfer = 3.0;

sleeve_height = 40;       // gives 37 mm cavity depth with 3 mm cap thickness
cap_thickness = 3;

exterior_shape = "ball";
ball_width = 70;
ball_height = 70;
ball_top_flat_radius = 7;
ball_bottom_flat_radius = 19;
ball_exponent = 2.5;       // current intermediate aesthetic candidate
```

The closed cavity ceiling is:

```text
sleeve_height - cap_thickness = 40 - 3 = 37 mm
```

That exceeds the photographed usable thread height and leaves headroom so the cap should not bottom out on the damaged top.

## 13. Reproducing the current candidate

From the project root:

```sh
openscad \
  -o stl/full-models/rebuilt-70mm-x2_5-cap.stl \
  -D 'mode="sleeve"' \
  -D 'major_diameter=22.5' \
  -D 'minor_diameter=18' \
  -D 'pitch=6.35' \
  -D 'crest_width=1.9' \
  -D 'root_width=1.1' \
  -D 'radial_clearance=1.5' \
  -D 'sleeve_height=40' \
  -D 'wall_thickness=3' \
  -D 'exterior_shape="ball"' \
  -D 'thread_direction="right"' \
  -D 'end_style="closed"' \
  -D 'cap_style="flat"' \
  -D 'cap_thickness=3' \
  -D 'entry_chamfer=3' \
  -D 'ball_width=70' \
  -D 'ball_height=70' \
  -D 'ball_top_flat_radius=7' \
  -D 'ball_bottom_flat_radius=19' \
  -D 'ball_exponent=2.5' \
  wooden_thread_sleeve.scad
```

Then run:

```sh
./tests/smoke.sh
```

## 14. Printing guidance used

Starting point for the K1 Max and 0.4 mm nozzle:

- PLA or PLA+ for calibration and initial full-size fitting.
- Approximately 0.20 mm layers.
- At least three perimeters.
- Slow internal-thread walls.
- Elephant-foot compensation when available.
- 3 mm entry chamfer on the build plate for the normal-orientation models.
- Do not force a part onto old wood.
- Stop if wood dust, fiber catching, or progressively increasing resistance appears.
- For a closed cap, the flat 37 mm-deep cavity ceiling is a bridge. Tune bridging or use removable support.

## 15. Reusable decision tree

Use this sequence for another irregular threaded object.

### Stage A: classify before measuring

1. Photograph a clean side profile and several angled views.
2. Determine whether the profile is triangular, trapezoidal, rounded, or damaged.
3. Determine likely thread hand.
4. Count visible turns and estimate usable height.
5. Do not assume a standard thread until evidence supports it.

### Stage B: establish scale

1. Use a known reference in the same plane or print physical gauges.
2. Bound major diameter with go/no-go forks.
3. Match pitch across at least four or five intervals.
4. Use photographs for ratios only after one dimension provides scale.

### Stage C: separate measurements from fit

1. Record major, minor, pitch, crest width, and root width as physical estimates.
2. Record uncertainty and raw ranges.
3. Keep printer/fit compensation in a separate radial-clearance parameter.

### Stage D: isolate failure modes

If a ring does not start:

1. Increase entry chamfer.
2. Increase clearance temporarily.
3. Check thread hand.
4. Only then reconsider pitch.

If a ring starts but binds progressively:

1. Compare nearby pitch candidates.
2. Use a ring at least two turns tall.
3. Keep clearance constant while changing pitch.

If a ring advances consistently but feels tight everywhere:

1. Keep pitch fixed.
2. Increase radial clearance in small steps.

If a ring is loose at crests but binds in roots:

1. Keep major diameter and pitch fixed.
2. Adjust minor diameter or thread depth.

### Stage E: validate full engagement before decoration

1. Print an unlabeled, open, full-height sleeve.
2. Confirm it covers the entire usable thread with consistent effort.
3. Only then add a closed roof, dome, decorative exterior, or expensive material.

### Stage F: develop appearance independently

1. Freeze the validated cavity geometry.
2. Change only the exterior.
3. Export aesthetic variants with identical thread settings.
4. Compare renders before committing to large prints.
5. Ensure any bottom pole flat is large enough for the cavity mouth plus structural wall.

## 16. What to improve in a future repetition

- Print quarter-millimetre diameter forks around the first coarse bound instead of stopping at one-millimetre steps.
- Add a dedicated scale/reference feature to every calibration photograph.
- Photograph diameter forks from above in the correct horizontal orientation from the beginning.
- Avoid generated instructional images until the physical orientation has been independently checked.
- Use recessed or top-supported labels; avoid embossed vertical text on small test parts.
- Export one model per STL from the start.
- Introduce the larger entry chamfer earlier when the male thread has a visibly damaged first turn.
- Use a full-height open sleeve sooner once one short threaded ring fits normally.
- Keep historical experiments in a clearly marked archive folder so recommended artifacts are unambiguous.

## 17. Artifact status

Recommended or current:

- `wooden_thread_sleeve.scad`
- `wooden_thread_calibration_gauges.scad`
- `tests/smoke.sh`
- `stl/full-models/full-height-fit-sleeve-P6_35-C1_50.stl`
- `stl/full-models/superellipsoid-variants/70mm-superellipsoid-x2_5-cap-P6_35-C1_50.stl`
- Other x2–x5 variants for visual comparison

Historical or superseded:

- Initial 0.3–0.9 clearance trial rings
- Top-down/mirrored-label ring branches
- Exponent-6 and exponent-10 decorative variants if the softer appearance remains preferred
- The original sine-profile `70mm-cut-pole-ball-cap` exterior

Historical artifacts remain useful as evidence, but should not be treated as recommended print files.
