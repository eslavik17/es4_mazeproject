module text_display #(
        parameter logic [9:0] corner_x = 10'd0, // Indicies of top left corner
        parameter logic [9:0] corner_y = 10'd0,
        parameter logic [3:0] num_chars = 4'd3 // the number of characters in the text, defaults to 3
) (
        input logic clk,
        input logic [9:0] x, y, // the indices of the current pixel
        input logic [num_chars - 1:0][6:0] text, // The ASCII text to display, num_chars characters long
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

        logic [6:0]  char_to_draw;
        logic [3:0]  glyph_row;
        logic [15:0] font_output;
        logic [15:0] glyph_bits;

        always_ff @(posedge clk) begin
                char_to_draw <= text[num_chars - 1 - char_idx];
                glyph_row <= dy[5:2];
                glyph_bits <= font_output;
        end

        logic [3:0] glyph_col_delay1, glyph_col_delay2, glyph_col_delay3;
        logic in_box_delay1, in_box_delay2, in_box_delay3;

        always_ff @(posedge clk) begin
                glyph_col_delay1 <= dx[5:2];
                glyph_col_delay2 <= glyph_col_delay1;
                glyph_col_delay3 <= glyph_col_delay2;
                in_box_delay1 <= in_box;
                in_box_delay2 <= in_box_delay1;
                in_box_delay3 <= in_box_delay2;
        end

        font_rom font(.clk(clk), .ch(char_to_draw), .row(glyph_row), .bits(font_output));

        assign on = in_box_delay3 && glyph_bits[4'd15 - glyph_col_delay3];

endmodule