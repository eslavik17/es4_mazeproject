// won_screen.sv
// Description: Calls an instance of won_map and assigns colors 

module won_screen (
  input logic [9:0] x,
  input logic [9:0] y,
  input logic active,
  output logic [5:0] rgb
);

  logic [5:0] col, row;
  logic [111:0] row_bits, shifted;
  logic [1:0] pix;

  assign col = x / 10'd11; //could also try assing col = x[9:3] this would make the tiles 8X8
  assign row = y / 10'd11;

  won_map rom(.row(row), .bits(row_bits));

  assign shifted = row_bits << {col, 1'b0};
  assign pix = shifted[111:110];

  always_comb begin
    case(pix)
      2'd0: rgb = 6'b00_00_00; //black
      2'd1: rgb = 6'b00_00_11; //blue
      2'd2: rgb = 6'b00_11_00; //green
      2'd3: rgb = 6'b11_11_11;//white
    endcase
    if(!active || col >= 6'd56 || row >= 6'd42)  rgb = 6'b00_00_00;
  end
endmodule

  
