include <lib/PRZutility.scad>

Y_carriage();

module Y_carriage (right = false) {
mirrorx (right)
  difference() {
    union() {
      hull() { // pinch screw/ idler axis
        duplx (-11) cylz (-10,15,  -8,-6,0);
        cubez (14,6,10,  -8,-11.5,-10/2);
        cubez (14,2,6,   -8,14,-6/2);
      }  
//      hull() { // pinch screw ext
//        cylz  (-8, 15,   8.5,10,0);
//        cubez (5,2,15,   7,16.5,-15/2);
//        cubez (5,2,15,   2,0,-15/2);
//      }
//      cyly (-18,32,      0,1.5,0, 40);  // Y bearing holder
//      cubez (12,15,18,  -6,10,-18/2);  
    //x rods holder
    translate([2,0,0]){  
          hull() {
            cubez (12,14,24, -10,10,-12);  
            cubez (10,12,10, -11,5,-5);  
          }
          hull() {
            dmirrorz()  // X rods holes
              cylx (14,12, -10-6,10,12, 32,0);
            cubey (12,4,33,  -10,13.5); 
          } 
          //flat part vertical
          cubey (5,4,37.5, -10,13.5); 
          difference () {
            cylz (-6.5,37.5,  -10, 14.5);
            cubey (12,4,40,  -10,13.5+4); 
          }  
      }
//      3rd leg
//      hull() {
//        cone3x (9.5,5, 12,5,0 ,-24,-12,0);  
//        cubex (12,2,7,  -23.5,-7,0);
//      }
    }  //:: then whats removed
    cylz (-3,66,  -10, 14.5);
//    cylx (-4,-20, 0,-12,0);  //X axis reinforcment rod
    dmirrorz()  // X rods holes
      cylx (6,-15, 0,10,12);
    cyly (-12, 99); // LM66UU space
    duplx (-11) cylz (-4,66, -8,-6,0); // pinch screw/ idler axis
//    cylz (-3,66, 9,10,0); // pinch scew ext
//    dmirrorz()  // X axis
//      cyly (-3,66,   3,15,17);
//    cubex (20,20,1.2, 0,10); // cut external
//    cubex (12,20,1.2, -14,-9); // cut internal
    dmirrorz ()
      cubex (20,10,1.2, -20,16,12); // cut external
  }
}