import processing.sound.*;
SoundFile [] meows = new SoundFile[3];

Cat cat;
PImage [] cats = new PImage[10];
PImage bgImage;
String [] catFiles, soundFiles; 
boolean keyIsReleased = true;

// cat indexes in cats[]
final byte BUTTER = 0;
final byte CORDUROY = 1;
final byte HALO = 2;
final byte JELLY = 3;
final byte LEFTY = 4;
final byte MIDNIGHT = 5;
final byte PEANUT = 6;
final byte PURRMONSTER = 7;
final byte SOCKS = 8;
final byte SPOOKY = 9;

// shop item effects (these are just for reference icl)
final byte MULT = 0;
final byte AUTOCLICK = 1;
final byte SPECIAL = 2;

// items
Item spring, feeder, catnip, zoomies, box, litterBox, moreCats, remeowth;


void setup() {
  size(800, 800);
  frameRate(30);
  PFont font = loadFont("HelveticaNeue-64.vlw");
  textFont(font);
  
  cat = new Cat();
  
  // items yayyy
  spring = new Item(100, 1.1, 1000000, MULT, loadImage("spring.png"));
  feeder = new Item(250, 1.2, 1000000, AUTOCLICK, loadImage("autofeeder.png"));
  
  // multiplies ALL of your meows/sec by the amount you have
  catnip = new Item(1000, 1.5, 1000000, SPECIAL, loadImage("catnip.png"));
  
  // shortens the time between auto clicks by 0.5s
  zoomies = new Item(10000, 1, 1, 10000, SPECIAL, loadImage("zoomies.jpg"));
  
  // after a meow is calculated, raises it to the nth power 
  box = new Item(50000, 2, 1000000000, SPECIAL, loadImage("box.png"));
 
  // every meow gets a random multiplier added to it from 1 to N + 1
  litterBox = new Item(25000, 1.8, 1000000000, SPECIAL, loadImage("litterbox.jpg"));
  
  // meows are calculated again for every extra cat
  moreCats = new Item(100000, 2, 1000000000, SPECIAL, loadImage("moreCats.jpg"));
  
  // remeowth (rebirth) resets all stats and items, but gain permanent mult and starting meows
  remeowth = new Item(1000000, 1.25, 1000000000, SPECIAL, loadImage("remeowth.jpg"));
  
  // cat loading
  catFiles = loadStrings("cats.txt");
  byte loadedCats = loadCats(catFiles);
  if (loadedCats != -1) {
    println("Error! Unable to load " + catFiles[loadedCats]);
    exit();
  }
  else {
    println("Cats loaded!");
  }
  
  soundFiles = loadStrings("meows.txt");
  byte loadedMeows = loadMeows(soundFiles);
  if (loadedMeows != -1) {
    println("Error! Unable to load " + soundFiles[loadedMeows]);
    exit();
  }
  else {
    println("Meows loaded!");
  }
  
  
  bgImage = loadImage("MyHouse.jpg");
  bgImage.resize(width, height);
}

void draw() {
  background(0);
  
  // drawing
  drawCat();
  drawClicks();
  drawShop();
  drawItems();
  
  // ticking
  tickAutoClicks();
}

/* CLICKING AND PUSHING BUTTONS */
void mouseClicked() {
  if (dist(mouseX, mouseY, cat.x, cat.y) <= cat.circleRad) {
    meow();
  }
  // if we are clicking in the shop
  if (mouseX >= width/2) {
    // spring item box
    if (mouseY <= height/8) {
      if (spring.rYouRichEnough() == true) {
        cat.clicks -= spring.cost;
        spring.cost *= spring.costIncreaseMult;
        spring.checkCost();
        spring.owned++;
      } 
    }
    // autofeeder item box
    if (mouseY <= height/4 && mouseY >= height/8) {
      if (feeder.rYouRichEnough() == true) {
        cat.clicks -= feeder.cost;
        feeder.cost *= feeder.costIncreaseMult;
        feeder.checkCost();
        feeder.owned++;
      }
    }
    // catnip item box
    if (mouseY <= height/2.666 && mouseY >= height/8) {
      if (catnip.rYouRichEnough() == true) {
        cat.clicks -= catnip.cost;
        catnip.cost *= catnip.costIncreaseMult;
        catnip.checkCost();
        catnip.owned++;
      }
    }
    // zoomies item box
    if (mouseY <= height/2 && mouseY >= height/2.666) {
      if (zoomies.rYouRichEnough() == true && zoomies.owned <= 0) {
        cat.clicks -= zoomies.cost;
        zoomies.owned++;
      }
    }
    // box item box (haha)
    if (mouseY >= height - height/2 && mouseY <= height - height/2 + height/8) {
      if (box.rYouRichEnough() == true) {
        cat.clicks -= box.cost;
        box.cost *= box.costIncreaseMult;
        box.checkCost();
        box.owned++;
      }
    }
    // litterbox item box
    if (mouseY >= height - height/2.666 && mouseY <= height - height/4) {
      if (litterBox.rYouRichEnough() == true) {
        cat.clicks -= litterBox.cost;
        litterBox.cost *= litterBox.costIncreaseMult;
        litterBox.checkCost();
        litterBox.owned++;
      }
    }
    // more cats item box
    if (mouseY >= height - height/4 && mouseY <= height - height/8) {
      if (moreCats.rYouRichEnough() == true) {
        cat.clicks -= moreCats.cost;
        moreCats.cost *= moreCats.costIncreaseMult;
        moreCats.checkCost();
        moreCats.owned++;
      }
    }
    // re-meowth item box
    if (mouseY >= height - height/8 && mouseY <= height) {
       if (remeowth.rYouRichEnough() == true) {
         cat.remeowth();
         remeowth.cost *= remeowth.costIncreaseMult;
         remeowth.checkCost();
       }
    }
  }
}

void keyPressed() {
  if (key == CODED) {
    
    if (keyCode == RIGHT) {
      if (cat.currentCat + 1 > SPOOKY) {
        // wrap around
        cat.currentCat = BUTTER;
      }
      else {
        cat.currentCat++;
      }
    }
    
    if (keyCode == LEFT) {
      if (cat.currentCat - 1 < 0) {
        // wrap around
        cat.currentCat = SPOOKY;
      }
      else {
        cat.currentCat--;
      }
    }
    
  }
  if ((key == ' ' || key == ENTER || key == RETURN) && keyIsReleased) {
    meow();
    keyIsReleased = false;
  }
  // DEBUG
  if (key == 'z') {
    println(++zoomies.owned + " zoomies");
  }
  if (key == 'c') {
    println(++catnip.owned + " catnips");
  }
  if (key == 's') {
    println(++spring.owned + " springs");
  }
  if (key == 'f') {
    println(++feeder.owned + " feeders");
  }
}

/* TICKING AKA EVENTS OVER TIME */
void tickAutoClicks() {
  if (zoomies.owned == 0) {
    if (frameCount % 30 == 0) {
      meowOverTime();
    }
  }
  else {
    if (frameCount % 15 == 0) {
      meowOverTime();
    }
  }
}

/* DRAWING FUNCTIONS */
void drawCat() {
  // cat
  fill(255, 150);
  tint(255, 255);
  noStroke();
  circle(cat.x, cat.y, cat.circleRad * 2);
  fill(255);
  imageMode(CENTER);
  image(cats[cat.currentCat], cat.x, cat.y);
  
  // cat name
  stroke(0);
  textAlign(CENTER);
  textSize(24);
  // drop shadows :3
  fill(100);
  text(catFiles[cat.currentCat].substring(0, catFiles[cat.currentCat].length() - 4), cat.x + 1, height - height/7 + 1);
  textSize(16);
  text("Use L/R arrow keys to change cat", cat.x + 1, height - height/10 + 1);
  
  // cat name real
  textSize(24);
  fill(255);
  text(catFiles[cat.currentCat].substring(0, catFiles[cat.currentCat].length() - 4), cat.x, height - height/7);
  textSize(16);
  text("Use L/R arrow keys to change cat", cat.x, height - height/10);
}

void drawClicks() {
  fill(200, 150);
  rect(0, height/16, width/2, height/8);
  textAlign(CENTER);
  textSize(24);
  fill(255);
  text(str(cat.clicks).substring(0, str(cat.clicks).length() - 2) + " meows", width/4, height/7 - height/128);
  textSize(12);
  text(((feeder.owned * (catnip.owned + 1)) * (zoomies.owned + 1)) + " meows/sec", width/4, height/7 + height/64);
}

void drawShop() {
  fill(170, 150);
  rect(width/2, 0, width/2, height);
}

void drawItems() {
  // based on coordinates from drawShop()
  float baseX = width/2;
  float baseY = 0;
  imageMode(CORNER);
  
  // spring
  fill(255, 150);
  rect(baseX, baseY, width, height/8);
  
  tint(255, 255);
  image(spring.image, baseX, baseY);
  
  fill(0);
  textSize(24);
  textAlign(LEFT);
  text("Spring" + " (" + spring.owned + ")", baseX + width/8 + 5, baseY + height/16);
  textSize(12);
  text("Cost: " + spring.cost + "\nIncreases amount of meows per click", 
        baseX + width/8 + 5, baseY + height/12);
  textSize(24);
  
  
  // auto feeders
  fill(255, 150);
  rect(baseX, height/8, width, height/8);
  
  tint(255, 255);
  image(feeder.image, baseX, height/8);
  
  fill(0, 255);
  textSize(24);
  textAlign(LEFT);
  text("Autofeeder" + " (" + feeder.owned + ")", baseX + width/8 + 5, baseY + height/5);
  textSize(12);
  text("Cost: " + feeder.cost + "\nIncreases amount of meows per second", 
        baseX + width/8 + 5, baseY + height/4.5);
  textSize(24);
  
  // catnip
  fill(255, 150);
  rect(baseX, height/4, width, height/8);
  
  tint(255, 255);
  image(catnip.image, baseX, height/4);
  
  fill(0, 255);
  textSize(24);
  text("Catnip" + " (" + catnip.owned + ")", baseX + width/8 + 5, baseY + height/3.2);
  textSize(12);
  text("Cost: " + catnip.cost + "\nMultiples meows/sec by amount owned", 
        baseX + width/8 + 5, baseY + height/3);
  
  // zoomies
  fill(255, 150);
  rect(baseX, height/2.6666, width, height/8);
  
  tint(255, 255);
  image(zoomies.image, baseX, height/2.6666);
  
  fill(0, 255);
  textSize(24);
  text("Zoomies" + " (" + zoomies.owned + ")", baseX + width/8 + 5, baseY + height/2.3);
  textSize(12);
  text("Cost: " + zoomies.cost + "\nHalves time between autoclicks (max. 1)", 
        baseX + width/8 + 5, baseY + height/2.2);
  
  // boxes
  fill(255, 150);
  rect(baseX, height - height/2, width, height/8);
  
  tint(255, 255);
  image(box.image, baseX, height - height/2);
  
  fill(0, 255);
  textSize(24);
  text("Box" + " (" + box.owned + ")", baseX + width/8 + 5, baseY + (height - height/2.3));
  textSize(12);
  text("Cost: " + box.cost + "\nAfter calculating a meow,\nraises it to the Nth power",  
        baseX + width/8 + 5, baseY + (height - height/2.4));
  
  // litter boxes
  fill(255, 150);
  rect(baseX, height - height/2.6666, width, height/8);
  
  tint(255, 255);
  image(litterBox.image, baseX, height - height/2.6666);
  
  fill(0, 255);
  textSize(24);
  text("Litter Box" + " (" + litterBox.owned + ")", baseX + width/8 + 5, baseY + (height - height/3.2));
  textSize(12);
  text("Cost: " + litterBox.cost + "\nMultiplies meows by a\nrandom amount between 1 and N + 1",
        baseX + width/8 + 5, baseY + (height - height/3.4));
        
  // more cats
  fill(255, 150);
  rect(baseX, height - height/4, width, height/8);
  
  tint(255, 255);
  image(moreCats.image, baseX, height - height/4);
  
  fill(0, 255);
  textSize(24);
  text("More Cats" + " (" + moreCats.owned + ")", baseX + width/8 + 5, baseY + (height - height/5));
  textSize(12);
  text("Cost: " + moreCats.cost + "\nMeows are calculated again for every extra cat",
      baseX + width/8 + 5, baseY + (height - height/5.5));
  
  // re-meowth button
  fill(255, 150);
  rect(baseX, height - height/8, width, height/8);
  
  tint(255, 255);
  image(remeowth.image, baseX, height - height/8);
  
  fill(0, 255);
  textSize(24);
  text("Re-meowth" + " (" + cat.remeowths + ")", baseX + width/8 + 5, baseY + (height - height/13));
  textSize(12);
  text("Cost: " + remeowth.cost + "\nResets your meows and items,\nbut gain permanent mult and starting meows",
        baseX + width/8 + 5, baseY + (height - height/16));
}

/* FILE FUNCTIONS */
byte loadCats(String [] files) {
  for (byte i = 0; i < files.length && i < cats.length; i++) {
    cats[i] = loadImage(files[i]);
    if (cats[i] == null) {
      // an error occured!
      return i;
    }
    else {
      cats[i].resize(cat.w, 0);
    }
  }
  // all is well
  return -1;
}

byte loadMeows(String [] files) {
  for (byte i = 0; i < files.length; i++) {
    meows[i] = new SoundFile(this, files[i]);
    if (meows[i] == null) {
      // erm!
      return i;
    }
  }
  return -1;
}

/* MISC */
void meow() {
  for (int i = 0; i <= moreCats.owned; i++) {
    if (box.owned != 0) {
      cat.clicks += pow((1 + spring.owned) * (1 + catnip.owned), box.owned) * random(1, litterBox.owned + 1);
      meows[(int) random(0, 3)].play();
    }
    else {
      cat.clicks += (1 + spring.owned) * (1 + catnip.owned) * random(1, litterBox.owned + 1);
      meows[(int) random(0, 3)].play();
    }
  }
}

void meowOverTime() {
  for (int i = 0; i <= moreCats.owned; i++) {
    if (box.owned != 0) {
      cat.clicks += pow(feeder.owned * (1 + catnip.owned), box.owned) * random(1, litterBox.owned + 1);
    }
    else {
      cat.clicks += feeder.owned * (1 + catnip.owned) * random(1, litterBox.owned + 1);
    }
  }
}

void keyReleased() {
  keyIsReleased = true;
}
