include <BOSL2/std.scad>
include <BOSL2/screws.scad>
$fn=0;$fa=1;$fs=$preview?0.5:0.25;ep=0.01;

w=51; l=71; h=30;
wall=3;
inset=7;
overlap=3;

module pcb() color("#3638") up(ep)cuboid([70,50,1.6-ep*2],anchor=BOT);

module form() cuboid([l+(wall+inset)*2,w+wall*2,h+wall],
    rounding=3,except=TOP,anchor=BOT);

module clamp() difference() {
    difference() {
        cuboid([inset+overlap,w-inset*2-1,wall],anchor=BOT+RIGHT);
        up(wall) left(inset/2)
            screw_hole("M3",l=11,head="socket",atype="head",anchor=BOT,tolerance="tap");
    }
}

module lid() {
    color("#cccc") difference() {
        cuboid([l+inset*2+wall-1,w+wall-1,wall],rounding=2,edges="Z",anchor=TOP);
        xflip_copy() yflip_copy() back(w/2-wall) right((l+inset*2)/2-wall) up(ep) {
            screw_hole("M3",l=11,head="socket",atype="head",anchor=BOT,tolerance="tap");
        }
    }
}

intersection() {
    form();
    union() {
        difference() {
            form();
            up(h+wall+ep) {
                cuboid([l+inset*2+wall,w+wall,wall],rounding=2,edges="Z",anchor=TOP);
                cuboid([l+inset*2,w,h+ep],rounding=1,except=TOP,anchor=TOP);
            }
        }

        xflip_copy() {
            right((l+inset*2)/2) {
                difference() {
                    cuboid([inset+overlap,w+wall*2,wall+inset],anchor=BOT+RIGHT);
                    up(wall*2+inset+1.6) left(inset/2) 
                        screw_hole("M3",l=11,head="socket",atype="head",anchor=BOT,tolerance="tap");
                }
                yflip_copy() back(w/2)
                difference() {
                    cyl(r=inset,h=h,anchor=BOT);
                    left(wall) fwd(wall) up(h+ep)
                    screw_hole("M3",l=11,head="socket",atype="head",anchor=BOT,tolerance="tap");
                }
                up(wall+inset+1.6) color("#848") clamp();
            }
        }
    }
}
up(h+wall+ep) lid();

up(wall+inset) pcb();