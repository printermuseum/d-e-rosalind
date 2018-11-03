
size = [2.5,50,36];
tol=.5;

//angle_fastener(size,33,10.9, taper=4);

//rotate([0,90,0]) angle_fastener([2.5,60,20],30,3+tol, stiffeners=1, taper=0);
angle_fastener([2.5,30,20],30,5,stiffeners=1);


module angle_fastener(size=[2.5,30,20], hole_position=25, hole_diameter=3, hole_position2 = undef, hole_diameter2 = undef, stiffeners = 1, taper = 0, tolerance = 0.5, multiple_holes = true){
    hole_diameter2 = hole_diameter2==undef ? hole_diameter : hole_diameter2;
    hole_position2 = hole_position2==undef ? hole_position : hole_position2;
    translate([-size[0],0,0]) face(size, hole_position, hole_diameter+tolerance, taper, multiple_holes = multiple_holes);
    
    translate([0,size[0],size[2]]) rotate([0,180,90]) face(size, hole_position2, hole_diameter2+tolerance, taper,  multiple_holes = multiple_holes);
    if (stiffeners > 0) {
        linear_extrude(height = 2) polygon([[-size[1],0],[0,0],[0,size[1]]]);
        translate([0,0,size[2]-stiffeners]) linear_extrude(height = stiffeners) polygon([[-size[1],0],[0,0],[0,size[1]]]);
    }
}

module face(size, hole_position, hole_diameter, taper = 0, multiple_holes = true){
    difference(){
        cube(size);
        if(multiple_holes){
            for(i=[hole_position/2:hole_position:size[1]-hole_position/2]) {
                hole(i);
            }
        } else {
            hole(hole_position);
        }
    }
    module hole(position){
        translate([-0.01, position,size[2]/2]) rotate([0,90,0]) cylinder(d=hole_diameter+taper, d2=hole_diameter, h=size[0]+0.02);
    }
}

function angle_fastener_size() = size;