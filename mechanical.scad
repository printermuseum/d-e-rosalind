use <lib/functions.scad>

module LM10LUU(tolerance=0){
    cylinder(d=19+tolerance, h=55);
}

module LM8UU(tolerance=0){
    cylinder(d=14+tolerance, h=24);
}

function LM8UUsize() = [14, 14, 24];

//627ZZ(true);

bearing(name="627", hq=true);

module 627ZZ(hq=false){
    bearing(7,19,7,hq);
}

module 688Z(tolerance=0, hq=false){
    bearing(8-tolerance,16+tolerance,5+tolerance,hq);
}

module bearing(id, od, h, hq=false, name=undef){
    
    if (value(name, bearings)==undef) echo(str("<font color='red'>ERROR: no such bearing ",name," </font>"));
    
    id=name!=undef?value(name, bearings)[0]:id;
    od=name!=undef?value(name, bearings)[1]:od;
    h=name!=undef?value(name, bearings)[2]:h;
    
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

function bearing_size(name) = value(name, bearings);

bearings = [
//    name   id od  h
    ["608", [8, 22, 7] ],
    ["627", [7, 19, 7] ],
    ["688", [8, 16, 5] ],
    ["623", [3, 10, 4] ],
    ["LM10UU", [10, 20, 55] ],
];

module coupler(from=5,to=8){
    color("LightGrey") cylinder(h=25, d=18);
}
