include <BOSL2/std.scad>
$fn=0;$fa=1;$fs=$preview?0.5:0.25;ep=0.01;$slop=0.2;

pins=40;
teeth=30;
capacity=20;

l=pins*2.54;
r=teeth*2.54/(2*PI);        // pitch radius, one tooth per pin
wheel_x=(pins-1)*1.27+0.25; // under the last pin
wheel_z=1.27-r;

travel=$t*2*l;              // animation feeds two headers
fed=floor(travel/l);
a=-travel/r*180/PI;

// https://www.harwin.com/products/M20-9994045
// PCB face at the origin, pins along X, mating ends +Z.
module pin_header() {
    color("#222") up(1.27) {
        cuboid([l,2.04,2.54]);
        xcopies(2.54,n=pins) cuboid([2.54,2.54,2.54],chamfer=0.25,edges="Z");
    }
    color("#da3") down(3) xcopies(2.54,n=pins)
        cuboid([0.64,0.64,11.64],chamfer=0.2,edges=[TOP,BOT],anchor=BOT);
}

module d_shaft(slop=0) difference() {
    circle(d=5+slop);
    right(2+slop/2) rect([5,10],anchor=LEFT);
}

// https://files.omc-stepperonline.com/17HE08-1004S_Full_Datasheet.pdf
// Mount face at the origin, shaft +Z, connector -X. a turns the shaft.
module nema17_pancake(a=0) {
    difference() {
        down(11.5) {
            color("#333") cuboid([42,42,15],chamfer=2,edges="Z");
            color("#bbc") zcopies(19,n=2) cuboid([42,42,4],chamfer=2,edges="Z");
        }
        grid_copies(31,n=2) cyl(d=3,h=6); // M3, 3 deep
    }
    color("#bbc") cyl(d=22,h=2,anchor=BOT);
    color("#dde") zrot(a) linear_extrude(24) d_shaft();
    left(26) down(23) { // JST PH-6, approximate
        color("#bbc") cuboid([5,16,2.3],anchor=LEFT+BOT);
        color("#eed") difference() {
            up(2.3) cuboid([5,16,6.7],anchor=LEFT+BOT);
            left(ep) up(3) ycopies(2,n=6) cuboid([4.2,1.4,5.3],anchor=LEFT+BOT);
        }
        color("#ccc") right(0.6) up(5.65) ycopies([-5,-1,1,5]) cuboid([4.4,0.45,0.45],anchor=LEFT);
    }
}

// The hole one pin cuts as it rolls through: the strip moves x while the wheel
// turns x/r, so in the wheel's frame the pin is at zrot(x/r)*[x,r].
module pin_pocket(n=96) {
    s=sqrt(sqr(r+2)-sqr(r)); // the pin has cleared the teeth by here
    for (i=[0:n-1]) hull() for (j=[i,i+1]) {
        x=s*(2*j/n-1);
        zrot(x/r*180/PI) move([x,r]) square(0.8,center=true); // 0.64 pin, 0.08 clearance
    }
}

// Axle along Z with the PCB face at the origin, like pin_header(): teeth on the
// tails, a groove for the plastic body, teeth on the mating pins, and the motor
// collar below.
module wheel() color("#48c") difference() {
    union() {
        down(2.25) linear_extrude(9.04) difference() {
            circle(r=r+1.143);
            zrot_copies(n=teeth) pin_pocket();
        }
        down(2.25) cyl(d=12,h=6,anchor=TOP);
    }
    up(1.27) tube(ir=r-1.52,or=r+2,h=3.04);
    down(9) linear_extrude(17) d_shaft($slop);
}
// !xrot(180) wheel(); // print

// Floor at Z=0 with the strip lying in it, pins toward -Y. Magazine on the left,
// a gate one header high, run-out to the right.
module track() {
    w=12.14;         // channel, pins plus clearance
    run=2*l+5.25;    // magazine plus one header of run-out
    top=capacity*2.54+2.5;
    base=wheel_z-25; // 4 below the motor
    color("#9ab") {
        left(l/2+7.75) fwd(16.39) up(base) cuboid([run+10,54.64,4],anchor=LEFT+FWD+TOP);
        fwd(2.82) { // middle of the pins
            difference() {
                left(l/2+2.75) {
                    cuboid([run,w+5,3],anchor=LEFT+TOP);
                    yflip_copy() back(w/2) cuboid([run,2.5,-base],anchor=LEFT+FWD+TOP);
                }
                right(wheel_x) up(ep) cuboid([2*(r+1.143)+0.5,w+6,-base+2*ep],anchor=TOP);
            }
            yflip_copy() back(w/2) {
                left(l/2+2.75) cuboid([run,2.5,2.79],anchor=LEFT+FWD+BOT);
                xflip_copy() right(l/2+0.25) cuboid([8,2.5,top],anchor=RIGHT+FWD+BOT);
                up(top) cuboid([l+0.5,2.5,2.5],anchor=FWD+TOP);
            }
            left(l/2+0.25) cuboid([2.5,w+5,top],anchor=RIGHT+BOT);
            right(l/2+0.25) up(2.79) cuboid([2.5,w+5,top-2.79],anchor=LEFT+BOT); // gate
        }
        right(wheel_x) {
            back(5.75) cuboid([42,1.5,2.79],anchor=FWD+BOT);
            back(7.25) up(wheel_z) difference() { // motor plate
                up(21) cuboid([42,3,46],anchor=FWD+TOP);
                back(1.5) xrot(90) {
                    cyl(d=22.5,h=3+2*ep);
                    grid_copies(31,n=2) cyl(d=3.4,h=3+2*ep);
                }
            }
        }
    }
}
// !track(); // print

track();
up(1.27) xrot(90) {
    right(0.25+travel%l) pin_header();
    if (fed>0) right(0.25+travel%l+l) pin_header();
    right(0.25) ycopies(2.54,n=capacity-1-fed,sp=2.54) pin_header();
    right(wheel_x) fwd(r) {
        zrot(a) wheel();
        down(10.25) nema17_pancake(a);
    }
}
