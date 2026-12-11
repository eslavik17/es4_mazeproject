module maze2_design(
    input  logic [6:0] tile_column,
    input  logic [6:0] tile_row,
    // take in the location of the player
    output logic       wall,
    output logic       is_start,
    output logic       is_end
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
localparam logic [6:0] end_row = 7'd18;
localparam logic [6:0] end_col = 7'd36; 

// Using case statement to set the map of the maze
always_comb begin
    case(tile_row) // there are 30 rows 
        7'd0: line = 40'b0000000000000000000000000000000000000000;
        7'd1: line = 40'b0111111111111111111111111111111111111110;
        7'd2: line = 40'b0100111111111100000000000000000000011110;
        7'd3: line = 40'b0110110000000101111111111111111011000010;
        7'd4: line = 40'b0100110111110101100001000100011000011010;
        7'd5: line = 40'b0101110000010100001100010001001111010010;
        7'd6: line = 40'b0100111111010100100111111111100111010110;
        7'd7: line = 40'b0110100001010100110110001000110011010010;
        7'd8: line = 40'b0100101101010100100110101110111011011010;
        7'd9: line = 40'b0101101100010100101110101100000011010010;
        7'd10: line = 40'b0100001101010100100000101101101111010110;
        7'd11: line = 40'b0110101001010100110111101101101100010010;
        7'd12: line = 40'b0110111111010101000100001101001101111010;
        7'd13: line = 40'b0110010001010111011101111101011101110010;
        7'd14: line = 40'b0110010101010000001001000001000101010110;
        7'd15: line = 40'b0111110101110011001001011111111101010010;
        7'd16: line = 40'b0100000100111011111111010000000000011010;
        7'd17: line = 40'b0101110110011010000000011101101111111110;
        7'd18: line = 40'b0101010111001110111111111000001100000110;
        7'd19: line = 40'b0101010111100000110000000011001101111110;
        7'd20: line = 40'b0101010100011111110000001111111101111110;
        7'd21: line = 40'b0100010101000001010111110111000001000010;
        7'd22: line = 40'b0100110000000001000100010000010111011010;
        7'd23: line = 40'b0100111111111101111101011111010111010010;
        7'd24: line = 40'b0100100000000001110001000011010000010110;
        7'd25: line = 40'b0100101111111111100111101011011111110010;
        7'd26: line = 40'b0111100010001000101111101011010100011010;
        7'd27: line = 40'b0100001000100010001000001000010001000010;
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

endmodule