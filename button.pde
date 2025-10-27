class Button {
  float x;
  float y;
  float w;
  float h;
  String label;
  boolean isVisible;
  
  Button(float xp, float yp, float wd, float ht) {
    x = xp;
    y = yp;
    w = wd;
    h = ht;
    label = "";
    isVisible = false;
  }
  
  public void display() {
    fill(255, 255, 255);
    rect(x, y, w, h);
    textSize(16);
    fill(0);
    text(label, x + w / 2 - 15, y + h / 2);
  }
  
  public void setLabel(String l) {
    label = l;
  }
  
  public boolean isInside(float mx, float my) {
    if (isVisible) {
      if (mx >= x && mx <= x + w && my >= y && my <= y + h) {
        return true;
      }
    }
    return false;
  }
  
  public void setIsVisible(boolean v) {
    isVisible = v;
  }
}
