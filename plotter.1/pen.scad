include <BOSL2/std.scad>
include <globals.scad>

cyl(d=10,l=94,anchor=BOT);
up(94) cyl(d=8,l=5,anchor=BOT);
cyl(d2=8,d1=7.5,l=18,anchor=TOP);
down(18) {
    cyl(d=8,l=1,anchor=BOT,rounding=0.5);
    cyl(d=4.5,l=6,anchor=TOP);
    down(6)
        cyl(d=1.2,l=6,anchor=TOP);
}
