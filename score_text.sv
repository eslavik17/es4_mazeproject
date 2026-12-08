// module score_text #(
//         parameter logic [9:0] X0 = 10'd240, // the indices of the top left corner
//         parameter logic [9:0] Y0 = 10'd224
// ) (
//         input logic [9:0] x, y, // the indices of the current pixel
//         input  logic [6:0] score, // the score to display (0-60)
//         output logic       on // 1 = draw a text pixel here
// );

//         logic [3:0] ones, tens;

//         dddd split(.num(score), .ones_digit(ones), .tens_digit(tens));

//         logic [9:0] dx, dy;
//         assign dx = x - X0; // the distance between x and the corner x
//         assign dy = y - Y0; // the distance between y and the corner y
        
//         logic in_box; // high when we are inside the score text
//         assign in_box = (x >= X0) && (x < X0 + 10'd192) &&   // 3 characters wide
//                         (y >= Y0) && (y < Y0 + 10'd64);

//         logic [6:0] ch; // the ascii code of the character being drawn at the current pixel
        
//         always_comb begin
//                 case (dx[7:6]) // each digit is 32 px wide, so divide by 32 to get which digit
//                         2'd0:    ch = 7'd48 + 7'(tens); // the ascii code of the digit
//                         2'd1:    ch = 7'd48 + 7'(ones);
//                         default: ch = 7'd115; // the ascii code of s
//                 endcase
//         end
        
//         logic [15:0] bits;
        
//         // get the glyph row at 2x size
//         font_rom font(.ch(ch), .row(dy[5:2]), .bits(bits));

//         // flip the bits order (column 0 is the left most, 15 is the right most)
//         assign on = in_box && bits[4'd15 - dx[5:2]];

// endmodule

module score_text #(
        parameter logic [9:0] X0 = 10'd240, // the indices of the top left corner
        parameter logic [9:0] Y0 = 10'd224
) (
        input logic clk,
        input logic [9:0] x, y, // the indices of the current pixel
        input  logic [6:0] score, // the score to display (0-60)
        output logic       on // 1 = draw a text pixel here
);

        logic [3:0] ones, tens;

        dddd split(.num(score), .ones_digit(ones), .tens_digit(tens));

        

        // The ascii digits and then the letter s
        logic [2:0][6:0] score_ascii;
        // Syncronizer
        always_ff @(posedge clk) begin
                score_ascii <= {7'd48 + 7'(tens), 7'd48 + 7'(ones), 7'd115};
        end
        

        text_display #(
                .corner_x(10'd240),
                .corner_y(10'd224),
                .num_chars(4'd3)
                )
                my_text (
                        .x(x), .y(y), .text(score_ascii), .on(on)
                );

endmodule