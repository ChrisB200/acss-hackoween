import java.util.*;
// player
class Player {
  PVector transform;
  PVector last_transform;
  int size;
  Maze maze;
  int speed;
  PVector direction;
  boolean movingLeft, movingRight, movingUp, movingDown;
  float ray_offset;
  float mouse_angle;

  Player(int x, int y, int size, Maze maze) {
    this.transform = new PVector(x, y);
    this.size = size / 2;
    this.speed = 5;
    this.direction = new PVector(0, 0);
    this.maze = maze;
    movingLeft = movingRight = movingUp = movingDown = false;
    this.transform = maze.choose_spawn(0, 0, size);
    this.ray_offset = 0.01;
    this.mouse_angle = 0;
  }

  void render(PGraphics g) {
    g.noStroke();
    g.fill(0, 255, 0);
    g.rect(transform.x, transform.y, size, size);
    raycasting(g);
  }

  void update() {
    direction.x = (movingRight ? 1 : 0) - (movingLeft ? 1 : 0);
    direction.y = (movingDown ? 1 : 0) - (movingUp ? 1 : 0);
    
  }
  
  boolean has_moved() {
    if (last_transform != transform) {
      last_transform = transform;
      return true;
    }
    return false;
  }

  Cell get_overlapping() {
    float maxOverlapArea = 0;
    Cell mostlyOverlappingCell = null;

    // player bounding box
    int leftCol = int((transform.x - maze.transform.x) / maze.cell_size);
    int rightCol = int((transform.x + size - maze.transform.x) / maze.cell_size);
    int topRow = int((transform.y - maze.transform.y) / maze.cell_size);
    int bottomRow = int((transform.y + size - maze.transform.y) / maze.cell_size);

    // area of overlap
    for (int row = topRow; row <= bottomRow; row++) {
      for (int col = leftCol; col <= rightCol; col++) {
        Cell cell = maze.check_cell(row, col);
        if (cell != null) {
          float overlapX = max(0, min(cell.get_x() + cell.size, transform.x + size) - max(cell.get_x(), transform.x));
          float overlapY = max(0, min(cell.get_y() + cell.size, transform.y + size) - max(cell.get_y(), transform.y));
          float overlapArea = overlapX * overlapY;

          if (overlapArea > maxOverlapArea) {
            maxOverlapArea = overlapArea;
            mostlyOverlappingCell = cell;
          }
        }
      }
    }

    // return the mostly overlapping cell
    if (mostlyOverlappingCell != null) {
      return mostlyOverlappingCell;
    }
    return null;
  }

  String check_collisions() {
    Cell cell = get_overlapping();
    if (cell == null) {
      return "WIN";
    }
    PVector temp = new PVector(transform.x, transform.y);
    temp.x += direction.x * speed;
    temp.y += direction.y * speed;

    // top collision
    if (cell.walls[0].is_visible && temp.y <= cell.get_y()) {
      transform.y = cell.get_y();
    }
    // bottom collision
    else if (cell.walls[2].is_visible && temp.y + size >= cell.get_y() + cell.size) {
      transform.y = cell.get_y() + cell.size - size;
    } else {
      transform.y = temp.y;
    }
    // right collision
    if (cell.walls[1].is_visible && temp.x + size >= cell.get_x() + cell.size) {
      transform.x = cell.get_x() + cell.size - size;
    }
    // left collision
    else if (cell.walls[3].is_visible && temp.x <= cell.get_x()) {
      transform.x = cell.get_x();
    } else {
      transform.x = temp.x;
    }
    return "PLAYING";
  }
  
  List<Map.Entry<PVector, Float>> sort_angles() {
    HashMap<PVector, Float> angles = new HashMap<>();
    for (PVector endpoint: maze.endpoints) {
      if (transform.dist(endpoint) < 300) {
        float angle = atan2(endpoint.y - get_center().y, endpoint.x - get_center().x);
        angles.put(endpoint, angle);
        
        angle -= ray_offset;
        angles.put(endpoint, angle);
        
        angle += ray_offset;
        angles.put(endpoint, angle);
      }
    }
    List<Map.Entry<PVector, Float>> sorted = new ArrayList<>(angles.entrySet());
    Collections.sort(sorted, new Comparator<Map.Entry<PVector, Float>>() {
      @Override
      public int compare(Map.Entry<PVector, Float> entry1, Map.Entry<PVector, Float> entry2) {
          return entry1.getValue().compareTo(entry2.getValue());
      }
    });
    return sorted;
  }
  
  PVector get_intersection(PVector rayOrigin, PVector rayDir, PVector wallStart, PVector wallEnd) {
    PVector wallDir = PVector.sub(wallEnd, wallStart);

    float denominator = rayDir.x * wallDir.y - rayDir.y * wallDir.x;
    if (denominator == 0) return null;

    PVector diff = PVector.sub(wallStart, rayOrigin);

    float t = (diff.x * wallDir.y - diff.y * wallDir.x) / denominator;
    float u = (diff.x * rayDir.y - diff.y * rayDir.x) / denominator;

    if (t >= 0 && u >= 0 && u <= 1) {
      return new PVector(rayOrigin.x + t * rayDir.x, rayOrigin.y + t * rayDir.y);
    }
    return null; 
}
  
  void raycasting(PGraphics g) {
    List<Map.Entry<PVector, Float>> angles = sort_angles();
    ArrayList<PVector> points = new ArrayList<>();
    for (Map.Entry<PVector, Float> entry: angles) {
      PVector rs = entry.getKey();
      float ra = entry.getValue();
      PVector rd = new PVector((float)Math.cos(ra), (float)Math.sin(ra));

      ArrayList<PVector> intersections = new ArrayList<>();
      for (Cell cell: maze.cells) {
        for (Wall wall: cell.walls) {
          if (transform.dist(wall.start) > 400 && transform.dist(wall.end) > 400) {
            continue;
          }
          
          if (!wall.is_visible) {
            continue;
          }
          
          PVector intersection = get_intersection(get_center(), rd, wall.start, wall.end);
          
          if (intersection != null) {
            intersections.add(intersection);
          }
        }
      }
      
      if (intersections.size() > 0) {
        PVector closest = intersections.get(0);
        for (PVector intersection: intersections) {
          if (transform.dist(intersection) < transform.dist(closest)) {
            closest = intersection;
          }
        }
        points.add(closest);
      }
    }
    if (points.size() > 0) {
      g.fill(255, 255, 255, 100);
      g.beginShape();
      for (PVector point: points) {
        g.vertex(point.x, point.y);
      }
      g.endShape(CLOSE);
    }
    
    g.stroke(0, 255, 0);
  }
  
  PVector get_center() {
    PVector center = new PVector(0, 0);
    float x = transform.x + size / 2;
    float y = transform.y + size / 2;
    center.x = x;
    center.y = y;
    return center;
  }

  void pressed(boolean left, boolean right, boolean up, boolean down) {
    if (left) movingLeft = true;
    if (right) movingRight = true;
    if (up) movingUp = true;
    if (down) movingDown = true;
  }

  void released(boolean left, boolean right, boolean up, boolean down) {
    if (left) movingLeft = false;
    if (right) movingRight = false;
    if (up) movingUp = false;
    if (down) movingDown = false;
  }
  
  void get_mouse(float mx, float my) {
    mouse_angle = atan2(my - get_center().y, mx - get_center().x);
  }
}
