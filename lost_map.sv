// start_map.sv
// Written by Evey Slavik
// 12/04/26 
// Description: encodes the "you lost" screen and offers the player an option to try again.
//              If player selects y, bring back to enter name screen (or start?) and if 
//              they press n, then go to game title screen. 

module lost_map (
    input  logic [4:0]  row,
    output logic [79:0] bits    // 40 tiles x 2 bits, tile 0 in the top bits
);

// Using the same encoding as the start_map.sv 
function automatic logic [79:0] encode_row(input logic [319:0] s);
        logic [7:0] c;
        logic [1:0] v;
        encode_row = 80'd0;
        for (int i = 0; i < 40; i++) begin
            c = s[8*(39-i) +: 8];
            case (c)
                "R":     v = 2'd1; //red
                "Y":     v = 2'd2; //yellow
                "W":     v = 2'd3; //white
                default: v = 2'd0; // backround of black
            endcase
            encode_row[2*(39-i) +: 2] = v;
        end
    endfunction

/*
    In the following case statements:
    . represents the background color
    R is for any part that is red
    Y is for any part that is yellow
    W is for any part that is white
*/

// Line by line formatting for the screen
always_comb begin
        case (row)
            5'd0:  bits = encode_row("........................................");
            5'd1:  bits = encode_row(".RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR.");
            5'd2:  bits = encode_row(".R....................................R.");
            5'd3:  bits = encode_row(".R.W...W.WWW.W..W...W...WWW.WWW.WWWWW.R.");
            5'd4:  bits = encode_row(".R.W...W.W.W.W..W...W...W.W.W.....W...R.");
            5'd5:  bits = encode_row(".R.WWWWW.W.W.W..W...W...W.W.W.....W...R.");
            5'd6:  bits = encode_row(".R...W...W.W.W..W...W...W.W.WWW...W...R.");
            5'd7:  bits = encode_row(".R...W...W.W.W..W...W...W.W...W...W...R.");
            5'd8:  bits = encode_row(".R...W...WWW.WWWW...WWW.WWW.WWW...W...R.");
            5'd9:  bits = encode_row(".R....................................R.");
            5'd10: bits = encode_row(".R....RR...RR.......WWWWW.WWWW.W...W..R.");
            5'd11: bits = encode_row(".R...RRRR.RRRR........W...W..W.W...W..R.");
            5'd12: bits = encode_row(".R...RRR.RRRRR........W...WWWW.WWWWW..R.");
            5'd13: bits = encode_row(".R...RRRR.RRRR........W...W.W....W....R.");
            5'd14: bits = encode_row(".R....RR.RRRR.........W...W..W...W....R.");
            5'd15: bits = encode_row(".R.....RR.R...........................R.");
            5'd16: bits = encode_row(".R.......R............................R."); 
            5'd17: bits = encode_row(".R....................................R.");
            5'd18: bits = encode_row(".R.YYYYYYYYYY....WWW.WWW.WWW.W.W..W...R.");
            5'd19: bits = encode_row(".R.YYYYYYYYYY....W.W.W...W.W.W.WW.W...R.");
            5'd20: bits = encode_row(".R.YY.Y.Y.Y.Y....WWW.W.W.WWW.W.W.WW...R.");
            5'd21: bits = encode_row(".R.YYY.YYY.YY....W.W.WWW.W.W.W.W..W...R.");
            5'd22: bits = encode_row(".R.YY.Y.Y.Y.Y.........................R.");
            5'd23: bits = encode_row(".R.YYYYYYYYYY.............W.W..W.W..W.R.");
            5'd24: bits = encode_row(".R.YY.......Y.............WWW..W.WW.W.R.");
            5'd25: bits = encode_row(".R.YY.YYYYY.Y..............W..W..W.WW.R.");
            5'd26: bits = encode_row(".R.YYYYYYYYYY..............W..W..W..W.R.");
            5'd27: bits = encode_row(".R....................................R.");
            5'd28: bits = encode_row(".RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR.");
            default: bits = 80'd0;   // row 29 and out of range
        endcase
    end

endmodule
