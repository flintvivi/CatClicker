// class to handle info about a shop item
class Item {
  // image
  PImage image;
  
  // how many are purchased
  int owned, maxOwned;
  
  // shopping info
  long initialCost, cost, maxCost;
  float costIncreaseMult;
  boolean canAfford;
  
  // what it does
  byte effect;
  
  public Item(long cost, float mult, long maxCost, byte effect, PImage image) {
    this.image = image;
    this.image.resize(width/8, height/8);
    this.cost = cost;
    costIncreaseMult = mult;
    this.maxCost = maxCost;
    this.effect = effect;
    maxOwned = -1; // no limit
    
    // initial check
    canAfford = (cat.clicks >= this.cost);
  }
  
  public Item(int cost, float mult, int maxCost, int maxOwned, byte effect, PImage image) {
    this.image = image;
    this.image.resize(width/8, height/8);
    this.cost = cost;
    this.initialCost = cost;
    costIncreaseMult = mult;
    this.maxCost = maxCost;
    this.effect = effect;
    this.maxOwned = maxOwned;
    
    // initial check
    canAfford = (cat.clicks >= this.cost);
  }
  
  // lol
  boolean rYouRichEnough() { 
    canAfford = (cat.clicks >= cost);
    return canAfford;
  }
  
  // check to see if its too expensive
  void checkCost() {
    if (this.cost > this.maxCost) {
      this.cost = this.maxCost;
    }
  }
  
  // for remeowths
  void reset() {
    cost = initialCost;
    owned = 0;
  }
}
