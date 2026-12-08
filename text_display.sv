module text_display #(
        parameter logic [9:0] corner_x = 10'd0, // Indicies of top left corner
        parameter logic [9:0] corner_y = 10'd0,
        parameter logic [3:0] num_chars = 4'd3 // the number of characters in the text, defaults to 3
) (
        input logic [9:0] x, y, // the indices of the current pixel
        input logic [num_chars - 1:0][7:0] text, // The ASCII text to display, num_chars characters long
        output logic on // 1 = draw a text pixel here
);

        logic [9:0] dx, dy;
        assign dx = x - corner_x;
        assign dy = y - corner_y;

        logic [9:0] width;
        assign width = {num_chars, 6'b0};

        logic in_box; // high when we are inside the text box
        assign in_box = (x >= corner_x) && (x < corner_x + width) &&
                        (y >= corner_y) && (y < corner_y + 10'd64);

        logic [2:0] char_idx;
        assign char_idx = dx[8:6];

        logic [7:0] ascii_char; // the ascii code of the character being drawn at the current pixel
        assign ascii_char = text[num_chars - 1 - char_idx];
        
        logic [15:0] bits;
        font_rom font(.ch(ascii_char[6:0]), .row(dy[5:2]), .bits(bits));

        assign on = in_box && bits[4'd15 - dx[5:2]];

endmodule