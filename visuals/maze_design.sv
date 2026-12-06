// maze_design.sv
// This file is intended to hold the maze design that will be mapped onto
// the vga display

module maze_design(
    input  logic [6:0] tile_column,
    input  logic [6:0] tile_row,
    // take in the location of the player 
    input logic [6:0] player_x, 
    input logic [6:0] player_y, 
    output logic       wall,
    output logic       is_start,
    output logic       is_end,
    output logic       is_player
);

// How many tiles are fitting on the display in each direction
localparam int width = 40;
localparam int height = 30; 

// Each row of tiles in the maze will be represented as a line of 0s and 1s
// A 1 indicates where there will be a color (such as a wall) and a 0 will be 
// the black background. 
logic [width - 1: 0] line; 

// Defining the start and end to the maze
localparam logic [6:0] start_row = 7'd2;
localparam logic [6:0] start_col = 7'd2;
localparam logic [6:0] end_row = 7'd27;
localparam logic [6:0] end_col = 7'd30; 

// Using case statement to set the map of the maze
always_comb begin
    case(tile_row) // there are 30 rows 
        7'd0: line = 40'b0000000000000000000000000000000000000000;
        7'd1: line = 40'b0111111111111111111111111111111111111110;
        7'd2: line = 40'b0100000010000000100000001000100010101010;
        7'd3: line = 40'b0111111011111110101111101010101010101010;
        7'd4: line = 40'b0100001000100000100000101010001010101010;
        7'd5: line = 40'b0101101110101010111110101111101000001010;
        7'd6: line = 40'b0101100010001010001000100100001110101010;
        7'd7: line = 40'b0101111000101010101011110101111000100010;
        7'd8: line = 40'b0100001110101110101000010101000010101010;
        7'd9: line = 40'b0111100010000000101111010001111110101110;
        7'd10: line = 40'b0100001110111110100000011111000000000010;
        7'd11: line = 40'b0111100010000000101111010000000101110110;
        7'd12: line = 40'b0100000011111011101001010111110100000010;
        7'd13: line = 40'b0101111110000010001101010000010100111010;
        7'd14: line = 40'b0100000010011111111101011111010100000010;
        7'd15: line = 40'b0101010111010010000101010001010111101010;
        7'd16: line = 40'b0100000001010010111101010101010100001010;
        7'd17: line = 40'b0111111111000010000001010101110100111110;
        7'd18: line = 40'b0100000001000111110101000100000100000010;
        7'd19: line = 40'b0100111101110010000101111111101111101010;
        7'd20: line = 40'b0100100000010010111101100010101000101010;
        7'd21: line = 40'b0100101111011110100100110010101010101010;
        7'd22: line = 40'b0100101001000000101110011110100011101010;
        7'd23: line = 40'b0100101001111111101011000000001000001010;
        7'd24: line = 40'b0100101100010001000001110111111011101010;
        7'd25: line = 40'b0100100000010101011101010000010000100010;
        7'd26: line = 40'b0100111111110101010101011111111101111110;
        7'd27: line = 40'b0100000000000100000100000000000100000010;
        7'd28: line = 40'b0111111111111111111111111111111111111110;
        7'd29: line = 40'b0000000000000000000000000000000000000000;
        default: line = '0;
    endcase
end

// Label what parts are the walls of the maze and where the start and end
// are within the map as well
assign wall = (tile_column < 7'd40) ? line[6'd39 - tile_column[5:0]] : 1'b0;
assign is_start = (tile_column == start_col) && (tile_row == start_row);
assign is_end = (tile_column == end_col) && (tile_row == end_row); 

// Trying to display the player 
assign is_player = (tile_colum == player_y) && (tile_row == player_x); 

endmodule
