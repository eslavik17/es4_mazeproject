// name_map.sv
// Evey Slavik
// 12/06/26
// Description: How the initial screen of the game will appear
// going to make the pixel dimensions 80 * 60 for this one so it's more complex

module name_map (
    input  logic [5:0]  row,
    output logic [159:0] bits    // 80 tiles x 2 bits, tile 0 in the top bits
);

// Using the same encoding as the start_map.sv 
function automatic logic [159:0] encode_row(input logic [639:0] s);
        logic [7:0] c;
        logic [1:0] v;
        encode_row = 160'd0;
        for (int i = 0; i < 80; i++) begin
            c = s[8*(79-i) +: 8];
            case (c)
                "B":     v = 2'd1; //blue
                "Y":     v = 2'd2; //yellow
                default: v = 2'd0; // backround of black
            endcase
            encode_row[2*(79-i) +: 2] = v;
        end
endfunction

/*
    In the following case statements:
    . represents the background color
    B is for any part that is blue
    Y is for any part that is yellow
*/

always_comb begin
    case (row)
        6'd0: bits = encode_row("................................................................................");
        6'd1: bits = encode_row("..BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB.");
        6'd2: bits = encode_row(".YYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYB.");
        6'd3: bits = encode_row(".YB..........................................................................YB.");
        6'd4: bits = encode_row(".YB.YYY.Y.Y.YYY..............................................................YB.");
        6'd5: bits = encode_row(".YB..Y..Y.Y.Y................................................................YB.");
        6'd6: bits = encode_row(".YB..Y..YYY.YY...............................................................YB.");
        6'd7: bits = encode_row(".YB..Y..Y.Y.Y................................................................YB.");
        6'd8: bits = encode_row(".YB..Y..Y.Y.YYY..............................................................YB.");
        6'd9: bits = encode_row(".YB..........................................................................YB.");
        6'd10: bits = encode_row(".YB...BBB..........BBBBBBBBBB...BBBBBBBBBBB...BBBBBBBBBBB....................YB.");
        6'd11: bits = encode_row(".YB..BBBB.........BBBBBBBBBBB..BBBBBBBBBBBB..BBBBBBBBBBBB....................YB.");
        6'd12: bits = encode_row(".YB.YYYBB........YYYYYYYYYYBB.YYYYYYYYYYYBB.YYYYYYYYYYYBB....................YB.");
        6'd13: bits = encode_row(".YB.YYYBB........YYYYYYYYYYBB.YYYYYYYYYYYB..YYYYYYYYYYYB.....................YB.");
        6'd14: bits = encode_row(".YB.YYYBB........YYYYYYYYYYBB.YYYYYYYYYYY...YYYYYYYYYYY......................YB.");
        6'd15: bits = encode_row(".YB.YYYBB........YYYBB..YYYBB.YYYBBBBBBBBBB.....YYYBB........................YB.");
        6'd16: bits = encode_row(".YB.YYYBB........YYYBB..YYYBB.YYYBBBBBBBBBB.....YYYBB........................YB.");
        6'd17: bits = encode_row(".YB.YYYBB........YYYBB..YYYBB.YYYYYYYYYYYBB.....YYYBB........................YB.");
        6'd18: bits = encode_row(".YB.YYYBB........YYYBB..YYYBB.YYYYYYYYYYYBB.....YYYBB........................YB.");
        6'd19: bits = encode_row(".YB.YYYBB........YYYBB..YYYBB.YYYYYYYYYYYBB.....YYYBB........................YB.");
        6'd20: bits = encode_row(".YB.YYYBBBBBBBBB.YYYBBBBYYYBB...BBBBBBYYYBB.....YYYBB........................YB.");
        6'd21: bits = encode_row(".YB.YYYBBBBBBBBB.YYYBBBBYYYBB..BBBBBBBYYYBB.....YYYBB........................YB.");
        6'd22: bits = encode_row(".YB.YYYYYYYYYYBB.YYYYYYYYYYBB.YYYYYYYYYYYBB.....YYYBB........................YB.");
        6'd23: bits = encode_row(".YB.YYYYYYYYYYB..YYYYYYYYYYB..YYYYYYYYYYYB......YYYB.........................YB.");
        6'd24: bits = encode_row(".YB.YYYYYYYYYY...YYYYYYYYYY...YYYYYYYYYYY.......YYY..........................YB.");
        6'd25: bits = encode_row(".YB..........................................................................YB.");
        6'd26: bits = encode_row(".YB...BBBBBBBBB....BBB..........BBBBBBBBBB...BBBBBBBBBBBB...BBB.....BBBBB....YB.");
        6'd27: bits = encode_row(".YB..BBBBBBBBBB...BBBB.........BBBBBBBBBBB..BBBBBBBBBBBBB..BBBB....BBBBB.....YB.");
        6'd28: bits = encode_row(".YB.YYYYYYYYYBBB.YYYBB........YYYYYYYYYYBB.YYYYYYYYYYYYBB.YYYBB..YYYYBB......YB.");
        6'd29: bits = encode_row(".YB.YYYYYYYYYYBB.YYYBB........YYYYYYYYYYBB.YYYYYYYYYYYYBB.YYYBB.YYYYBB.......YB.");
        6'd30: bits = encode_row(".YB.YYYBB.YYYYBB.YYYBB........YYYYYYYYYYBB.YYYYYYYYYYYYBB.YYYBBYYYYBB........YB.");
        6'd31: bits = encode_row(".YB.YYYBB..YYYBB.YYYBB........YYYBB..YYYBB.YYYBB....YYYB..YYYBYYYYBB.........YB.");
        6'd32: bits = encode_row(".YB.YYYBB..YYYB..YYYBB........YYYBB..YYYBB.YYYBB....YYY...YYYYYYYBB..........YB.");
        6'd33: bits = encode_row(".YB.YYYBBBYYY....YYYBB........YYYBB..YYYBB.YYYBB..........YYYYYYBB...........YB.");
        6'd34: bits = encode_row(".YB.YYYYYYYB.....YYYBB........YYYBB..YYYBB.YYYBB..........YYYYYBB............YB.");
        6'd35: bits = encode_row(".YB.YYYYYYYYYBB..YYYBB........YYYBB..YYYBB.YYYBB.....BBBB.YYYYYYBB...........YB.");
        6'd36: bits = encode_row(".YB.YYYBB.YYYYBB.YYYBB........YYYBB..YYYBB.YYYBB....BBBBB.YYYYYYYBB..........YB.");
        6'd37: bits = encode_row(".YB.YYYBB..YYYBB.YYYBBBBBBBBB.YYYBBBBYYYBB.YYYBBBBBBYYYBB.YYYBYYYYBB.........YB.");
        6'd38: bits = encode_row(".YB.YYYBB..YYYBB.YYYBBBBBBBBB.YYYBBBBYYYBB.YYYBBBBBBYYYBB.YYYBBYYYYBB........YB.");
        6'd39: bits = encode_row(".YB.YYYBBBYYYYBB.YYYYYYYYYYBB.YYYYYYYYYYBB.YYYYYYYYYYYYBB.YYYBB.YYYYBB.......YB.");
        6'd40: bits = encode_row(".YB.YYYYYYYYYBB..YYYYYYYYYYB..YYYYYYYYYYB..YYYYYYYYYYYYB..YYYB...YYYYBB......YB.");
        6'd41: bits = encode_row(".YB.YYYYYYYY.....YYYYYYYYYY...YYYYYYYYYY...YYYYYYYYYYYY...YYY.....YYYY.......YB.");
        6'd42: bits = encode_row(".YB..........................................................................YB.");
        6'd43: bits = encode_row(".YB..........................................................................YB.");
        6'd44: bits = encode_row(".YB..........................................................................YB.");
        6'd45: bits = encode_row(".YB..........................................................................YB.");
        6'd46: bits = encode_row(".YB..........................................................................YB.");
        6'd47: bits = encode_row(".YB..........................................................................YB.");
        6'd48: bits = encode_row(".YB..........................................................................YB.");
        6'd49: bits = encode_row(".YB..........................................................................YB.");
        6'd50: bits = encode_row(".YB..........................................................................YB.");
        6'd51: bits = encode_row(".YB..........................................................................YB.");
        6'd52: bits = encode_row(".YB..........................................................................YB.");
        6'd53: bits = encode_row(".YB..........................................................................YB.");
        6'd54: bits = encode_row(".YB..........................................................................YB.");
        6'd55: bits = encode_row(".YB..........................................................................YB.");
        6'd56: bits = encode_row(".YB..........................................................................YB.");
        6'd57: bits = encode_row(".YBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBYB.");
        6'd58: bits = encode_row(".YYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYYY..");
        6'd59: bits = encode_row("................................................................................");
        default: bits = 160'd0;
    endcase
end

endmodule 