module timer(
        input logic reset, is_paused,
        output logic tens_digit_on,
        output logic ones_digit_on,
        output logic [6:0] segments,
        output logic [6:0] time_left
);

logic clk;
logic [25:0] count; // This is redundant with the frame count
logic second;

// HSOSC component -> On chip oscillator
SB_HFOSC #(
        .CLKHF_DIV("0b00")
) osc (
        .CLKHFPU(1'b1), // Power up
        .CLKHFEN(1'b1), // Enable
        .CLKHF(clk), // Clock output

        // I got an error saying these pins were unititialized, so I set them
        // all to 0
        .TRIM0(1'b0), .TRIM1(1'b0), .TRIM2(1'b0), .TRIM3(1'b0), .TRIM4(1'b0),
        .TRIM5(1'b0), .TRIM6(1'b0), .TRIM7(1'b0), .TRIM8(1'b0), .TRIM9(1'b0)
);

// Initalize the 26 bit counter
counter clk_count(.clk(clk), .second(second), .count(count));

// Whether each digit is on
assign tens_digit_on = count[18];
assign ones_digit_on = ~count[18];

// The value of each digit
logic [3:0] tens_digit;
logic [3:0] ones_digit;

logic [6:0] num;
logic [6:0] next;

always_ff @(posedge clk) begin
        if (reset) num <= 7'd60;
        else if (second && ~is_paused) num <= next;
end

// always_ff @(posedge second) begin
//         if (reset) num <= 7'd60;
        
// end

always_comb begin
        next = (num == 0) ? 7'd0 : num - 1'b1;
end

dddd my_dddd(.num(num), .ones_digit(ones_digit), .tens_digit(tens_digit));

sevenseg ssd(.D(ones_digit_on ? ones_digit : tens_digit), .S(segments));

assign time_left = num;

endmodule