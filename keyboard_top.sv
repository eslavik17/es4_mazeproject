// module top(
//         input logic ps2_clk,
//         input logic ps2_data,
//         output logic [7:0] key_pressed,
//         output logic valid
// );

// // The game clock
// logic clk;
// logic reset = 0;

// // HSOSC component -> On chip oscillator
// SB_HFOSC #(
//         .CLKHF_DIV("0b00")
// ) osc (
//         .CLKHFPU(1'b1), // Power up
//         .CLKHFEN(1'b1), // Enable
//         .CLKHF(clk), // Clock output

//         // I got an error saying these pins were unititialized, so I set them
//         // all to 0
//         .TRIM0(1'b0), .TRIM1(1'b0), .TRIM2(1'b0), .TRIM3(1'b0), .TRIM4(1'b0),
//         .TRIM5(1'b0), .TRIM6(1'b0), .TRIM7(1'b0), .TRIM8(1'b0), .TRIM9(1'b0)
// );

// character_input keyboard(
//         .game_clk(clk),
//         .reset(reset),
//         .ps2_clk(ps2_clk),
//         .ps2_data(ps2_data),
//         .character(key_pressed),
//         .valid(valid)
// );


// endmodule