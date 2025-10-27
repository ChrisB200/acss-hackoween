// Made by Christopher Bonner

Maze maze;
Player player;
PGraphics sceneBuffer;
String state;
Button retry;
int count;

void setup() {
  size(850, 850);
  frameRate(60);
  state = "PLAYING";
  maze = new Maze(25, 25, 800, 800, 22, 22, 5, 8);
  player = new Player(20, 20, maze.cell_size, maze);
  retry = new Button(375, 400, 100, 50);
  retry.setLabel("Retry");
  
  sceneBuffer = createGraphics(width, height);
  count = 0;
}

void draw() {
  smooth();
  background(0);
    
  
  sceneBuffer.beginDraw();
  sceneBuffer.background(0);
  
  // draw the maze and player as usual
  maze.render(sceneBuffer);
  player.render(sceneBuffer);
  
  if (state == "PLAYING") {
    maze.update(player);
    player.update();
    state = maze.check_collisions(player);
    if (state == "PLAYING") {
      state = player.check_collisions();
    }
  }
  
  sceneBuffer.endDraw();
  
  background(0);
  fill(0, 150);
  noStroke();
  rect(0, 0, width, height);
  
  if (state == "PLAYING") {
    blendMode(REPLACE); 
    fill(255);
    ellipse(player.get_center().x, player.get_center().y, 400, 400);
  
    blendMode(MULTIPLY);
  }
  
  image(sceneBuffer, 0, 0);
  blendMode(BLEND);
  
  if (state == "WIN" || state == "DEAD") {
    retry.display();
    retry.setIsVisible(true);
  }
  
   if (count <= 120) {
    count++;
    textSize(48);
    text("ESCAPE THE MAZE", 250, 350);
    text("MOVE - WASD", 305, 450);
    text("PURPLE - PORTALS", 249, 550);
    textSize(24);
    text("Made by", 500, 750);
    textSize(32);
    text("CHRISTOPHER BONNER", 500, 780);
  }
}

void keyPressed() {
  player.pressed((key == 'a' || key == 'A'), (key == 'd' || key == 'D'),
                    (key == 'w' || key == 'W'), (key == 's' || key == 'S'));
}

void keyReleased() {
  player.released((key == 'a' || key == 'A'), (key == 'd' || key == 'D'),
                    (key == 'w' || key == 'W'), (key == 's' || key == 'S'));
}

void mousePressed() {
  if (retry.isInside(mouseX, mouseY)) {
    setup();
  }
}

void mouseMoved() {
  player.get_mouse(mouseX, mouseY);
}
