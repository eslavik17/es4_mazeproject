// lose_screen.sv
// 12/04/26
// Evey Slavik
// Description: Calls an instance of lost_map and assigns colors for rgb output
//              based on the encoding for each cell. 

module lost_screen (
    input logic [9:0] x, // x,y from vga display
    input logic [9:0] y, 
    input logic active, // not sure where this is connected
    output logic [5:0] rgb
);

logic [5:0]  col, row;
    logic [79:0] row_bits, shifted;
    logic [1:0]  pix;

    assign col = x[9:4];
    assign row = y[9:4];

// Making an instance of the map for the lost screen 
lost_map rom (.row(row[4:0]), .bits(row_bits));

// col 0 lives in the top two bits, so shift left to bring this column up
    assign shifted = row_bits << {col, 1'b0};
    assign pix     = shifted[79:78];

    always_comb begin // assigning the hex colors based on the encoding
        case (pix)
            2'd0:    rgb = 6'b00_00_00;   // background (black)
            2'd1:    rgb = 6'b11_00_00;   // red
            2'd2:    rgb = 6'b11_11_00;   // yellow
            default: rgb = 6'b11_11_11;   // white
        endcase
        if (!active) rgb = 6'b00_00_00;
    end

endmodule 