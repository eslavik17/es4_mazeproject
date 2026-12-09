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
                        .clk(clk), .x(x), .y(y), .text(score_ascii), .on(on)
                );

endmodule