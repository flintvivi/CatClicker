// class to store various information about the cat
class Cat {
  // pos, size, visibility
  float x, y;
  int w; // width, height will be scaled proportionately
  float circleRad; // circle behind the cat that's actually its "click"box
  
  // cosmetics
  byte currentCat; // index of current cat in cats array
  
  // score, rebirths, etc
  long clicks;
  int remeowths;
  float mult;
  
  public Cat() {
    x = width/4;
    y = height/2;
    w = 125;
    circleRad = w;
    
    // start with Peanut by default
    currentCat = PEANUT; 
    
    clicks = 0;
    mult = 1;
    remeowths = 0;
  } //<>//
  
  void remeowth() {
    remeowths++;
    
    // reset Cat stuff
    clicks = 100 * remeowths;
    mult = 1 + remeowths;
    
    // reset item counts
    // spring, feeder, catnip, zoomies, box, litterBox, moreCats
    spring.reset();
    feeder.reset();
    catnip.reset();
    zoomies.reset();
    box.reset();
    litterBox.reset();
    moreCats.reset();
  }
}
