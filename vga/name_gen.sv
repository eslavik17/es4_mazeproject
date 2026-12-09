// name_gen.sv
// Evey Slavik
// 12/06/26
// Description: Divides up the vga screen to display the name map

module name_gen (
    input  logic [9:0] x,        
    input  logic [9:0] y,        
    input  logic       active,   // inside visible area (valid_top)
    output logic [5:0] rgb       // {red[1:0], green[1:0], blue[1:0]}
);
    logic [6:0]   col;
    logic [5:0]   row;
    logic [159:0] row_bits, shifted;
    logic [1:0]   pix;

    assign col = x[9:3];         // 0..79
    assign row = y[8:3];         // 0..59

    name_map rom (.row(row), .bits(row_bits));

    // tile 0 is in the top two bits, so shift left to bring this column up
    assign shifted = row_bits << {col, 1'b0};
    assign pix     = shifted[159:158];

    always_comb begin
        case (pix)
            2'd1:    rgb = 6'b00_00_11;   // blue
            2'd2:    rgb = 6'b11_11_00;   // yellow
            default: rgb = 6'b00_00_00;   // background
        endcase
        if (!active) rgb = 6'b00_00_00;
    end
endmodule
