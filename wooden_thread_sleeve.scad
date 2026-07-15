/* Wooden-thread sleeve generator — millimetres
   Defaults are illustrative: measure your peg before printing. */

mode = "sleeve";                    // ["sleeve", "test_rings"]

// Measurements from the wooden peg
major_diameter = 24;
minor_diameter = 18;
pitch = 5;
crest_width = 1.8;
root_width = 1.2;

// Fit
radial_clearance = 0.5;              // added once on each side

// Sleeve body
sleeve_height = 30;
wall_thickness = 3;
exterior_shape = "hex";             // ["round", "hex", "ball"]
thread_direction = "right";         // ["right", "left"]

// End and cap
end_style = "closed";               // ["open", "closed"]
cap_style = "spherical";             // ["flat", "spherical"]
cap_thickness = 3;
dome_height = 8;
dome_transition_height = 4;

// Decorative cut-pole ball exterior
ball_width = 70;
ball_height = 70;
ball_top_flat_radius = 7;
ball_bottom_flat_radius = 19;
ball_exponent = 10;                   // 2=ellipse; larger values make a superellipsoid

// Entry
entry_chamfer = 1.2;                 // axial/radial size; 45 degrees

// Test plate
test_clearances = [0.3, 0.5, 0.7];
test_ring_height = 8;
test_spacing = 8;
test_labels = true;
test_label_override = "";            // optional label for a single trial ring
test_label_face = "top";              // ["top", "bottom", "side"] in original model coordinates
test_print_orientation = "normal";    // ["normal", "top_down"]

// Advanced rendering (not physical measurements)
angular_segments = 72;
steps_per_turn = 32;
dome_segments = 48;
epsilon = 0.02;

/* [Hidden] */
$fn = angular_segments;

function major_radius(c=radial_clearance) = major_diameter/2 + c;
function minor_radius(c=radial_clearance) = minor_diameter/2 + c;
function outside_apothem(c=radial_clearance) = major_radius(c) + wall_thickness;
function outside_round_radius(c=radial_clearance) = outside_apothem(c);
function outside_hex_radius(c=radial_clearance) = outside_apothem(c)/cos(30);
function dome_sphere_radius(base_r, h) = (base_r*base_r + h*h)/(2*h);
function direction_sign() = thread_direction == "right" ? 1 : -1;

module validate(c=radial_clearance, h=sleeve_height, testing=false) {
    assert(mode == "sleeve" || mode == "test_rings", "mode must be sleeve or test_rings");
    assert(major_diameter > minor_diameter && minor_diameter > 0, "major diameter must exceed a positive minor diameter");
    assert(pitch > 0 && crest_width > 0 && root_width > 0, "pitch and flat widths must be positive");
    assert(crest_width < pitch-root_width, "crest_width must be smaller than ridge base (pitch - root_width)");
    assert(c >= 0 && wall_thickness > 0 && h > 0, "clearance, wall and height are invalid");
    assert(exterior_shape == "round" || exterior_shape == "hex" || exterior_shape == "ball", "invalid exterior_shape");
    assert(thread_direction == "right" || thread_direction == "left", "thread_direction must be right or left");
    assert(end_style == "open" || end_style == "closed", "end_style must be open or closed");
    assert(cap_style == "flat" || cap_style == "spherical", "cap_style must be flat or spherical");
    assert(!(end_style == "open" && cap_style == "spherical"), "spherical caps require end_style=closed");
    assert(cap_thickness > 0 && (end_style == "open" || cap_thickness < h), "cap_thickness must be positive and below body height");
    assert(dome_height > 0 && (cap_style != "spherical" || dome_height <= outside_round_radius(c)), "dome must be hemisphere-or-shallower");
    assert(dome_transition_height >= 0 && dome_transition_height < h, "dome transition must fit inside body height");
    assert(entry_chamfer >= 0 && entry_chamfer < min(h/2, minor_radius(c)), "entry_chamfer is too large");
    assert(ball_width > 0 && ball_height > 0 && ball_top_flat_radius > 0 && ball_bottom_flat_radius > 0, "invalid ball dimensions");
    assert(ball_top_flat_radius < ball_width/2 && ball_bottom_flat_radius < ball_width/2 && ball_exponent >= 2, "invalid ball profile");
    if(exterior_shape == "ball")
        assert(ball_bottom_flat_radius >= major_radius(c)+entry_chamfer+wall_thickness, "ball bottom flat is too small around the chamfered opening");
    assert(angular_segments >= 24 && steps_per_turn >= 12 && dome_segments >= 16 && epsilon > 0, "mesh resolution is too coarse or epsilon invalid");
    if (!testing) assert(len(test_clearances) > 0 && min(test_clearances) >= 0 && test_ring_height > 0 && test_spacing >= 0, "invalid test-ring settings");
    if (wall_thickness < 1.2) echo("WARNING: wall thinner than 1.2 mm may be fragile");
    if (testing && h < pitch) echo("WARNING: test ring is shorter than one thread pitch");
    if (angular_segments < 36 || steps_per_turn < 20) echo("WARNING: coarse tessellation may make the thread rough");
    if (end_style == "closed" && 2*minor_radius(c) > 20) echo("WARNING: large flat cavity ceiling may need bridging/support tuning");
}

// Closed, swept trapezoid. Cross-section axial widths are measured parallel to peg axis.
module helical_ridge(c=radial_clearance, h=sleeve_height) {
    base_width = pitch-root_width;
    turns = h/pitch + 2;
    n = ceil(turns*steps_per_turn);
    z0 = -pitch;
    pts = [for (i=[0:n], q=[0:3])
        let(a=direction_sign()*360*i/steps_per_turn,
            zc=z0+pitch*i/steps_per_turn,
            // Bury the hidden base slightly inside the core cylinder so their
            // union has volume overlap instead of a coincident radial surface.
            rr=q==0||q==3 ? minor_radius(c)-epsilon : major_radius(c),
            dz=q==0 ? -base_width/2 : q==1 ? -crest_width/2 : q==2 ? crest_width/2 : base_width/2)
        [rr*cos(a), rr*sin(a), zc+dz]
    ];
    // Helical side quads are not perfectly planar. Explicit triangles avoid
    // renderer-dependent quad triangulation and non-manifold intermediate sets.
    side_faces = [for(i=[0:n-1], q=[0:3], tri=[0:1])
        let(a=4*i+q, b=4*i+(q+1)%4, c=4*(i+1)+(q+1)%4, d=4*(i+1)+q)
        tri == 0 ? [a,b,c] : [a,c,d]
    ];
    polyhedron(points=pts, faces=concat([[0,3,2,1]], side_faces, [[4*n,4*n+1,4*n+2,4*n+3]]), convexity=12);
}

module threaded_cavity(c=radial_clearance, h=sleeve_height) {
    union() {
        translate([0,0,-epsilon]) cylinder(r=minor_radius(c), h=h+epsilon);
        intersection() {
            helical_ridge(c,h);
            translate([0,0,-epsilon]) cylinder(r=major_radius(c)+epsilon, h=h+epsilon);
        }
        // 45-degree entrance flare; lower radius grows one mm per axial mm.
        if (entry_chamfer > 0)
            translate([0,0,-epsilon]) cylinder(r1=major_radius(c)+entry_chamfer, r2=major_radius(c), h=entry_chamfer+epsilon);
    }
}

module round_or_hex_prism(c, h) {
    if (exterior_shape == "round") cylinder(r=outside_round_radius(c), h=h);
    else cylinder(r=outside_hex_radius(c), h=h, $fn=6);
}

function lp_cut_parameter(flat_radius,maximum,n) =
    pow(1-pow(flat_radius/maximum,n),1/n);

// Remapped L^p superellipse. Each half starts at its specified pole-flat
// radius and reaches the exact maximum radius at the 35 mm equator.
function ball_profile_radius(z) =
    let(mid=ball_height/2, maximum=ball_width/2, n=ball_exponent,
        bottom_t=lp_cut_parameter(ball_bottom_flat_radius,maximum,n),
        top_t=lp_cut_parameter(ball_top_flat_radius,maximum,n),
        t=z <= mid ? bottom_t*(mid-z)/mid : top_t*(z-mid)/(ball_height-mid))
    maximum*pow(max(0,1-pow(t,n)),1/n);

module cut_pole_ball() {
    slices=max(48,ceil(dome_segments*1.5));
    rotate_extrude($fn=dome_segments,convexity=6)
        polygon(concat([[0,0],[ball_bottom_flat_radius,0]],
                       [for(i=[1:slices-1]) let(z=ball_height*i/slices) [ball_profile_radius(z),z]],
                       [[ball_top_flat_radius,ball_height],[0,ball_height]]));
}

// Convex manifold loft: a thin hex section hulls to a thin circular section.
module hex_to_round_loft(c, z0, h) {
    slice=min(epsilon,h/4);
    hull() {
        translate([0,0,z0]) cylinder(r=outside_hex_radius(c), h=slice, $fn=6);
        translate([0,0,z0+h-slice]) cylinder(r=outside_round_radius(c), h=slice, $fn=angular_segments);
    }
}

module outer_body(c=radial_clearance, h=sleeve_height) {
    if(exterior_shape == "ball") cut_pole_ball();
    else {
    spherical = end_style=="closed" && cap_style=="spherical";
    transition = spherical && exterior_shape=="hex" ? dome_transition_height : 0;
    if (transition > 0) {
        round_or_hex_prism(c, h-transition);
        hex_to_round_loft(c, h-transition, transition);
    } else round_or_hex_prism(c,h);
    if (spherical) {
        br=outside_round_radius(c); dh=dome_height; sr=dome_sphere_radius(br,dh);
        intersection() {
            translate([0,0,h+dh-sr]) sphere(r=sr, $fn=dome_segments);
            translate([-br-epsilon,-br-epsilon,h-epsilon]) cube([2*(br+epsilon),2*(br+epsilon),dh+2*epsilon]);
        }
    }
    }
}

module sleeve(c=radial_clearance, h=sleeve_height, testing=false) {
    validate(c,h,testing);
    ceiling = end_style=="closed" ? h-cap_thickness : h+epsilon;
    difference() {
        outer_body(c,h);
        threaded_cavity(c,ceiling);
    }
}

module labeled_test_ring_geometry(c, index) {
    outer=outside_round_radius(c);
    label=test_label_override == "" ? str(c) : test_label_override;
    tab_w=test_label_override == "" ? 12 : 16;
    tab_d=test_label_override == "" ? 6 : 8;
    translate([index*(2*(major_diameter/2+max(test_clearances)+wall_thickness)+test_spacing),0,0]) {
        union() {
            sleeve(c,test_ring_height,true);
            if (test_labels) {
                // Overlap makes the label tab one connected component with its ring.
                translate([outer-0.8,-tab_w/2,0]) cube([tab_d+0.8,tab_w,test_ring_height]);
                if(test_label_face == "top") {
                    if(test_label_override == "")
                        translate([outer+tab_d/2,-3.2,test_ring_height-epsilon]) linear_extrude(0.6+epsilon)
                            text(label, size=4.2, halign="center", valign="center", font="sans:style=Bold");
                    else
                        translate([outer+tab_d/2,0,test_ring_height-epsilon]) linear_extrude(0.6+epsilon)
                            rotate([0,0,90]) text(label, size=2.8, halign="center", valign="center", font="sans:style=Bold");
                } else if(test_label_face == "bottom") {
                    // Bottom-facing label. Mirroring Y compensates for the
                    // 180° X rotation used by top_down exports, so it reads
                    // normally after the ring is flipped.
                    translate([outer+tab_d/2,0,epsilon])
                        mirror([0,1,0]) mirror([0,0,1]) linear_extrude(0.6+epsilon)
                            rotate([0,0,90]) text(label, size=2.8, halign="center", valign="center", font="sans:style=Bold");
                } else {
                    // Emboss on the tab's outer vertical face. Keep the glyphs
                    // in original-model orientation so top_down flips them too.
                    translate([outer+tab_d-epsilon,0,test_ring_height/2])
                        rotate([90,0,90]) linear_extrude(0.6+epsilon)
                            text(label, size=2.8, halign="center", valign="center", font="sans:style=Bold");
                }
            }
        }
    }
}

module labeled_test_ring(c,index) {
    assert(test_label_face == "top" || test_label_face == "bottom" || test_label_face == "side", "invalid test_label_face");
    assert(test_print_orientation == "normal" || test_print_orientation == "top_down", "invalid test_print_orientation");
    if(test_print_orientation == "top_down")
        translate([0,0,test_ring_height]) rotate([180,0,0]) labeled_test_ring_geometry(c,index);
    else labeled_test_ring_geometry(c,index);
}

if (mode == "sleeve") sleeve();
else {
    // Test rings are intentionally separate printable components.
    assert(end_style == "open", "test_rings mode requires end_style=\"open\"");
    assert(len(test_clearances) > 0 && min(test_clearances) >= 0 && test_ring_height > 0 && test_spacing >= 0, "invalid test-ring settings");
    for(i=[0:len(test_clearances)-1]) labeled_test_ring(test_clearances[i],i);
}
