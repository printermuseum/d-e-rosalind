include <general-values.scad>

module belt(start, end){
    color("DarkSlateGray"){
        fac = belt_thickness/(sqrt(pow(start[1]-end[1],2)+pow(end[0]-start[0],2)));
        diff=[fac*(start[1]-end[1]),fac*(end[0]-start[0])];
        startp=start+diff;
        endp=end+diff;
//        echo(start,startp);
//        echo(end,endp);
        linear_extrude(height = belt_width) polygon([start,startp,endp,end]);
    }
}

belt([30,50],[100,30]);