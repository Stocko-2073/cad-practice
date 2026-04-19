include <BOSL2/std.scad>
include <BOSL2/screws.scad>
// include <BOSL2/ball_bearings.scad>
use <nop.scad>
include <BOSL2/nema_steppers.scad>
include <../globals.scad>

$fn=0; $fa=1; $fs=$preview?0.5:0.25;
ep=0.01;
$slop=0.2;

colors=["#f44","#f84","#4af","#4f4","#ff0","#888","#444"];

module m5_screw(l) {
    color("#aaa") 
        screw("M5",head="button",atype="head",anchor=BOT,length=l) children();
}

module m3_screw(l) {
    color("#aaa") 
        screw("M3",head="button",atype="head",anchor=BOT,length=l) children();
}

module pen(color="#f84") {
    color(color) {
        cyl(d=10,l=94,anchor=BOT);
        up(94) cyl(d=8,l=5,anchor=BOT);
        cyl(d2=8,d1=7.5,l=18,anchor=TOP);
        down(18) {
            cyl(d=8,l=1,anchor=BOT,rounding=0.5);
            cyl(d=4.5,l=6,anchor=TOP);
            down(6)
                cyl(d=1.2,l=6,anchor=TOP);
        }
    }
}

module pom(anchor=CENTER,spin=0,orient=UP) {
    tag("keep") attachable(anchor,spin,orient,d=24-4,l=11) {
        union() {
            color("#555") difference() {
                cyl(d=24,h=11,chamfer=2.5);
                cyl(d=16,h=11+ep,chamfer=-0.3);
            }
            color("#888") difference() {
                cyl(d=16,h=11,chamfer=0.3);
                cyl(d=5,h=11+ep,chamfer=-0.3);
            }
        }
        children();
    }
}
*!pom();

module mounted_pom(anchor=CENTER,spin=0,orient=UP) {
    pom(orient=orient,anchor=anchor)
        attach(CENTER) up(5.5) {
            up(5.75) {
                m5_screw(20);
                tag("remove") 
                screw_hole("M5",l=20,head="button",atype="head",anchor=BOT,counterbore=40,tolerance="tap");
            }
            down(11.1) m5_nyloc();
        }
}

module drive_mechanism_form() {
    wall=2;
    tag_conv_hull() {
        down(30) right(12) xcyl(d=25+wall*2,h=40,anchor=RIGHT,chamfer1=6-wall);
        yflip_copy() back(y_carriage_w/2) up(10) right(12) 
            xcyl(d=25+wall*2,h=40,anchor=RIGHT,chamfer1=6-wall);
        up(46+20-(6-wall)) right(12) {
            yflip_copy() fwd(25/2) xcyl(r=6-wall,h=40,anchor=RIGHT,chamfer1=6-wall);
        }
    }
}

module drive_mechanism_hollow(h=18.5) {
    right(ep) tag_conv_hull("remove") {
        down(30) right(12) xcyl(d=25,h=h,anchor=RIGHT);
        yflip_copy() back(y_carriage_w/2) up(10) right(12) 
            xcyl(d=25,h=h,anchor=RIGHT);
        up(42-6) right(12) {
            yflip_copy() fwd(30/2+2) xcyl(r=4,h=h,anchor=RIGHT);
        }
    }
}

module drive_mechanism_shell() {
    drive_mechanism_form();
    tag("remove") drive_mechanism_hollow();
}

module x_drive_mechanism_form() {
    wall=2;
    h=42;
    ch2=1.75;
    right(14) tag_conv_hull() {
        down(30) xcyl(d=25+wall*2,h=h,anchor=RIGHT,chamfer1=4-wall,chamfer2=ch2);
        yflip_copy() back(y_carriage_w/2) up(10) 
            xcyl(d=25+wall*2,h=h,anchor=RIGHT,chamfer1=4-wall,chamfer2=ch2);
        up(40-(4-wall)) {
            yflip_copy() fwd(30/2+3) xcyl(r=6-wall,h=h,anchor=RIGHT,chamfer1=4-wall,chamfer2=ch2);
        }
    }
}

module x_drive_mechanism_shell() {
    x_drive_mechanism_form();
    tag("remove") right(2) drive_mechanism_hollow(21.5);
    up(38) right(12) {
        tag("keep") hull() yflip_copy() back(8) {
            xcyl(d=7,h=18,anchor=RIGHT);
            back(7) up(7/2) xcyl(d=1,h=18,anchor=RIGHT+TOP);
        }
    }
    up(27) right(12) yflip_copy() back(25.15) {
        tag("remove") xcyl(d=8.5,h=3,anchor=LEFT);
        tag("keep") difference() {
            hull() {
                xcyl(d=7,h=18,anchor=RIGHT);
                back(6) down(7/2+2) xcyl(d=1,h=18,anchor=RIGHT+DOWN);
                fwd(2) up(7/2+4) xcyl(d=1,h=18,anchor=RIGHT+TOP);
            }
            screw_hole("M3",l=20,head="button",atype="head",orient=RIGHT,anchor=BOT,counterbore=40,tolerance="tap");
        }
    }
    down(24.8) right(12) yflip_copy() back(15.5) {
        tag("remove") xcyl(d=8.5,h=3,anchor=LEFT);
        tag("keep") difference() {
            hull() {
                xcyl(d=7,h=18,anchor=RIGHT);
                fwd(1) down(7/2+4) xcyl(d=1,h=18,anchor=RIGHT+DOWN);
                back(4) up(7/2+0.15) xcyl(d=1,h=18,anchor=RIGHT+TOP);
            }
            screw_hole("M3",l=20,head="button",atype="head",orient=RIGHT,anchor=BOT,counterbore=40,tolerance="tap");
        }
    }
}

module x_drive_mechanism_lid() {
    wall=2;
    h=wall+1.75;
    ch=h-wall+$slop;
    zrot(-90) 
    diff() {
        tag_conv_hull() {
            down(30) xcyl(d=25-$slop,h=h,anchor=LEFT,chamfer2=ch,chamfer1=1);
            yflip_copy() back(y_carriage_w/2) up(10)
                xcyl(d=25-$slop,h=h,anchor=LEFT,chamfer2=ch,chamfer1=1);
            up(38-wall) {
                yflip_copy() fwd(30/2+2) xcyl(r=6-wall,h=h,anchor=LEFT,chamfer2=ch,chamfer1=1);
            }
        }
        up(27) yflip_copy() back(25.15) xcyl(d=8.5-$slop*2,h=wall,anchor=LEFT,chamfer2=0.25,chamfer1=0.25);
        down(24.8) yflip_copy() back(15.5) xcyl(d=8.5-$slop*2,h=wall,anchor=LEFT,chamfer2=0.25,chamfer1=0.25);

        right(wall+ep) {
            up(27) yflip_copy() back(25.15) {
                yrot(90) tag("keep") children(); // M3 screw
                screw_hole("M3",l=20,head="button",atype="head",orient=RIGHT,anchor=BOT,counterbore=40,tolerance="tap");
            }
            down(24.8) yflip_copy() back(15.5) {
                yrot(90) tag("keep") children(); // M3 screw
                screw_hole("M3",l=20,head="button",atype="head",orient=RIGHT,anchor=BOT,counterbore=40,tolerance="tap");
            }
        }
    }
}
*!nop() {
    diff() x_drive_mechanism_shell();
    right(12) x_drive_mechanism_lid() m3_screw(20);
}

module drive_mechanism() {
    diff() {
        children(0); // shell
        up(18) left(14.25) {
            right($slop) tag("remove") cuboid([43,43,43],anchor=RIGHT,chamfer=4+$slop,edges="X");
            yrot(90) {
                tag("remove") nema_mount_mask(size=17,depth=40,l=0,anchor=BOT);
                children(1); // stepper();
            }
        }
        up(18) {
            right(4.5) tag("keep") children(2); // gt2_pulley(orient=RIGHT,anchor=TOP);
        }
        yflip_copy() back(y_carriage_w/2) {
            up(10) left(6.5) tag("keep") difference() {
                xcyl(d=9,h=1-$slop,anchor=LEFT);
                right(ep) xcyl(d=5,h=1,anchor=LEFT);
            }
            children(3); // mounted_pom
        }
        down(20) children(4); // mounted_pom
        up(46) left(10+$slop*2) tag("remove") {
            cuboid([20+20+$slop,20+$slop,20+$slop],anchor=LEFT+BOT);
            left(5) up(10+$slop) {
                if($children>5) yrot(-90) tag("keep") children(5); // m5_screw(20);
                screw_hole("M5",l=20,head="button",atype="head",orient=LEFT,anchor=BOT,counterbore=40,tolerance="tap");
            }
        }
        up(4+$slop) left(11) tag("remove") 
            cuboid([25+$slop*2,40+y_carriage_w+$slop,26+$slop*2],anchor=TOP+LEFT);
    }
}

y_carriage_w=45;
pulley_diameter=12;
drive_bar_len=300;

size=[drive_bar_len-91,200,200];
box=[size.x+91,size.y+90,250];

// pos=[size.x/2*cos($t*360),size.y/2*sin($t*360),0];
pos=[0,0,0];
rot=[pos.x/(pulley_diameter*PI)*360,-pos.y/(pulley_diameter*PI)*360,0];

//o=box.x/2+27; right(o) xview() left(o)
module xy_robot() {
    // y carriage
    fwd(pos.y) {
        drive_mechanism() {
            drive_mechanism_shell();
            stepper(anchor=TOP);
            xrot(rot.y) gt2_pulley(orient=RIGHT,anchor=TOP);
            mounted_pom(orient=LEFT,anchor=LEFT);
            mounted_pom(orient=LEFT,anchor=RIGHT);
            m5_screw(20);
        }
        up(18) xrot(rot.y) {
            right(12.25) {
                color("#888") xcyl(d=5,l=drive_bar_len,anchor=LEFT);
                yrot(90) coupler();
            }
            right(box.x+4.5) gt2_pulley(orient=RIGHT,anchor=TOP);
        }
        right(box.x) {
            zrot(180) {
                diff() {
                    drive_mechanism_shell();
                    yflip_copy() back(y_carriage_w/2) {
                        up(10) left(11/2+2) tag("remove") {
                            difference() {
                                xcyl(d=25,h=22,anchor=LEFT);
                                left(ep) xcyl(d=7,h=2+ep*2,anchor=LEFT);
                            }
                        }
                        mounted_pom(orient=LEFT,anchor=LEFT);
                    }
                    down(30) left(11/2+2) tag("remove") {
                        difference() {
                            xcyl(d=25,h=22,anchor=LEFT);
                            left(ep) xcyl(d=7,h=2+ep*2,anchor=LEFT);
                        }
                    }
                    down(20) {
                        mounted_pom(orient=LEFT,anchor=RIGHT);
                    }
                    up(46) left(10+$slop*2) tag("remove") {
                        cuboid([20+20+$slop,20+$slop,20+$slop],anchor=LEFT+BOT);
                        left(5) up(10+$slop) {
                            screw_hole("M5",l=20,head="button",atype="head",orient=LEFT,anchor=BOT,counterbore=40,tolerance="tap");
                            yrot(-90) tag("keep") m5_screw(20);
                        }
                    }
                    up(3.5+$slop) tag("remove") cuboid([24+$slop*2,40+y_carriage_w+$slop,24.5+$slop*2],anchor=TOP);
                }
            }
        }
        up(20+21.15+5) left(10) {
            box_x=box.x+20;
            ext(box_x, orient=LEFT, anchor=TOP+LEFT);
            right(box_x/2+pos.x) {
                up(20) zrot(-90) {
                    drive_mechanism() {
                        x_drive_mechanism_shell();
                        zrot(180) stepper(anchor=TOP);
                        xrot(rot.x) gt2_pulley(orient=RIGHT,anchor=TOP);
                        mounted_pom(orient=LEFT,anchor=LEFT);
                        mounted_pom(orient=LEFT,anchor=RIGHT);
                    }
                    right(12+$slop) zrot(90) children();
                }
            }
            up(20) {
                up(12) xrot(90) gt2belt([
                    [0,-2,-15],
                    [(box_x-y_carriage_w)/2+pos.x,0,-13],
                    [box_x/2+pos.x,6,6],
                    [(box_x+y_carriage_w)/2+pos.x,0,-13],
                    [box_x,-2,-15],
                ],open=true);
                right(box_x/2) xflip_copy() right(box_x/2-10) {
                    m5_screw(6);
                }
            }
        }
    }

    right(box.x/2) xflip_copy() left(box.x/2) {
        ext(box.y, orient=BACK, anchor=FWD);

        fwd(box.y/2) 
        up(12) yrot(90) zrot(90) gt2belt([
            [0,-2,-15],
            [(box.y-y_carriage_w)/2-pos.y,0,-13],
            [box.y/2-pos.y,6,6],
            [(box.y+y_carriage_w)/2-pos.y,0,-13],
            [box.y,-2,-15],
            //[box.y/2+1,8,6],
        ],open=true);

        yflip_copy() fwd(box.y/2-10) {
            m5_screw(6);
        }

        // Legs
        left(10) yflip_copy() fwd(box.y/2+2) diff() {
            cuboid([box.x/2+20,22,30],anchor=FWD+TOP+LEFT);
            down(20) cuboid([45,22,25],anchor=FWD+TOP+LEFT,chamfer=20,edges=[RIGHT+BOT]);
            back(12) down(10) right(10) {
                tag("remove") cuboid([20+$slop*2,20+$slop*2,20+$slop*2]);
                fwd(12) xrot(90) {
                    tag("keep") m5_screw(20);
                    tag("remove") 
                    screw_hole("M5",l=20,head="button",atype="head",anchor=BOT,counterbore=40,tolerance="tap");
                }
            }
        }        
    }
    *right(30) fwd(box.y/2-30) down(15)
    for (i=[0:len(colors)-1]) {
        if (i != 1) right(i*40) pen(colors[i]);
    }
}

module plotter() {
    x_drive_mechanism_lid() {
        m3_screw(20);
    }
    fwd(10) down(81.2) children();
}

render()
xy_robot(){
    plotter() pen();
}


echo(str("\n",
"sh ./do_mp4.sh aiab.scad ",
$vpt[0],",",$vpt[1],",",$vpt[2],",",
$vpr[0],",",$vpr[1],",",$vpr[2],",",
$vpd,
"\n"));
