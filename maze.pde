//maze
class Maze {
  PVector transform;
  PVector size;
  int rows;
  int cols;
  int cell_size;
  Cell[] cells;
  ArrayList<PVector> endpoints;
  int num_enemies;
  ArrayList<Enemy> enemies;
  ArrayList<PVector> portals;
  int num_portals;
  int portal_size;
  
  Maze (int x, int y, int sizex, int sizey, int rows, int cols, int num_enemies, int num_portals) {
    this.transform = new PVector(x, y);
    this.size = new PVector(sizex, sizey);
    this.rows = rows;
    this.cols = cols;
    this.cells = new Cell[rows*cols];
    this.cell_size = int(size.x / cols);
    endpoints = new ArrayList<>();
    this.num_portals = num_portals;
    portals = new ArrayList<>();
    portal_size = cell_size / 2;

    generate_cells();
    backtracking();
    create_exit();
    get_endpoints();
    generate_portals();
    
    enemies = new ArrayList<Enemy>();
    for (int i = 0; i < num_enemies; i++) {
      Enemy enemy = new Enemy(cell_size, this);
      enemies.add(enemy);
    }
  }
 
  void render(PGraphics g) {
    for (int i = 0; i < cells.length; i++) {
      cells[i].render(g, color(0));
    }
    
    for (Enemy enemy: enemies) {
      enemy.render(g);
    }
    
    for (PVector portal: portals) {
      g.fill(160, 32, 240);
      g.rect(portal.x, portal.y, portal_size, portal_size);
    }
  }
  
  void update(Player player) {
    for (Enemy enemy: enemies) {
      enemy.update(player);
    }
  }
  
  boolean collision(Player player, PVector transform, int size) {
    if (transform.x < player.transform.x + player.size && 
      transform.x + size > player.transform.x &&
      transform.y < player.transform.y + player.size &&
      transform.y + size > player.transform.y) {
      return true;
    } else {
      return false;
    }
  }
  
  String check_collisions(Player player) {
    int index = 0;
    boolean remove = false;
    for (PVector portal: portals) {
      if (collision(player, portal, portal_size)) {
        player.transform = random_spawn(player.size);
        remove = true;
        break;
      }
      index++;
    }
    
    if (remove) {
      portals.remove(index);
    }
    for (Enemy enemy: enemies) {
      if (enemy.player_collision(player)) {
        return "DEAD";
      }
    }
     return "PLAYING";
  }
  
  void generate_cells() {
    int count = 0;
    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < cols; j++) {
        cells[count] = new Cell(count, i, j, cell_size, transform);
        count++;
      }
    }
  }
  
  void generate_portals() {
    for (int i = 0; i < num_portals; i++) {
      portals.add(random_spawn(portal_size));
    }
  }
  
  void add_edge(Cell src, Cell dest) {
    Cell curr = src;
    Cell tmp = curr;
    while (true) {
      if (curr == null) {
        break;
      }
      tmp = curr;
      curr = curr.next;
    }
    
    Cell dest_copy = new Cell(dest.vertex, dest.row, dest.col, dest.size, dest.maze_transform);
    tmp.next = dest_copy;
  }
  
  Directions[] randomise_directions(Directions[] directions) {
    for (int i = 0; i < 4; i++) {
      int j = int(random(4));
      Directions temp = directions[i];
      directions[i] = directions[j];
      directions[j] = temp;
    }
    return directions;
  }
  
  PVector choose_spawn(int row, int col, int esize) {
    Cell random = check_cell(row, col);
    int x = random.get_x() + (random.size / 2) - (esize / 2);
    int y = random.get_y() + (random.size / 2) - (esize / 2);
    return new PVector(x + 2, y + 2);
  }
  
  PVector random_spawn(int esize) {
    int row = int(random(rows));
    int col = int(random(cols));
    
    Cell random = check_cell(row, col);
    int x = random.get_x() + (random.size / 2) - (esize / 2);
    int y = random.get_y() + (random.size / 2) - (esize / 2);
    return new PVector(x, y);
  }
  
  Cell check_cell(int row, int col) {
    if (row < 0 || row >= rows || col < 0 || col >= cols) {
      return null;
    }
    int index = col + row * cols;
    Cell tmp = cells[index];
    return tmp;
  }
  
  void check_neighbours(Cell cell, Cell[] neighbours) {
    Directions[] directions = Directions.values();
    directions = randomise_directions(directions);
    
    for (int i = 0; i < 4; i ++) {
      int new_row = cell.row;
      int new_col = cell.col;
      switch (directions[i]) {
        case TOP:
          new_row--;
          break;
        case RIGHT:
          new_col++;
          break;
        case BOTTOM:
          new_row++;
          break;
        case LEFT:
          new_col--;
          break;
      }
      Cell tmp = check_cell(new_row, new_col);
      if (tmp == null) {
        continue;
      }
      
      if (!tmp.visited) {
        neighbours[i] = tmp;
      }
    }
  }
  
  void get_endpoints() {
    for (Cell cell: cells) {
      for (Wall wall: cell.walls) {
        if (!wall.is_visible) {
          continue;
        }
        endpoints.add(wall.start);
        endpoints.add(wall.end);
      }
    }
  }
  
  void create_exit() {
    cells[cells.length-1].walls[2].setIsVisible(false);
  }
  
  void backtracking() {
    Cell[] stack = new Cell[cells.length];
    int stack_count = 0;
    
    Cell curr = cells[int(random(cells.length - 1))];
    curr.visited = true;
    stack[stack_count++] = curr;
    
    while (stack_count > 0) {
      curr = stack[--stack_count];
      
      Cell[] neighbours = {null, null, null, null};
      check_neighbours(curr, neighbours);
      
      boolean unvisited_neighbour = false;
      for (int i = 0; i < 4; i++) {
        if (neighbours[i] != null && neighbours[i].visited == false) {
          unvisited_neighbour = true;
          neighbours[i].visited = true;
          stack[stack_count++] = curr;
          stack[stack_count++] = neighbours[i];
          
          // neighbour is below current
          if (neighbours[i].row > curr.row) {
              neighbours[i].walls[0].is_visible = false;  
              curr.walls[2].is_visible = false;        
          }
      
          // neighbour is above current
          if (neighbours[i].row < curr.row) {
              neighbours[i].walls[2].is_visible = false;  
              curr.walls[0].is_visible = false;         
          }
      
          // neighbour is on the right of current
          if (neighbours[i].col > curr.col) {
              neighbours[i].walls[3].is_visible = false; 
              curr.walls[1].is_visible = false;        
          }
      
          // neighbour is on the left of current
          if (neighbours[i].col < curr.col) {
              neighbours[i].walls[1].is_visible = false; 
              curr.walls[3].is_visible = false;      
          }
          add_edge(curr, neighbours[i]);
          add_edge(neighbours[i], curr);
          break;
        }
      }
      if (!unvisited_neighbour) {
        continue;
      }
    }
  }
}
