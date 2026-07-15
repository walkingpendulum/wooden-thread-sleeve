# Wooden-thread sleeve generator

For the complete reproducible case study—including measurements, print feedback, rejected approaches, final parameters, and a reusable decision tree—see [`PROCESS.md`](PROCESS.md).

An editable OpenSCAD model for making a measured female sleeve for a non-standard wooden thread. It can produce round or hex sleeves, open test rings, flat closed caps, and printable spherical caps. The thread is a swept, manifold trapezoid based on what you measure—it is **not** an ISO/metric thread.

> The defaults are examples, not measurements of the photographed peg. Measure your own peg and print the clearance rings before committing to a full cap.

![Annotated side and angled photographs showing where to measure the peg](docs/images/annotated-wooden-peg.png)

The uncropped, unmodified supplied photos and the original combined generated poster are retained in [`docs/images/source/`](docs/images/source/). The three focused PNGs used in this guide are non-destructive crops of that poster.

## Quick start

1. Open `wooden_thread_sleeve.scad` in OpenSCAD.
2. Replace the five peg measurements near the top: major diameter, minor diameter, pitch, crest width, and root width.
3. Set `mode = "test_rings"`, `end_style = "open"`, and `cap_style = "flat"`. Render with **F6**, export STL, and print all three rings.
4. Try the rings without forcing them. Put the winning value in `radial_clearance`.
5. Return to `mode = "sleeve"`, choose the body and cap, render again, then export STL.

All dimensions are millimetres. A radial clearance is applied once at each side: `0.5` enlarges both cavity radii by `0.5`, so each cavity diameter grows by exactly `1.0`.

![Exact thread cross-section and clearance arithmetic](docs/images/thread-profile-measurement.png)

## Measure the peg

Use digital calipers square to the peg axis. Gently close the jaws; crushing old wood makes a false small reading. For diameters, keep the caliper beam perpendicular to the axis and look from two directions to ensure the jaws are not diagonal. For axial widths and pitch, turn the calipers 90° so the jaws span along the peg axis.

- **Major diameter:** widest crest-to-crest diameter. Rotate the peg and repeat.
- **Minor/core diameter:** root-to-root diameter. Narrow jaw tips help; do not guess from one obstructed groove.
- **Pitch:** measure the distance across several matching crests, divide by the number of intervals, then repeat and average those results. Five crest marks contain four intervals.
- **Crest width:** the flat high portion, measured parallel to the peg axis.
- **Root width:** the flat low groove, also parallel to the axis.
- **Thread hand:** trace one ridge upward. If it rises to the right, select `"right"`; if it rises left, select `"left"`.

Old wooden threads are irregular. Use the **largest repeated** major reading, **largest repeated** minor/core reading, **widest** observed crest, and **narrowest** observed root. This conservative combination removes less sleeve material where the peg may need it. Record the raw range as well as the chosen value. Do not use a single visible defect as the maximum.

### Measurement worksheet

Print or copy this table. Add rows if the peg varies more than expected.

| Dimension | Reading 1 | Reading 2 | Reading 3 | Reading 4 | Raw range | Chosen value |
|---|---:|---:|---:|---:|---:|---:|
| Major diameter |  |  |  |  |  | largest repeated |
| Minor/core diameter |  |  |  |  |  | largest repeated |
| Crest width |  |  |  |  |  | widest observed |
| Root width |  |  |  |  |  | narrowest observed |
| Pitch, trial A: span ÷ intervals |  |  |  |  |  | average trials |
| Pitch, trial B: span ÷ intervals |  |  |  |  |  | average trials |
| Exposed usable thread height |  |  |  |  |  | shortest usable span |

## Choose fit and shape

Clearance is not a peg measurement. Printer flow, first-layer squash, wood swelling, finish, and how easily the cap should turn all affect it. The default plate makes separate connected-and-labeled rings at `0.3`, `0.5`, and `0.7` mm radial clearance. Print it in the intended material and orientation first.

![Cutaway of the spherical closed sleeve and its design dimensions](docs/images/sleeve-cutaway.png)

`sleeve_height` always means the functional body. A spherical top adds `dome_height` above it. A closed cavity ends at a flat ceiling exactly `cap_thickness` below the body top; the interior does not follow the dome. On a hex sleeve the specified wall is maintained at the flats, and the upper `dome_transition_height` lofts the six corners smoothly into the circular dome base. Spherical caps are limited to closed, hemisphere-or-shallower shapes.

## Every public parameter

“Visual” points to the figure above: **Peg**, **Profile**, or **Cutaway**. Advanced controls change triangulation, not real-world size.

| Setting | Units | Default | Valid value/range | Visual | Plain-language effect |
|---|---|---:|---|---|---|
| `mode` | — | `"sleeve"` | `sleeve`, `test_rings` | Cutaway | Makes one finished part or the clearance plate. |
| `major_diameter` | mm | 24 | greater than minor | Peg/Profile | Peg crest-to-crest width; sets widest threaded cavity. |
| `minor_diameter` | mm | 18 | greater than 0, below major | Peg/Profile | Peg root-to-root core width. |
| `pitch` | mm/turn | 5 | greater than 0 | Peg/Profile | Axial travel of one complete turn. |
| `crest_width` | mm | 1.8 | positive; below `pitch-root_width` | Peg/Profile | Width of the outer/high flat. |
| `root_width` | mm | 1.2 | positive; leaves base wider than crest | Peg/Profile | Width of the low groove; ridge base becomes `pitch-root_width`. |
| `radial_clearance` | mm/side | 0.5 | 0 or greater | Profile | Enlarges major and minor cavity radii once per side. |
| `sleeve_height` | mm | 30 | greater than 0 | Cutaway | Functional body height, excluding dome. |
| `wall_thickness` | mm | 3 | greater than 0; 1.2+ advised | Cutaway | Material outside the major cavity radius; for hex, measured at flats. |
| `exterior_shape` | — | `"hex"` | `round`, `hex` | Cutaway | Selects circular outside or six wrench-friendly flats. |
| `thread_direction` | — | `"right"` | `right`, `left` | Peg | Chooses the helix hand. |
| `end_style` | — | `"closed"` | `open`, `closed` | Cutaway | Through sleeve or sleeve with an internal roof. |
| `cap_style` | — | `"spherical"` | `flat`, `spherical` | Cutaway | Straight body top or spherical outer dome; spherical requires closed. |
| `cap_thickness` | mm | 3 | positive; below body height | Cutaway | Vertical solid thickness above the flat cavity ceiling. |
| `dome_height` | mm | 8 | positive; no more than dome-base radius | Cutaway | Height added above body; hemisphere or shallower. |
| `dome_transition_height` | mm | 4 | 0 to below body height | Cutaway | Upper-body distance used to blend hex corners to round. |
| `entry_chamfer` | mm | 1.2 | 0 to below half body/core size | Cutaway | Equal axial and radial amount of the 45° lead-in. |
| `test_clearances` | mm/side list | `[0.3,0.5,0.7]` | non-empty, all 0+ | Profile | Candidate fits, one separate ring per number. |
| `test_ring_height` | mm | 8 | greater than 0 | Cutaway | Height of each short fitting ring. |
| `test_spacing` | mm | 8 | 0 or greater | — | Free gap between printable ring components. |
| `test_labels` | boolean | `true` | `true`, `false` | — | Adds an overlapping connected tab with the clearance number. |
| `angular_segments` | facets | 72 | 24+ | — | Advanced: round-body and thread angular smoothness. |
| `steps_per_turn` | steps/turn | 32 | 12+ | — | Advanced: helix smoothness along its path. |
| `dome_segments` | facets | 48 | 16+ | — | Advanced: spherical surface smoothness. |
| `epsilon` | mm | 0.02 | greater than 0 | — | Advanced: tiny Boolean overlap that prevents coincident faces. |

## How the model is built

The cavity is a minor-radius cylinder plus a closed helical polyhedron. Four points form its measured trapezoid: the ridge base is `pitch - root_width`, the outer flat is `crest_width`, and its two radii come directly from the measured diameters plus clearance. The mesh is swept past both ends and clipped, avoiding a seam at the thread entrance. The dome radius is derived from base radius `a` and rise `h` as `(a² + h²) / (2h)`.

The generator asserts invalid dimensions, enum spellings, impossible profile widths, cap combinations, dome proportions, chamfer size, test lists, and mesh settings. It warns about walls below 1.2 mm, rings shorter than one pitch, coarse meshes, and large unsupported cavity ceilings.

## Printing starting point: Creality K1 Max, 0.4 mm nozzle

- Start with PLA or PLA+ for cheap, dimensionally stable fit tests; move to PETG later if toughness matters.
- Try about 0.20 mm layers and at least three perimeters.
- Slow the internal-thread walls; external speed is less important than clean ridges.
- Enable elephant-foot compensation if the slicer provides it, especially for entry-side-down rings.
- Print the clearance plate before the full spherical cap. Never force a ring onto fragile old wood.
- A spherical cap still has a **flat internal roof**. Printed entry-side down, that roof is a bridge; tune bridge speed/cooling or use removable support when its span is too large.

## Smoke test

The test requires only a POSIX shell and OpenSCAD:

```sh
chmod +x tests/smoke.sh
./tests/smoke.sh
```

It exports round/hex, open/closed, flat/spherical, right/left examples, the default ring plate, and each labeled ring alone; checks non-empty ASCII STL output and OpenSCAD manifold diagnostics; confirms the 2× clearance arithmetic; and exercises expected assertions. Exit 77 means the CLI is absent or cannot start on that environment—not that the model failed.

The three documentation PNGs are 1792 px wide and use descriptive Markdown alt text. Their large labels remain readable at a typical 700–900 px README width. The untouched combined source poster is retained so the panels can be recropped without generation loss.
