// maze_gen.sv
// Part that draws the maze on the display by looking up information in the 
// maze_design.sv file

// The vga is divided into 40 by 30 tiles

module maze_gen #(
    parameter int tile_shift = 4
)(
    input logic valid,
    input logic [9:0] row,
    input logic [9:0] column,
    input logic [6:0] player_x,
    input logic [6:0] player_y,
    input logic [2:0] state,
    output logic [5:0] color
);

localparam logic [5:0] black  = 6'b00_00_00;
localparam logic [5:0] wall_color   = 6'b00_01_11;   // blue
localparam logic [5:0] start_color  = 6'b11_11_00;   // yellow
localparam logic [5:0] end_color   = 6'b11_00_00;   // red
localparam logic [5:0] player_color = 6'b00_11_00; // green 
localparam int tile = 1 << tile_shift;

// Calculations needed for circular displays
//localparam int half = tile / 2; 
//localparam int radius  = (tile * 3) / 8; // radius of the dot display        

localparam logic signed [8:0] half_signed = 9'sd8;
localparam logic signed [17:0] radius2 = 18'sd36;

// Drawing the circles for the start and end
logic signed [8:0] dx, dy;
logic signed [17:0] dist2;
logic in_dot;

// Which tile is the position at?
logic [6:0] tile_column;
logic [6:0] tile_row;
assign tile_column = {1'b0, column[9:tile_shift]};
assign tile_row = {1'b0, row[9:tile_shift]}; 

// Logic to input into maze design
logic is_wall1, is_start1, is_end1;
logic is_wall2, is_start2, is_end2;

// Is this tile the one the player is on?
logic is_player;
assign is_player = (tile_column == player_x) && (tile_row == player_y);

maze_design my_maze( // not sure how to instantiate the module correctly
    .tile_column (tile_column),
    .tile_row (tile_row),
    .wall     (is_wall1),
    .is_start (is_start1),
    .is_end  (is_end1)
);

maze2_design my_maze2(
    .tile_column (tile_column),
    .tile_row (tile_row),
    .wall (is_wall2),
    .is_start (is_start2),
    .is_end (is_end2)
);

always_comb begin
    dx = $signed({5'b00000, column[tile_shift - 1:0]}) - half_signed;
    dy = $signed({5'b00000, row[tile_shift - 1:0]}) - half_signed;
    dist2  = dx * dx + dy * dy;
    in_dot = (dist2 <= radius2);
end

// Assigning the output color based on what that position has been labeled as
always_comb begin
    if (!valid) color = black;
    else if (is_wall1 && state == 3'b011) color = wall_color;
    else if (is_wall2 && state == 3'b100) color = wall_color;
    else if (is_start1 && state == 3'b011) color = start_color;
    else if (is_start2 && state == 3'b100) color = start_color;
    else if (is_end1 && state == 3'b011) color = end_color;
    else if (is_end2 && state == 3'b100) color = end_color;
    // display where the player is
    else if (is_player) color = player_color; 
    // idea to later do else if (player) color = 
    else color = black; 
end 

endmodule
