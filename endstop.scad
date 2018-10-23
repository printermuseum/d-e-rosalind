endstop_height =     endstop_model=="makerbot" ? 16.2 : 16.2;
endstop_width =      endstop_model=="makerbot" ? 40   : 20  ;
endstop_thickness =  endstop_model=="makerbot" ? 7.5  : 6   ;

module endstop(type){
    if (type=="makerbot"){
        %import("lib/MakerBot_Endstop.stl");
        echo ("makerbot endstop");
        endstop_holes();
    } else if (type=="simple"){
        echo ("simple endstop switch");
        % translate([0,12,0]) rotate([90,0,180]) import("lib/Endstop_Switch.stl");
    } else if (type=="custom"){
        echo ("custom endstop switch", endstop_custom_stl);
        translate(custom_endstop_translation_matrix) rotate(custom_endstop_rotation_matrix) import(endstop_custom_stl);
    } else echo("Error, no endstop configured");
}