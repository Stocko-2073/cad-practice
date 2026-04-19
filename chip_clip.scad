include <BOSL2/std.scad>
$fn=0;$fa=1;$fs=$preview?0.5:0.25;

$slop=0.2;
ep=0.01;
w=20;l=62;h=3;
a=12;
pad_d=22;
pivot_offset=25;
pivot_d=8;
slot_w=4;
slot_l=15;

pivot_z=pivot_d/2+pivot_offset*sin(a);

module pivot()
    fwd(pad_d/2) xrot(a) back(pad_d/2) up(1)
        children();

module form() {
    hull() {
        cyl(d=pad_d,h=1,anchor=BOT);
        pivot() cyl(d=pad_d,h=1,anchor=TOP);
    }
    pivot() intersection() {
        cyl(d=pad_d,h=10,anchor=BOT);
        union() {
            left(1) ycopies(4,n=6)
            cuboid([pad_d/2,2.2,1.2],
                chamfer=1.2,edges=TOP+FWD,
                anchor=BOT+RIGHT);

            down($slop) back(2.2+$slop*2) right(1) ycopies(4,n=6)
            cuboid([pad_d/2,2.2,1.2],
                chamfer=1.2,edges=TOP+BACK,
                anchor=BOT+LEFT);
        }
    }
    back(l) cyl(d=pad_d,h=h+0.5,anchor=BOT);
    cuboid([w,l,h+0.5],anchor=BOT+FWD);
    hull() back(pivot_offset) yflip_copy() {
        cuboid([w,pivot_offset,h],anchor=BOT+BACK);
        up(pivot_offset*sin(a)) xrot(a)
        cuboid([w,pivot_offset,h],anchor=BOT+BACK);
    }
    back(pivot_offset) up(pivot_z) {
        xcyl(d=pivot_d,h=w);
        cuboid([w,pivot_d,pivot_d/2],anchor=TOP);
    }
}

module pivot_cut(w) {
    xcyl(d=pivot_d+$slop,h=w);
    cuboid([w,pivot_d+ep,1.777],anchor=TOP);
}

module half_clip() {
    difference() {
        form();
        
        back(pivot_offset) {
            back((pivot_d+slot_w)/2) hull() {
                cyl(d=4,h=30);
                back(slot_l-slot_w) cyl(d=4,h=30);
            }

            up(pivot_z) {
                pivot_cut(w/3);
                right(w/3) pivot_cut(w/9+$slop/2);
                left(w/3) xflip_copy()
                    left(w/9) pivot_cut(w/9+$slop/2);
            }
        }

        back(pivot_offset/2) up(2) xrot(30)
            cyl(d=3,h=10,anchor=TOP,chamfer2=1);
    }
}

zrot($t*360) {
    color("#848") half_clip();

    color("#884") 
    pivot() up(2+$slop) pivot() down(1) 
        yrot(180) half_clip();
}

// half_clip(); // print
