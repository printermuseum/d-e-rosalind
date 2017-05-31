module LM10LUU(){
    cylinder(d=19, h=55);
}

627ZZ(true);

module 627ZZ(hq=false){
    bearing(7,19,7,hq);
}

module bearing(id, od, h, hq=false){
    if (hq){
        difference(){
            hull(){
                translate([0,0,0]) cylinder(d=od-1,h=1);
                translate([0,0,1]) cylinder(d=od,h=1);
                translate([0,0,h-1]) cylinder(d=od,h=1);
                translate([0,0,h]) cylinder(d=od-1,h=1);
            }
            hull(){
                translate([0,0,-1])  cylinder(d=id+1,h=1);
                translate([0,0,+1]) cylinder(d=id,h=0.01);
            }
            hull(){
                translate([0,0,h]) cylinder(d=id,h=1);
                translate([0,0,h+1]) cylinder(d=id+1,h=1);
            }
            translate([0,0,-5]) cylinder(d=id,h=h+5);
        }
        
    } else {
        difference(){
            cylinder(d=od,h=h);
            cylinder(d=id,h=h);
        }
    }
}
