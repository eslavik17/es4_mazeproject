// // Part that draws the maze on the displau by looking up information in the 
// // maze_design.sv file

// // The vga is divided into 40 by 30 tiles

// module maze_gen #(
//     parameter int tile_shift = 4; 
// )(
//     input logic valid,
//     input logic [9:0] row,
//     input logic [9:0] column,
//     output logic [5:0] color
// );

// localparam logic [5:0] black  = 6'b00_00_00;
// localparam logic [5:0] wall_color   = 6'b00_01_11;   // blue
// localparam logic [5:0] start_color  = 6'b11_00_00;   // red
// localparam logic [5:0] end_color   = 6'b11_11_00;   // yellow

// localparam int tile = 1 << tile_shift;

// // Calculations needed for circular displays
// localparam int half = tile / 2; 
// localparam int radius  = (tile * 3) / 8; // radius of the dot display           // dot radius
// localparam int radius2 = radius * radius;

// // Which tile is the position at?
// logic [6:0] tile_column;
// logic [6:0] tile_row;
// assign tile_column = column[9:tile_shift];
// assign tile_row = row[9:tile_shift]; 

// // Logic to input into maze design
// logic is_wall, is_start, is_end;

// maze_design my_maze( // not sure how to instantiate the module correctly
//     .tile_column (tile_column),
//     .tile_row (tile_row),
//     .wall     (is_wall),
//     .is_start (is_start),
//     .is_end  (is_end)
// );

// // Drawing the circles for the start and end
// logic signed [8:0]  dx, dy;
// logic signed [17:0] dist2;
// logic in_dot;

// always_comb begin
//     dx     = $signed({1'b0, col[tile_shift - 1:0]}) - half;
//     dy     = $signed({1'b0, row[tile_shift - 1:0]}) - half;
//     dist2  = dx * dx + dy * dy;
//     in_dot = (dist2 <= radius2);
// end

// // Assigning the output color based on what that position has been labeled as
// always_comb begin
//     if (!valid) rgb = black;
//     else if (is_wall) rgb = wall_color;
//     else if (is_start) rgb = start_color;
//     else if (is_end) rgb = end_color;
//     else rgb = black; 
// end 

// endmodule
