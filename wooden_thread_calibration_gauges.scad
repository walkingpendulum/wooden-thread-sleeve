/* First-stage physical gauges for the photographed wooden peg.
   Print flat, labels upward. All values are millimetres. */

gauge_set = "diameter_forks"; // ["diameter_forks", "pitch_combs", "combined_plate", "single_fork", "single_comb"]

fork_diameters = [20,21,22,23,24,25,26,27,28];
pitch_values = [3.5,3.75,4,4.25,4.5,4.75,5,5.25,5.5,5.75,6,6.25,6.5];

single_diameter = 24;
single_pitch = 5;

gauge_thickness = 2.4;
label_height = 0.5;
fork_wall = 5;
fork_throat_depth = 25;
fork_handle_length = 42;
comb_turns = 6;
comb_depth = 3;
comb_crest_width = 1.8;
comb_root_width = 1.2;
part_spacing = 6;
resolution = 72;

$fn=resolution;

assert(gauge_thickness >= 1.2 && fork_wall >= 3 && fork_throat_depth > 10);
assert(len(fork_diameters)>0 && min(fork_diameters)>0);
assert(len(pitch_values)>0 && min(pitch_values)>comb_crest_width+comb_root_width);

module raised_label(txt, x, y, size=4) {
    translate([x,y,gauge_thickness-0.01]) linear_extrude(label_height+0.01)
        text(txt,size=size,halign="center",valign="center",font="sans:style=Bold");
}

// Open go/no-go fork. Slide it sideways; never snap it over the peg.
// The semicircular throat is the stated diameter, while the mouth is slightly
// flared to avoid catching damaged crest edges.
module diameter_fork(d) {
    total_x=fork_handle_length+fork_throat_depth;
    total_y=d+2*fork_wall;
    difference() {
        union() {
            // A single rectangular blank guarantees that the curved back and
            // both arms remain one connected U-shaped component.
            linear_extrude(gauge_thickness)
                translate([0,-total_y/2]) square([total_x,total_y]);
            raised_label(str(d," mm"),12,0,3.6);
        }
        // Exact circular seat, tangent straight throat, and a small lead-in
        // flare only at the open end.
        translate([fork_handle_length,0,-0.02]) linear_extrude(gauge_thickness+label_height+0.05)
            union() {
                circle(d=d);
                translate([0,-d/2]) square([fork_throat_depth+1,d]);
                polygon([[fork_throat_depth-5,-d/2],[fork_throat_depth+1,-d/2-1.5],
                         [fork_throat_depth+1,d/2+1.5],[fork_throat_depth-5,d/2]]);
            }
    }
}

// Negative side-profile comb. Hold lightly against the thread and look for
// simultaneous contact across all six repeats. It measures pitch, not diameter.
function profile_points(p, turns, depth, cw, rw) =
    [for(i=[0:turns-1], q=[0:3])
        let(x=i*p + (q==0 ? 0 : q==1 ? (p-cw)/2 : q==2 ? (p+cw)/2 : p-rw/2),
            y=q==1||q==2 ? depth : 0) [x,y]];

module pitch_comb(p) {
    L=comb_turns*p;
    back=12;
    pts=profile_points(p,comb_turns,comb_depth,comb_crest_width,comb_root_width);
    union() {
        linear_extrude(gauge_thickness)
            polygon(concat([[0,comb_depth+back],[L,comb_depth+back]],
                           [for(i=[len(pts)-1:-1:0]) pts[i]]));
        // Compact label stays fully supported even on the shortest 3.5 mm comb.
        raised_label(str("P",p),L/2,comb_depth+back/2,3);
    }
}

module fork_plate() {
    // Separate components, arranged in three columns for a K1 Max bed.
    for(i=[0:len(fork_diameters)-1]) {
        col=i%3; row=floor(i/3); d=fork_diameters[i];
        translate([col*90,row*45,0]) diameter_fork(d);
    }
}

module comb_plate() {
    // Separate components: four columns with generous handling space.
    maxL=comb_turns*max(pitch_values);
    for(i=[0:len(pitch_values)-1]) {
        col=i%4; row=floor(i/4); p=pitch_values[i];
        translate([col*(maxL+part_spacing),row*24,0]) pitch_comb(p);
    }
}

if(gauge_set=="diameter_forks") fork_plate();
else if(gauge_set=="pitch_combs") comb_plate();
else if(gauge_set=="combined_plate") {
    fork_plate();
    translate([0,150,0]) comb_plate();
}
else if(gauge_set=="single_fork") diameter_fork(single_diameter);
else if(gauge_set=="single_comb") pitch_comb(single_pitch);
else assert(false,"Unknown gauge_set");
