
rotate([90,180,90]) AluProfile40(30);

module AluProfile40(height){
    linear_extrude(height = height, center = true, convexity = 10)
        import("/home/qwazix/Documents/thecube/alu section 40_xploded.dxf");
}
