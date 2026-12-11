// dddd splits a 7 bit number into a decimal ones digit and tens digit, which
// are 4 bits each
module dddd (
        input logic [6:0] num,
        output logic [3:0] ones_digit,
        output logic [3:0] tens_digit
);

logic [13:0] tensplace;

// Do the math to split up the digits. Input `num` is 6 bit unsigned
//assign ones_digit = 4'(num % 4'd10); // Low digit result is 4 bit unsigned

// Multiply by 102. Intermediate term is 14 bit unsigned
assign tensplace = num * 7'd103;

// Divide by 1024 (2^10). High digit result is 4 bit unsigned
assign tens_digit = tensplace[13:10];
assign ones_digit = 4'(num - (7'(tens_digit) * 7'd10)); // Low digit result is 4 bit unsigned

endmodule