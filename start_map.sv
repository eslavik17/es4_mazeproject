// start_map.sv
// Written by Evey Slavik
// 12/04/26 
// Description: encodes and stores the layout for the start screen of the 
//              maze game. 

module start_map (
    input  logic [4:0]  row,
    output logic [79:0] bits    // 40 tiles x 2 bits, tile 0 in the top bits
);
    // Converts one 40-char string into 40 two-bit palette codes
    // Had to look up how to do this part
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
    // Using an encoding method allows for the graphic to be represented in 
    // with the various colors specified apart from labeling after by conditionals.

    /*
    In the following case statements:
    . represents the background color
    B is for any part that is blue
    Y is for any part that is yellow
    W is for any part that is white
    */

    always_comb begin
        case (row)
            5'd0:  bits = encode_row("........................................");
            5'd1:  bits = encode_row(".BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB.");
            5'd2:  bits = encode_row(".B....................................B.");
            5'd3:  bits = encode_row(".B....................................B.");
            5'd4:  bits = encode_row(".B....................................B.");
            5'd5:  bits = encode_row(".B..BBBBB..BBBBB..BBBBB..BBBBB..BBBBB.B.");
            5'd6:  bits = encode_row(".B.YYYYYB.YYYYY..YYYYYB.YYYYYB.YYYYY..B.");
            5'd7:  bits = encode_row(".B.YB..Y....YB...YB..YB.YB..YB...YB...B.");
            5'd8:  bits = encode_row(".B.YBBBBB...YB...YB..YB.YBBBYB...YB...B.");
            5'd9:  bits = encode_row(".B.YYYYYB...YB...YBBBYB.YYYYY....YB...B.");
            5'd10: bits = encode_row(".B.....YB...YB...YYYYYB.YB.YB....YB...B.");
            5'd11: bits = encode_row(".B.YB..YB...YB...YB..YB.YB.YB....YB...B.");
            5'd12: bits = encode_row(".B.YYYYYB...YB...YB..YB.YB.YB....YB...B.");
            5'd13: bits = encode_row(".B....................................B.");
            5'd14: bits = encode_row(".B....................................B.");
            5'd15: bits = encode_row(".B....................................B.");
            5'd16: bits = encode_row(".B...................WWW.WWW.WW.WW.WW.B.");
            5'd17: bits = encode_row(".B...................W.W.W.W.W..W..W..B.");
            5'd18: bits = encode_row(".B.YYYYYYYYY.........WWW.WWW.WW.WW.WW.B.");
            5'd19: bits = encode_row(".B.YYYYYYYYY.........W...WW..W...W..W.B.");
            5'd20: bits = encode_row(".B.YY..YY..Y.........W...W.W.WW.WW.WW.B.");
            5'd21: bits = encode_row(".B.YY..YY..Y..........................B.");
            5'd22: bits = encode_row(".B.YY..YY..Y.......WW.WWW.WWW.WWW.WW..B.");
            5'd23: bits = encode_row(".B.YY..YY..Y.......W..W.W.W.W.W.W.W...B.");
            5'd24: bits = encode_row(".B.YYYYYYYYY.......WW.WWW.WWW.W...WW..B.");
            5'd25: bits = encode_row(".B.YYYYYYYYY........W.W...W.W.W.W.W...B.");
            5'd26: bits = encode_row(".B.YYYYYYYYY.......WW.W...W.W.WWW.WW..B.");
            5'd27: bits = encode_row(".B....................................B.");
            5'd28: bits = encode_row(".BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB.");
            default: bits = 80'd0;   // row 29 and anything out of range
        endcase
    end
endmodule
