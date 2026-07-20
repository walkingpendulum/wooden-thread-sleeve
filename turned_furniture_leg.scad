/* Turned furniture leg with a matching wooden-thread stud — millimetres.

   Body: uniformly scaled version of the accepted v4 neck-to-bulge section.
   Thread: male complement for the wooden_thread_sleeve.scad cavity.
*/

// Accepted proportional v4 body
leg_height = 47.6;
leg_width = 70;
neck_diameter = 33.6;
profile_exponent = 2;
bulge_fullness = 0.65;
floor_edge_radius = 3;

// Male thread matching the sleeve's nominal wooden-peg measurements
thread_major_diameter = 22.5;
thread_minor_diameter = 18;
thread_pitch = 6.35;
thread_crest_width = 1.9;
thread_root_width = 1.1;
thread_height = 34;             // sleeve cavity is 37 mm: leaves 3 mm headroom
thread_direction = "right";
thread_tip_chamfer = 3;

// Rendering
profile_samples = 96;
angular_segments = 120;
steps_per_turn = 40;
epsilon = 0.02;

$fn = angular_segments;

assert(leg_height > 0 && leg_width > neck_diameter && neck_diameter > 0,
       "invalid leg dimensions");
assert(floor_edge_radius > 0 && floor_edge_radius < neck_diameter/4,
       "floor edge radius is invalid");
assert(thread_major_diameter > thread_minor_diameter && thread_minor_diameter > 0,
       "invalid thread diameters");
assert(thread_pitch > 0 && thread_crest_width > 0 && thread_root_width > 0,
       "invalid thread profile");
assert(thread_crest_width < thread_pitch-thread_root_width,
       "crest must be narrower than the ridge base");
assert(thread_height > thread_tip_chamfer && thread_tip_chamfer >= 0,
       "invalid thread height or tip chamfer");
assert(thread_direction == "right" || thread_direction == "left",
       "thread_direction must be right or left");
assert(profile_samples >= 32 && angular_segments >= 48 && steps_per_turn >= 16,
       "mesh resolution is too coarse");

function neck_radius() = neck_diameter/2;
function maximum_radius() = leg_width/2;
function thread_major_radius() = thread_major_diameter/2;
function thread_minor_radius() = thread_minor_diameter/2;
function direction_sign() = thread_direction == "right" ? 1 : -1;

// The accepted v4 half-lobe, remapped directly over the leg height.
function body_radius(z) =
    let(u=z/(2*leg_height),
        base=pow(sin(180*u),profile_exponent),
        full=base*(1+bulge_fullness*(1-base)))
    neck_radius() + (maximum_radius()-neck_radius())*full;

module rounded_leg_body() {
    // Quarter-round the floor perimeter while retaining a broad flat center.
    end_r=body_radius(floor_edge_radius);
    arc_center_r=end_r-floor_edge_radius;
    arc_points=10;
    rotate_extrude(convexity=8)
        polygon(concat(
            [[0,0],[arc_center_r,0]],
            [for(i=[0:arc_points])
                let(a=-90+90*i/arc_points)
                [arc_center_r+floor_edge_radius*cos(a),
                 floor_edge_radius+floor_edge_radius*sin(a)]],
            [for(i=[ceil(profile_samples*floor_edge_radius/leg_height):profile_samples])
                let(z=leg_height*i/profile_samples)
                [body_radius(z),z]],
            [[0,leg_height]]
        ));
}

module raw_helical_ridge() {
    base_width=thread_pitch-thread_root_width;
    turns=thread_height/thread_pitch+2;
    n=ceil(turns*steps_per_turn);
    z0=-thread_pitch;
    pts=[for(i=[0:n],q=[0:3])
        let(a=direction_sign()*360*i/steps_per_turn,
            zc=z0+thread_pitch*i/steps_per_turn,
            rr=q==0||q==3 ? thread_minor_radius()-epsilon : thread_major_radius(),
            dz=q==0 ? -base_width/2 :
               q==1 ? -thread_crest_width/2 :
               q==2 ? thread_crest_width/2 : base_width/2)
        [rr*cos(a),rr*sin(a),zc+dz]
    ];
    side_faces=[for(i=[0:n-1],q=[0:3],tri=[0:1])
        let(a=4*i+q,b=4*i+(q+1)%4,
            c=4*(i+1)+(q+1)%4,d=4*(i+1)+q)
        tri==0 ? [a,b,c] : [a,c,d]
    ];
    polyhedron(points=pts,
               faces=concat([[0,3,2,1]],side_faces,
                            [[4*n,4*n+1,4*n+2,4*n+3]]),
               convexity=12);
}

module male_thread() {
    intersection() {
        union() {
            cylinder(r=thread_minor_radius(),h=thread_height);
            intersection() {
                raw_helical_ridge();
                translate([0,0,-epsilon])
                    cylinder(r=thread_major_radius()+epsilon,
                             h=thread_height+2*epsilon);
            }
        }
        // Full diameter over most of the stud, tapering to the core at its tip.
        union() {
            cylinder(r=thread_major_radius(),
                     h=thread_height-thread_tip_chamfer+epsilon);
            translate([0,0,thread_height-thread_tip_chamfer])
                cylinder(r1=thread_major_radius(),r2=thread_minor_radius(),
                         h=thread_tip_chamfer+epsilon);
        }
    }
}

union() {
    rounded_leg_body();
    // Slight overlap prevents a coincident, weak/non-manifold join.
    translate([0,0,leg_height-epsilon]) male_thread();
}
