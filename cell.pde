//cell
enum Directions {
  TOP, RIGHT, BOTTOM, LEFT
}

class Wall {
  float size;
  PVector start;
  PVector end;
  boolean is_visible;
  Directions direction;
  
  Wall(int x1, int y1, int x2, int y2, Directions d) {
    this.start = new PVector(x1, y1);
    this.end = new PVector(x2, y2);
    this.direction = d;
    getSize();
    is_visible = true;
  }
  
  void render(PGraphics g) {
    if (is_visible) {
      g.stroke(255);
      g.line(start.x, start.y, end.x, end.y);
    }
  }
  
  void setIsVisible(boolean v) {
    is_visible = v;
  }
  
  void getSize() {
    switch (direction) {
      case TOP:
      case BOTTOM:
        size = end.x - start.x;
      case RIGHT:
      case LEFT:
        size = end.y - start.y;
    }
  }
  
  ArrayList<PVector> get_endpoints() {
    ArrayList<PVector> endpoints = new ArrayList<>();
    endpoints.add(start);
    endpoints.add(end);
    return endpoints;
  }
  
  PVector get_intersection(PVector rs, PVector re) {
    float x1 = start.x;
    float y1 = start.y;
    float x2 = end.x;
    float y2 = end.y;
    float x3 = rs.x;
    float y3 = rs.y;
    float x4 = re.x;
    float y4 = re.y;
    
    float denominator = ((x1 - x2) * (y3 - y4)) - ((y1 - y2) * (x3 - x4));
    
    if (denominator == 0) {
      return null; 
    }
    
    float t = (((x1 - x3) * (y3 - y4)) - ((y1 - y3) * (x3 - x4))) / denominator;
    float u = -(((x1 - x2) * (y1 - y3)) - ((y1 - y2) * (x1 - x3))) / denominator;
    
    if (t >= 0 && t <= 1 && u >= 0 && u <= 1) {
      float x = x1 + t * (x2 - x1);
      float y = y1 + t * (y2 - y1);
      return new PVector(x, y);
    }
    return null;
  }
}

class Cell {
  int vertex;
  int row;
  int col;
  int size;
  PVector maze_transform;
  // TOP, RIGHT, BOTTOM, LEFT
  Wall[] walls;
  boolean visited;
  Cell next;
  Cell parent;
  
  Cell (int vertex, int row, int col, int size, PVector transform) {
    this.vertex = vertex;
    this.row = row;
    this.col = col;
    this.size = size;
    this.next = null;
    this.visited = false;
    this.maze_transform = transform;
    this.walls = new Wall[4];
    create_walls();
  }
  
  int get_x() {
    return int(maze_transform.x + (col * size));
  }
  
  int get_y() {
    return int(maze_transform.y + (row * size));
  }
  
  void render(PGraphics g, color c) {
    g.fill(c);
    g.noStroke();
    g.rect(get_x(), get_y(), size, size);
    render_walls(g);
  }
  
  void render_walls(PGraphics g) {
    for (int i = 0; i < 4; i++) {
      walls[i].render(g);
    }
  }
  
  void create_walls() {
    Wall top = new Wall(get_x(), get_y(), get_x() + size, get_y(), Directions.TOP);
    Wall right = new Wall(get_x() + size, get_y(), get_x() + size, get_y() + size, Directions.RIGHT);
    Wall bottom = new Wall(get_x(), get_y() + size, get_x() + size, get_y() + size, Directions.BOTTOM);
    Wall left = new Wall(get_x(), get_y(), get_x(), get_y() + size, Directions.LEFT);
    walls[0] = top;
    walls[1] = right;
    walls[2] = bottom;
    walls[3] = left;
  }
  
   PVector get_center() {
      PVector center = new PVector(0, 0);
      float x = get_x() + size / 4;
      float y = get_y() + size / 4;
      center.x = x;
      center.y = y;
      return center;
  }
  
  ArrayList<ArrayList<PVector>> wall_endpoints() {
    ArrayList<ArrayList<PVector>> endpoints = new ArrayList<>();
    ArrayList<PVector> up = new ArrayList<>();
    ArrayList<PVector> left = new ArrayList<>();
    ArrayList<PVector> right = new ArrayList<>();
    ArrayList<PVector> down = new ArrayList<>();
    
    if (walls[0].is_visible) {
      up.add(walls[0].start);
      up.add(walls[0].end);
    } else {
      up = null;
    }
      
    if (walls[1].is_visible) {
      right.add(walls[1].start);
      right.add(walls[1].end);
    } else {
      right = null;
    }
    
    if (walls[2].is_visible) {
      down.add(walls[2].start);
      down.add(walls[2].end);
    } else {
      down = null;
    }
    
    if (walls[3].is_visible) {
      left.add(walls[3].start);
      left.add(walls[3].end);
    } else {
      left = null;
    }

    endpoints.add(left);
    endpoints.add(right);
    endpoints.add(up);
    endpoints.add(down);

    return endpoints;
  }
 //<>// //<>//
}
