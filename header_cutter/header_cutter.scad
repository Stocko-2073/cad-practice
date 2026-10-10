include <BOSL2/std.scad>
$fn=0; $fa=1; $fs=$preview?0.5:0.25; ep=0.01; $slop=0.2;

/* [Feeder] */
gear_radius = 12;            // Requested pitch radius; snaps to whole teeth.
shaft_diameter = 5;
shaft_flat_depth = 0.5;
shaft_fit_clearance = 0.10;
mesh_clearance = 0.08;
housing_clearance = 0.25;
long_band_thickness = 4;
short_band_thickness = 2;
feed_distance = 0;           // mm; Animate shows two feed cycles.
show_header = true;

/* [Magazine] */
magazine_capacity = 20;      // Includes the header being fed.
track_clearance = 0.25;
track_wall = 2.5;
track_floor = 3;
base_thickness = 4;
base_margin = 5;
base_clearance = 4;          // Space below motor and wheel.
show_track = true;
show_stack = true;           // Hide for faster motion previews.

/* [Motor] */
show_motor = true;
motor_shaft_length = 22;     // Beyond the 2 mm boss.
motor_flat_length = 24;      // Full projection from mounting face.
motor_wheel_gap = 8;         // Mounting face to rear tooth band.

// Harwin M20-9994045: https://www.harwin.com/products/M20-9994045
// Pins along X, mating ends +Z. Bevels are approximate; anchors use full envelope.
module pin_header(pins=40, pitch=2.54, body_width=2.54, body_height=2.54,
                  pin_size=0.64, mating_length=6.10, tail_length=3,
                  body_chamfer=0.25, tip_bevel=0.20,
                  anchor=CENTER, spin=0, orient=UP) {
    l = pins*pitch;
    h = tail_length+body_height+mating_length;
    pcb = -h/2+tail_length;
    body = pcb+body_height/2;
    assert(pins >= 1 && pins == floor(pins));
    attachable(anchor, spin, orient, size=[l,body_width,h], anchors=concat(
        [named_anchor("body", [0,0,body], UP),
         named_anchor("body_top", [0,0,pcb+body_height], UP),
         named_anchor("pcb", [0,0,pcb], DOWN)],
        [for (i=[0:pins-1]) named_anchor(str("pin",i+1), [(i-(pins-1)/2)*pitch,0,pcb], DOWN)],
        [for (i=[0:pins-1]) named_anchor(str("tip",i+1), [(i-(pins-1)/2)*pitch,0,h/2], UP)]
    )) {
        union() {
            color([0.12,0.12,0.14]) up(body) {
                cuboid([l,body_width-2*body_chamfer,body_height]); // Join housing cells.
                xcopies(pitch, n=pins)
                    cuboid([pitch,body_width,body_height], chamfer=body_chamfer, edges="Z");
            }
            color([0.85,0.65,0.22]) xcopies(pitch, n=pins)
                cuboid([pin_size,pin_size,h], chamfer=tip_bevel, edges=[TOP,BOT]);
        }
        children();
    }
}

function header_feeder_teeth(radius, pitch=2.54) = round(2*PI*radius/pitch);
function header_feeder_pitch_radius(radius, pitch=2.54) = header_feeder_teeth(radius,pitch)*pitch/(2*PI);

module _header_shaft_profile(d=5, flat_depth=0.5, clearance=0) {
    difference() {
        circle(d=d+2*clearance, $fn=96);
        if (flat_depth > 0) right(d/2-flat_depth+clearance)
            rect([2*(d+clearance),2*(d+clearance)], anchor=LEFT);
    }
}

// Approximate PH-6AWJ, opening toward -Y; rear backing at Z=0.
module _motor_connector(w, h, d, backing) {
    socket = backing+(d-backing)/2;
    color([0.72,0.74,0.77]) cuboid([w,h+0.01,backing], anchor=FRONT+BOT);
    color([0.94,0.94,0.90]) difference() {
        up(backing-0.01) cuboid([w,h+0.01,d-backing+0.01], anchor=FRONT+BOT);
        move([0,-0.01,backing+0.7]) xcopies(2, n=6)
            cuboid([1.4,h-0.8,d-backing-1.4], anchor=FRONT+BOT);
    }
    color([0.78,0.79,0.81]) move([0,0.6,socket]) xcopies(2, n=6)
        if (in_list($idx,[0,2,3,5])) cuboid([0.45,h-0.6,0.45], anchor=FRONT);
}

// https://files.omc-stepperonline.com/17HE08-1004S_Full_Datasheet.pdf
// User motor: 42x42x23, 24 mm D-shaft including boss. M3 holes shown unthreaded.
// Connector width 16; height/depth/backing and case details are drawing estimates.
// Shaft +Z, connector -Y; anchors include connector and shaft.
module nema17_pancake(body_width=42, body_length=23, shaft_length=22,
                      shaft_d=5, flat_depth=0.5, flat_length=24,
                      boss_d=22, boss_height=2, mount_pitch=31,
                      mount_depth=3, shaft_angle=0,
                      connector_width=16, connector_height=5,
                      connector_depth=9, connector_backing=2.3,
                      anchor=CENTER, spin=0, orient=UP) {
    projection = boss_height+shaft_length;
    h = body_length+projection;
    face = body_length-h/2;
    body = face-body_length/2;
    rear = -h/2;
    socket_y = -body_width/2-connector_height;
    socket_z = rear+(connector_backing+connector_depth)/2;
    mounts = [[-1,-1],[1,-1],[1,1],[-1,1]];
    assert(flat_length > 0 && flat_length <= projection);
    assert(body_length > 8 && mount_depth > 0 && mount_depth < body_length);
    assert(connector_width >= 14 && connector_width < body_width && connector_height > 1);
    assert(connector_backing > 0 && connector_depth-connector_backing > 2);
    attachable(anchor, spin, orient, size=[body_width,body_width+connector_height,h],
               cp=[0,-connector_height/2,0], anchors=concat(
        [named_anchor("body", [0,0,body], UP),
         named_anchor("mount-face", [0,0,face], UP),
         named_anchor("boss-top", [0,0,face+boss_height], UP),
         named_anchor("shaft-tip", [0,0,h/2], UP),
         named_anchor("rear-face", [0,0,rear], DOWN),
         named_anchor("connector", [0,socket_y,socket_z], FRONT)],
        [for (i=[0:3]) named_anchor(str("mount",i+1),
            [mounts[i].x*mount_pitch/2,mounts[i].y*mount_pitch/2,face], UP)]
    )) {
        union() {
            difference() {
                up(body) {
                    color([0.16,0.17,0.18])
                        cuboid([body_width,body_width,body_length-8], chamfer=2, edges="Z");
                    color([0.72,0.74,0.77]) zcopies(body_length-4, n=2)
                        cuboid([body_width,body_width,4], chamfer=2, edges="Z");
                }
                up(face-mount_depth) grid_copies(mount_pitch, n=[2,2])
                    cyl(d=3, h=mount_depth+0.01, anchor=BOT, $fn=32);
            }
            color([0.72,0.74,0.77]) up(face)
                cyl(d=boss_d, h=boss_height, anchor=BOT, $fn=96);
            move([0,socket_y,rear])
                _motor_connector(connector_width,connector_height,connector_depth,connector_backing);
            color([0.82,0.84,0.87]) up(face) zrot(shaft_angle) {
                if (projection > flat_length)
                    cyl(d=shaft_d, h=projection-flat_length, anchor=BOT, $fn=96);
                up(projection-flat_length) linear_extrude(flat_length)
                    _header_shaft_profile(shaft_d,flat_depth);
            }
        }
        children();
    }
}

// Sweep a square pin in the rolling wheel frame: R(-a)*[r*a,-r].
// Hull consecutive samples; M*step^2/8 padding bounds the interpolation error.
module _header_pin_sweep(r, outer_r, pin_size, clearance, steps) {
    diagonal = (pin_size+2*clearance)/sqrt(2);
    angle = sqrt(pow(outer_r+diagonal+0.02,2)-r*r)/r;
    step = 2*angle/steps;
    padding = (r*sqrt(1+angle*angle)+diagonal)*step*step/8+0.000001;
    for (i=[0:steps-1]) hull() for (j=[i,i+1]) {
        a = -angle+j*step;
        zrot(-a*180/PI) move([r*a,-r]) square(pin_size+2*(clearance+padding), center=true);
    }
}

// Axle +Z, zero-phase pocket -Y; radius snaps to whole pitches.
// Collar and D bore included. Named anchors keep the PCB and motor datums.
module header_feeder(radius=12, pitch=2.54, pin_size=0.64,
                     body_width=2.54, body_height=2.54,
                     long_thickness=4, short_thickness=2,
                     housing_clearance=0.25, clearance=0.08, tooth_addendum=1.143,
                     shaft_d=5, shaft_flat=0.5, shaft_clearance=0.10,
                     collar_length=6, collar_d=undef, profile_steps=96,
                     anchor=CENTER, spin=0, orient=UP) {
    teeth = header_feeder_teeth(radius,pitch);
    r = header_feeder_pitch_radius(radius,pitch);
    outer = r+tooth_addendum;
    hub = r-body_width/2-housing_clearance;
    groove = body_height+2*housing_clearance;
    wheel = short_thickness+groove+long_thickness;
    h = wheel+collar_length;
    collar = default(collar_d,min(12,2*hub));
    back = -h/2+collar_length;
    pcb = back+short_thickness+housing_clearance;
    body = pcb+body_height/2;
    assert(teeth >= 12 && pin_size+2*clearance < pitch, "Invalid tooth spacing");
    assert(profile_steps >= 16 && profile_steps == floor(profile_steps));
    assert(shaft_clearance >= 0 && hub-shaft_d/2-shaft_clearance >= 1, "Thin hub wall");
    assert(collar_length >= 0 && (collar_length == 0 ||
           (collar <= 2*hub && collar/2-shaft_d/2-shaft_clearance >= 1)), "Invalid collar");
    attachable(anchor, spin, orient, d=2*outer, l=h, anchors=[
        named_anchor("pcb", [0,0,pcb], DOWN),
        named_anchor("housing", [0,0,body], UP),
        named_anchor("mesh", [0,-r,body], FRONT),
        named_anchor("motor-contact", [0,0,-h/2], DOWN),
        named_anchor("wheel-back", [0,0,back], DOWN)
    ]) {
        difference() {
            union() {
                up(collar_length/2) linear_extrude(wheel, center=true, convexity=10)
                    difference() {
                        circle(r=outer, $fn=teeth*16);
                        zrot_copies(n=teeth) _header_pin_sweep(r,outer,pin_size,clearance,profile_steps);
                    }
                if (collar_length > 0) down(h/2)
                    cyl(d=collar, h=collar_length+0.01, anchor=BOT, $fn=96);
            }
            if (shaft_d > 0) linear_extrude(h+0.02, center=true)
                _header_shaft_profile(shaft_d,shaft_flat,shaft_clearance);
            up(body) tube(or=outer+1, ir=hub, h=groove, $fn=teeth*16);
        }
        children();
    }
}

// Floor at Z=0; pin envelope Y=-8.64..3. Exit gate admits one 2.54 mm body.
module header_track(pins=40, pitch=2.54, capacity=20, radius=12,
                    clearance=0.25, wall=2.5, floor=3,
                    short_thickness=2, housing_gap=0.25, motor_gap=8,
                    base_thickness=4, base_margin=5, base_clearance=4,
                    anchor="floor", spin=0, orient=UP) {
    l = pins*pitch;
    drive = (pins-1)*pitch/2+clearance;
    r = header_feeder_pitch_radius(radius,pitch);
    axis = 1.27-r;
    left = -l/2-clearance-wall;
    right = 1.5*l+wall;
    front = -8.64-clearance-wall;
    back = 3+clearance+wall;
    top = capacity*2.54+wall;
    slot = 2.54+clearance;
    motor_y = short_thickness+housing_gap+motor_gap;
    base_top = min(-floor,axis-max(21,r+1.143))-base_clearance;
    bottom = base_top-base_thickness;
    base_front = front-base_margin;
    base_back = max(back,motor_y+23)+base_margin;
    assert(capacity >= 1 && capacity == floor(capacity));
    assert(clearance > 0 && clearance < 1.27 && wall > 0 && floor > 0);
    assert(base_thickness > 0 && base_margin >= 0 && base_clearance > 0);
    attachable(anchor, spin, orient,
        size=[right-left+2*base_margin,base_back-base_front,top-bottom],
        cp=[(left+right)/2,(base_front+base_back)/2,(bottom+top)/2],
        anchors=[named_anchor("floor", [0,0,0], UP),
                 named_anchor("base", [0,0,bottom], DOWN),
                 named_anchor("exit", [l/2+clearance+wall,-1.27,1.27], RIGHT),
                 named_anchor("motor-face", [drive,motor_y,axis], BACK)]) {
        union() {
            move([(left+right)/2,(base_front+base_back)/2,bottom])
                cuboid([right-left+2*base_margin,base_back-base_front,base_thickness], anchor=BOT);
            difference() {
                union() {
                    move([(left+right)/2,(front+back)/2,-floor/2])
                        cuboid([right-left,back-front,floor]);
                    for (y=[front+wall/2,back-wall/2])
                        move([(left+right)/2,y,base_top])
                            cuboid([right-left,wall,-base_top], anchor=BOT);
                }
                move([drive,(front+back)/2,base_top-ep])
                    cuboid([2*(r+1.143+clearance),back-front+2*ep,-base_top+2*ep], anchor=BOT);
            }
            for (y=[front+wall/2,back-wall/2]) {
                move([(left+right)/2,y,0]) cuboid([right-left,wall,slot], anchor=BOT);
                move([0,y,0]) xcopies(l+2*clearance-8, n=2)
                    cuboid([8,wall,top], anchor=BOT);
                move([0,y,top-wall]) cuboid([l+2*clearance,wall,wall], anchor=BOT);
            }
            move([left+wall/2,(front+back)/2,0])
                cuboid([wall,back-front,top], anchor=BOT);
            move([l/2+clearance+wall/2,(front+back)/2,slot])
                cuboid([wall,back-front,top-slot], anchor=BOT);
            // Motor plate: 31 mm M3 pattern and clearance for the 22 mm boss.
            difference() {
                move([drive,motor_y-floor/2,base_top])
                    cuboid([42,floor,max(axis+21,slot)-base_top], anchor=BOT);
                move([drive,motor_y-floor/2,axis]) xrot(90) {
                    cyl(d=22.5, h=floor+0.02);
                    grid_copies(31, n=[2,2]) cyl(d=3.4, h=floor+0.02, $fn=32);
                }
            }
            if (motor_y-floor > back)
                move([drive,(back+motor_y-floor)/2,0])
                    cuboid([42,motor_y-floor-back+0.02,slot], anchor=BOT);
        }
        children();
    }
}

// Base rests at Z=0. Stack registers against the gate; drop is a discrete preview step.
module header_feeder_assembly(radius=12, travel=0, pins=40, pitch=2.54,
                              shaft_d=5, shaft_flat=0.5, shaft_clearance=0.10,
                              clearance=0.08, housing_gap=0.25,
                              long_thickness=4, short_thickness=2,
                              show_header=true, show_motor=true,
                              motor_shaft_length=22, motor_flat_length=24, motor_gap=8,
                              capacity=20, show_stack=true, show_track=true,
                              track_clearance=0.25, track_wall=2.5, track_floor=3,
                              base_thickness=4, base_margin=5, base_clearance=4) {
    r = header_feeder_pitch_radius(radius,pitch);
    l = pins*pitch;
    fed = floor(travel/l);
    remaining = max(0,capacity-fed);
    advance = posmod(travel,l);
    wheel = short_thickness+2.54+2*housing_gap+long_thickness;
    angle = 180-travel/r*180/PI;
    assert(travel >= 0 && pins >= 16, "Track needs a long strip and forward travel");
    assert(long_thickness+housing_gap < 5.9 && short_thickness+housing_gap < 2.8);
    if (show_motor) {
        assert(motor_gap > 2 && motor_flat_length >= motor_shaft_length, "Collar needs full D-flat");
        assert(motor_gap+wheel <= 2+motor_shaft_length, "Shaft too short");
    }
    up(max(track_floor,r+max(21,r+1.143)-1.27)+base_clearance+base_thickness) {
        if (show_track) color_this([0.62,0.65,0.68])
            header_track(pins=pins, pitch=pitch, capacity=capacity, radius=radius,
                         clearance=track_clearance, wall=track_wall, floor=track_floor,
                         short_thickness=short_thickness, housing_gap=housing_gap, motor_gap=motor_gap,
                         base_thickness=base_thickness, base_margin=base_margin, base_clearance=base_clearance);
        if (show_header) {
            if (remaining > 0) move([advance+track_clearance,0,1.27]) xrot(90)
                pin_header(pins=pins, pitch=pitch, anchor="pcb");
            if (show_stack && remaining > 1) move([track_clearance,0,1.27]) zcopies(2.54, n=remaining-1, sp=[0,0,2.54])
                xrot(90) pin_header(pins=pins, pitch=pitch, anchor="pcb");
            if (fed > 0 && fed <= capacity) move([advance+l+track_clearance,0,1.27]) xrot(90)
                pin_header(pins=pins, pitch=pitch, anchor="pcb");
        }
        up(1.27) xrot(90) {
            move([(pins-1)*pitch/2+track_clearance,-r,0]) color_this([0.25,0.55,0.78])
                header_feeder(radius=radius, pitch=pitch, shaft_d=shaft_d,
                              shaft_flat=shaft_flat, shaft_clearance=shaft_clearance,
                              collar_length=motor_gap-2, clearance=clearance,
                              housing_clearance=housing_gap, long_thickness=long_thickness,
                              short_thickness=short_thickness, anchor="pcb", spin=angle)
                    // Connector faces upstream (-X); compensate to preserve D-shaft phase.
                    if (show_motor) position("motor-contact") zrot(-angle-90)
                        nema17_pancake(shaft_length=motor_shaft_length, shaft_d=shaft_d,
                                      flat_depth=shaft_flat, flat_length=motor_flat_length,
                                      shaft_angle=angle+90, anchor="boss-top");
        }
    }
}

header_feeder_assembly(radius=gear_radius, travel=feed_distance+$t*2*101.6,
    shaft_d=shaft_diameter, shaft_flat=shaft_flat_depth, shaft_clearance=shaft_fit_clearance,
    clearance=mesh_clearance, housing_gap=housing_clearance,
    long_thickness=long_band_thickness, short_thickness=short_band_thickness,
    show_header=show_header, show_motor=show_motor, motor_shaft_length=motor_shaft_length,
    motor_flat_length=motor_flat_length, motor_gap=motor_wheel_gap,
    capacity=magazine_capacity, show_stack=show_stack, show_track=show_track,
    track_clearance=track_clearance, track_wall=track_wall, track_floor=track_floor,
    base_thickness=base_thickness, base_margin=base_margin, base_clearance=base_clearance);
