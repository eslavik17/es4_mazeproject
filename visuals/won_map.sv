// won_map.sv
// Description: Encodes and stores the layout for the
//              won screen of the maze game.

module won_map (
    input  logic [5:0] row,
    output logic [111:0] bits // 56 tiles x 2 bits
);

    // Converts one 56-character string into 56 two-bit palette codes
    function automatic logic [111:0] encode_row(input logic [447:0] s);
        logic [7:0] c;
        logic [1:0] v;

        encode_row = 112'd0;

        for (int i = 0; i < 56; i++) begin
            c = s[8*(55-i) +: 8];
            case (c)
                "B":     v = 2'd1; // blue
                "G":     v = 2'd2; // green
                "W":     v = 2'd3; // white
                default: v = 2'd0; // black background
            endcase
            encode_row[2*(55-i) +: 2] = v;
        end
    endfunction

    /*
    . represents the background color
    B represents blue
    G represents green
    W represents white
    */

    always_comb begin
        case (row)
            6'd0:  bits = encode_row("........................................................");
            6'd1:  bits = encode_row(".GGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG.");
            6'd2:  bits = encode_row(".G....................................................G.");
            6'd3:  bits = encode_row(".G.................................G...............G..G.");
            6'd4:  bits = encode_row(".G.G.....B...............G....B...G....B....G.......G.G.");
            6'd5:  bits = encode_row(".G..G.....B.....G.........G....B........B..G....B.....G.");
            6'd6:  bits = encode_row(".G.............G......B........................B......G.");
            6'd7:  bits = encode_row(".G...................B................................G.");
            6'd8:  bits = encode_row(".G....................................................G.");
            6'd9:  bits = encode_row(".G.W...W.WWWW.W..W..W...W.WWWW.W..W.W.................G.");
            6'd10: bits = encode_row(".G.W...W.W..W.W..W..W...W.W..W.WW.W.W.................G.");
            6'd11: bits = encode_row(".G.W...W.W..W.W..W..W...W.W..W.WW.W.W.................G.");
            6'd12: bits = encode_row(".G.WWWWW.W..W.W..W..W...W.W..W.WWWW.W.................G.");
            6'd13: bits = encode_row(".G...W...W..W.W..W..W.W.W.W..W.W.WW.W.................G.");
            6'd14: bits = encode_row(".G...W...W..W.W..W..WWWWW.W..W.W..W...................G.");
            6'd15: bits = encode_row(".G...W...WWWW.WWWW..WW.WW.WWWW.W..W.W.................G.");
            6'd16: bits = encode_row(".G....................................................G.");
            6'd17: bits = encode_row(".G....................................................G.");
            6'd18: bits = encode_row(".G....................................................G.");
            6'd19: bits = encode_row(".G....................................................G.");
            6'd20: bits = encode_row(".G....................................................G.");
            6'd21: bits = encode_row(".G....................................................G.");
            6'd22: bits = encode_row(".G....................................................G.");
            6'd23: bits = encode_row(".G....................................................G.");
            6'd24: bits = encode_row(".G....................................................G.");
            6'd25: bits = encode_row(".G....................................................G.");
            6'd26: bits = encode_row(".G....................................................G.");
            6'd27: bits = encode_row(".G.......................................GGGGGGGGGGGG.G.");
            6'd28: bits = encode_row(".G.......................................GG..GGGG..GG.G.");
            6'd29: bits = encode_row(".G.......................................G.GG.GG.GG.G.G.");
            6'd30: bits = encode_row(".G.......................................GGGGGGGGGGGG.G.");
            6'd31: bits = encode_row(".G.......................................GG..GGGG..GG.G.");
            6'd32: bits = encode_row(".G.......................................G....GG....G.G.");
            6'd33: bits = encode_row(".G.......................................G....GG....G.G.");
            6'd34: bits = encode_row(".G.WWW.WWW.WW.WW.WW.BB.BBB.BBB.BB.BBB....G.GG.GG.GG.G.G.");
            6'd35: bits = encode_row(".G.W.W.W.W.W..W..W..B..B.B.B.B.B..B......GGGGGGGGGGGG.G.");
            6'd36: bits = encode_row(".G.WWW.WWW.WW.WW.WW.BB.BBB.BBB.B..BB.....GGG.GGGGG.GG.G.");
            6'd37: bits = encode_row(".G.W...WW..W...W..W..B.B...B.B.B..B......GGG.......GG.G.");
            6'd38: bits = encode_row(".G.W...W.W.WW.WW.WW.BB.B...B.B.BB.BBB....GGGGGGGGGGGG.G.");
            6'd39: bits = encode_row(".G....................................................G.");
            6'd40: bits = encode_row(".GGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG.");
            6'd41: bits = encode_row("........................................................");
            default: bits = 112'd0; // Anything out of range
        endcase
    end
endmodule
