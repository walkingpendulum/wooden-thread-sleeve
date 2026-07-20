/* Turned spindle silhouette study — millimetres

   A stack of ellipse-like bulges connected through narrow, smooth necks.
   This is deliberately independent from the threaded sleeve so the exterior
   proportions can be judged before combining the two models.
*/

bulge_count = 3;          // [2:3]
output_part = "full";     // ["full", "neck_to_bulge"]
bulge_height = 95.2;      // scaled v4 lobe height; half-lobe section is 47.6
bulge_diameter = 70;      // maximum diameter; matches the sleeve exterior
neck_diameter = 33.6;     // scaled v4 neck diameter (24 × 70/50)
profile_exponent = 2;     // 2 gives matched smooth curvature at every waist
bulge_fullness = 0.65;    // 0=plain sin²; higher values broaden the oval middle

profile_samples = 72;     // samples per bulge
angular_segments = 120;

$fn = angular_segments;

assert(bulge_count == 2 || bulge_count == 3, "bulge_count must be 2 or 3");
assert(output_part == "full" || output_part == "neck_to_bulge",
       "output_part must be full or neck_to_bulge");
assert(bulge_height > 0 && bulge_diameter > neck_diameter && neck_diameter > 0,
       "bulge and neck dimensions are invalid");
assert(profile_exponent > 1, "profile_exponent must be greater than 1");
assert(bulge_fullness >= 0 && bulge_fullness <= 0.9,
       "bulge_fullness must be between 0 and 0.9");
assert(profile_samples >= 24 && angular_segments >= 48,
       "mesh resolution is too coarse");

// One continuous turned profile rather than ellipsoids joined by cylinders.
// The base wave is tangent-flat at both the waist and maximum. The fullness
// correction broadens the maximum-diameter region without introducing seams,
// cylindrical necks, or a curvature singularity at the shared waist.
function lobe_radius(u) =
    let(nr=neck_diameter/2,
        maximum=bulge_diameter/2,
        base=pow(sin(180*u),profile_exponent),
        full=base*(1+bulge_fullness*(1-base)))
    nr + (maximum-nr)*full;

module turned_spindle() {
    rotate_extrude(convexity=10)
        polygon(concat(
            [[0,0]],
            [for (lobe=[0:bulge_count-1], i=[0:profile_samples-1])
                let(u=i/profile_samples,
                    z=(lobe+u)*bulge_height)
                [lobe_radius(u),z]],
            [[neck_diameter/2,bulge_count*bulge_height],
             [0,bulge_count*bulge_height]]
        ));
}

if (output_part == "full") {
    turned_spindle();
} else {
    // One reusable half-lobe: the lower cut is through the center of a neck
    // and the upper cut is through the maximum-diameter center of the bulge.
    // Starting at z=0 makes both dimensions and print orientation obvious.
    intersection() {
        turned_spindle();
        translate([-bulge_diameter,-bulge_diameter,0])
            cube([2*bulge_diameter,2*bulge_diameter,bulge_height/2]);
    }
}
