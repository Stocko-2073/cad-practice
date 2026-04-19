include <NopSCADlib/lib.scad>
include <BOSL2/std.scad>
include <BOSL2/attachments.scad>

//                                              corner  body    boss    boss          shaft               cap         thread black  end    shaft    shaft
//                                side, length, radius, radius, radius, depth, shaft, length,      holes, heights,    dia,   caps,  conn,  length2, bore
NEMA17_23     = ["NEMA17_23",     42.3, 22.5,   53.6/2, 25,     11,     2,     5,     24.5,        31,    [10,    8], 3,     false, false, 0,       0];

module stepper(anchor=CENTER,spin=0,orient=UP) {
    s=[NEMA17_23[1],NEMA17_23[1],NEMA17_23[2]];
    tag("keep") attachable(anchor,spin,orient,size=s) {
        up(NEMA17_23[2]/2) NEMA(NEMA17_23,jst_connector=true);
        children();
    }
}

module m5_nyloc() {
    color("#aaa") 
    xrot(180) nut(M5_nut,nyloc=true);
}

module ext(l,anchor=CENTER,spin=0,orient=UP) {
    color("#888")
    attachable(anchor,spin,orient,size=[20,20,l]) {
        extrusion(E2020, l);
        children();
    }
}

module gt2_pulley(anchor=CENTER,spin=0,orient=UP) {
    attachable(anchor,spin,orient,d=16,l=14) {
        down(7.75) pulley(GT2x20ob_pulley);
        children();
    }
}

module gt2belt(points,open=false) {
    belt(GT2x6, points, open=open);
}

module coupler() {
    //                                  L   D        d1   d2 flex?
    SC_5x5_flex   = [ "SC_5x5_flex",    15, 16,    5,   5, false ];
    shaft_coupling(SC_5x5_flex);
}