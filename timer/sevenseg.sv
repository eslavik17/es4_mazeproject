module sevenseg (
  input logic [3:0] D,
  output logic [6:0] S
);
  
  always_comb begin
    case (D)
      4'd0: S = 7'b0000001;
      4'd1: S = 7'b1001111;
      4'd2: S = 7'b0010010;
      4'd3: S = 7'b0000110;
      4'd4: S = 7'b1001100;
      4'd5: S = 7'b0100100;
      4'd6: S = 7'b0100000;
      4'd7: S = 7'b0001111;
      4'd8: S = 7'b0000000;
      4'd9: S = 7'b0000100;
      4'd10: S = 7'b0001000;
      4'd11: S = 7'b1100000;
      4'd12: S = 7'b0110001;
      4'd13: S = 7'b1000010;
      4'd14: S = 7'b0110000;
      4'd15: S = 7'b0111000;
    endcase
  end

endmodule
