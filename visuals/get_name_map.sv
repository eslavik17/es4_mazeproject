//get_name_map
//description: encodes layout for enter name screen
module get_name_map (
  input  logic [4:0]  row,
  output logic [79:0] bits
);

  function automatic logic [79:0] encode_row(input logic [319:0] s);
        logic [7:0] c;
        logic [1:0] v;
        encode_row = 80'd0;
        for (int i = 0; i < 40; i++) begin
            c = s[8*(39-i) +: 8];
            case (c)
                "B":     v = 2'd1; //blue
                "Y":     v = 2'd2; //yellow
                "W":     v = 2'd3; //white
                default: v = 2'd0; // backround of black
            endcase
            encode_row[2*(39-i) +: 2] = v;
        end
    endfunction

  always_comb begin
    case (row)
            5'd0:  bits = encode_row("........................................");
            5'd1:  bits = encode_row(".BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB.");
            5'd2:  bits = encode_row(".B....................................B.");
            5'd3:  bits = encode_row(".B....BBBB..B..B..BBBBB..BBBB..BBBBB..B.");
            5'd4:  bits = encode_row(".B...YYYY..YBBYB.YYYYY..YYYY..YYYYYB..B.");
            5'd5:  bits = encode_row(".B...YB....YYBYB...YB...YB....YB..YB..B.");
            5'd6:  bits = encode_row(".B...YBBBB.YYBYB...YB...YBBBB.YBBBYB..B.");
            5'd7:  bits = encode_row(".B...YYYY..YYYYB...YB...YYYY..YYYYY...B.");
            5'd8:  bits = encode_row(".B...YB....YBYYB...YB...YB....YB.YB...B.");
            5'd9:  bits = encode_row(".B...YBBBB.YB.YB...YB...YBBBB.YB.YB...B.");
            5'd10: bits = encode_row(".B...YYYY..Y..Y....Y....YYYY..Y..Y....B.");
            5'd11: bits = encode_row(".B.......B..B..BBBBB..B...B..BBBB.....B.");
            5'd12: bits = encode_row(".B......YBBYB.YYYYYB.YBB.YB.YYYY......B.");
            5'd13: bits = encode_row(".B......YYBYB.YB..YB.YYBYYB.YB........B.");
            5'd14: bits = encode_row(".B......YYBYB.YBBBYB.YY.YYB.YBBBB.....B.");
            5'd15: bits = encode_row(".B......YYYYB.YYYYYB.YBY.YB.YYYY......B.");
            5'd16: bits = encode_row(".B......YBYYB.YB..YB.YB..YB.YB........B.");
            5'd17: bits = encode_row(".B......YB.YB.YB..YB.YB..YB.YBBBB.....B.");
            5'd18: bits = encode_row(".B......Y..Y..Y...Y..Y...Y..YYYY......B.");
            5'd19: bits = encode_row(".B....................................B.");
            5'd20: bits = encode_row(".B....................................B.");
            5'd21: bits = encode_row(".B....................................B.");
            5'd22: bits = encode_row(".B....................................B.");
            5'd23: bits = encode_row(".B....................................B.");
            5'd24: bits = encode_row(".B....................................B.");
            5'd25: bits = encode_row(".B....................................B.");
            5'd26: bits = encode_row(".B....................................B.");
            5'd27: bits = encode_row(".B....................................B.");
            5'd28: bits = encode_row(".BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB.");
            5'd29: bits = encode_row("........................................");
            default: bits = 80'd0;
    endcase
  end
endmodule
