
rotate([90,180,90]) AluProfile40(30);

module AluProfile40(height){
    color("silver") linear_extrude(height = height, center = true, convexity = 10)
        import("../alu section 40_xploded.dxf");
}
