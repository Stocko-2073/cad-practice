include <BOSL2/std.scad>
$fn=0;$fa=1;$fs=$preview?0.5:0.25;ep=0.01;

difference() {
    cyl(r=50,h=1);
    difference() {
        cyl(r=45,h=1+ep);
        difference() {
            union() {
                cyl(r=30,h=1+ep);
                cuboid([90,10,1+ep]);
                cuboid([10,90,1+ep]);
            }
            cyl(r=27,h=1+ep);
        }
        zrot_copies(n=4) {
            fillet_r=3;
            xflip_copy() {
                th1=asin((5+fillet_r)/(30+fillet_r));
                zrot(th1) right(30)
                    rounding_edge_mask(
                        ang=90+th1,spin=-th1,r=fillet_r,l=1+ep,excess=1,
                        anchor=LEFT+BACK);
                th2=asin((5+fillet_r)/(45-fillet_r));
                zrot(th2) right(45) {
                    rounding_edge_mask(
                        ang=90-th2,spin=90,r=fillet_r,l=1+ep,excess=1,
                        anchor=RIGHT+FWD);
                }
            }
        }
    }
}







