module score_text #(
        parameter logic [9:0] X0 = 10'd240, // the indices of the top left corner
        parameter logic [9:0] Y0 = 10'd224
) (
        input logic clk,
        input logic [9:0] x, y, // the indices of the current pixel
        input  logic [6:0] score1, // the score1 to display (0-60)
        input  logic [6:0] score2, // the score2 to display (0-60)
        input logic [7:0] total_score,
        output logic       on // 1 = draw a text pixel here
);

        logic [3:0] score1_ones, score1_tens, score2_ones, score2_tens, total_score_ones, total_score_tens;

        dddd split_score1(.num(score1), .ones_digit(score1_ones), .tens_digit(score1_tens));
        dddd split_score2(.num(score2), .ones_digit(score2_ones), .tens_digit(score2_tens));
        dddd split_total_score(.num(total_score), .ones_digit(total_score_ones), .tens_digit(total_score_tens));

        

        // The ascii digits and then the letter s
        logic [7:0][6:0] score_ascii;
        // Syncronizer
        always_ff @(posedge clk) begin
                score_ascii <= {7'd48 + 7'(score1_tens), 7'd48 + 7'(score1_ones), 7'd43, 7'd48 + 7'(score2_tens), 7'd48 + 7'(score2_ones), 7'd61, 7'd48 + 7'(total_score_tens), 7'd48 + 7'(total_score_ones)};
        end
        

        text_display #(
                .corner_x(10'd50),
                .corner_y(10'd224),
                .num_chars(4'd8)
                )
                my_text (
                        .clk(clk), .x(x), .y(y), .text(score_ascii), .on(on)
                );

endmodule