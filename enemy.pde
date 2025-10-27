//enemy
import java.util.*;

class Enemy {
  PVector transform;
  PVector size;
  Maze maze;
  int speed;
  PVector direction;
  HashMap<Cell, Cell> parent_map = new HashMap<>();
  ArrayList<Cell> path = new ArrayList<>();
  int count = 0;
  PImage sprite;
  PImage left;
  PImage right;
  
  Enemy(int size, Maze maze) {
    this.transform = new PVector(0, 0);
    this.maze = maze;
    this.speed = 2;
    this.direction = new PVector(0, 0);
    this.left = loadImage("ghost_left.png");
    this.right = loadImage("ghost_right.png");
    this.sprite = right;
    this.size = new PVector(this.sprite.width, this.sprite.height);
    this.transform = maze.random_spawn((int)this.size.x);
  }
  
  void render(PGraphics g) {
    g.fill(255, 0, 0);
    
    if (direction.x >= 0) {
      sprite = right;
    } else {
      sprite = left;
    }
    
    g.image(sprite, get_center().x, get_center().y);
  }
  
  void update(Player player) {
    if (path.isEmpty() || count == 0) {
      parent_map.clear();
      path.clear();
      bfs(player);
    }

    count++;

    if (path.size() > 0) {
      Cell targetCell = path.get(0);
      PVector targetPosition = targetCell.get_center();
      
      direction = new PVector(targetPosition.x - transform.x, targetPosition.y - transform.y);
      
      direction.normalize();

      transform.x += direction.x * speed;
      transform.y += direction.y * speed;

      float distance = PVector.dist(transform, targetPosition);

      if (distance <= speed) {
        path.remove(0);
      }
    }
  }
  
  ArrayList<Cell> get_overlapping() {
    ArrayList<Cell> overlappingCells = new ArrayList<Cell>();
    float maxOverlapArea = 0;
    Cell mostlyOverlappingCell = null;

    // player bounding box
    int leftCol = int((transform.x - maze.transform.x) / maze.cell_size);
    int rightCol = int((transform.x + size.x - maze.transform.x) / maze.cell_size);
    int topRow = int((transform.y - maze.transform.y) / maze.cell_size);
    int bottomRow = int((transform.y + size.y - maze.transform.y) / maze.cell_size);

    // Area of overlap
    for (int row = topRow; row <= bottomRow; row++) {
      for (int col = leftCol; col <= rightCol; col++) {
        Cell cell = maze.check_cell(row, col);
        if (cell != null) {
          // Calculate area of overlap
          float overlapX = max(0, min(cell.get_x() + cell.size, transform.x + size.x) - max(cell.get_x(), transform.x));
          float overlapY = max(0, min(cell.get_y() + cell.size, transform.y + size.y) - max(cell.get_y(), transform.y));
          float overlapArea = overlapX * overlapY;

          // Find the cell with the largest overlap
          if (overlapArea > maxOverlapArea) {
            maxOverlapArea = overlapArea;
            mostlyOverlappingCell = cell;
          }
        }
      }
    }

    // return the mostly overlapping cell
    if (mostlyOverlappingCell != null) {
      overlappingCells.add(mostlyOverlappingCell);
    }

    return overlappingCells;
  }
  
  void bfs(Player player) {
    // get the current position of the enemy and player
    Cell start = get_overlapping().get(0); // Starting point for the enemy
    Cell target = player.get_overlapping(); // Assuming player has only one overlapping cell

    // check if the target is valid
    if (target == null) {
      println("Target is invalid!");
      return;
    }

    Queue<Cell> queue = new LinkedList<>();
    queue.add(start);
    parent_map.clear();
    parent_map.put(start, null);

    while (!queue.isEmpty()) {
      Cell curr = queue.poll();

      // if the current cell is the target, reconstruct the path
      if (curr == target) {
        get_path(player);
        break;
      }

      // check neighboring cells
      for (int i = 0; i < 4; i++) {
        int new_row = curr.row;
        int new_col = curr.col;
        switch (i) {
          case 0: new_row--; break;
          case 1: new_col++; break; 
          case 2: new_row++; break;
          case 3: new_col--; break;
        }
        Cell neighbour = maze.check_cell(new_row, new_col);
        if (neighbour != null && !parent_map.containsKey(neighbour)) {
          if (!curr.walls[i].is_visible) {
            queue.add(neighbour);
            parent_map.put(neighbour, curr);
          }
        }
      }
    }
  }
  
  PVector get_center() {
    PVector center = new PVector(0, 0);
    float x = transform.x - size.x / 4;
    float y = transform.y - size.y / 4;
    center.x = x;
    center.y = y;
    return center;
  }

  void get_path(Player player) {
    ArrayList<Cell> path = new ArrayList<>();
    Cell step = player.get_overlapping(); // Get the player's position
    
    // Trace back from the target to the start cell
    while (step != null) {
      path.add(step);
      step = parent_map.get(step); // Trace back through the parent map
    }
    
    // Reverse the path so that it's from start to target
    Collections.reverse(path);
    this.path = path; // Update the enemy's path
  }
  
  boolean player_collision(Player player) {
    if (transform.x < player.transform.x + player.size && 
      transform.x + size.x > player.transform.x &&
      transform.y < player.transform.y + player.size &&
      transform.y + size.y > player.transform.y) {
      return true;
    } else {
      return false;
    }
  }
}
