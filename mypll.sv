/**
 * mypll.sv
 *
 * Given input frequency:        12.000 MHz
 * Requested output frequency:   25.175 MHz
 * Achieved output frequency:    25.125 MHz
 */

module mypll(
	input  clock_in,
	output clock_out,
	output locked,
	output global_clock
	);

SB_PLL40_CORE #(
		.FEEDBACK_PATH("SIMPLE"),
		.DIVR(4'b0000),		// DIVR =  0
		.DIVF(7'b1000010),	// DIVF = 66
		.DIVQ(3'b101),		// DIVQ =  5
		.FILTER_RANGE(3'b001)	// FILTER_RANGE = 1
	) uut (
		.LOCK(locked),
		.RESETB(1'b1),
		.BYPASS(1'b0),
		.REFERENCECLK(clock_in),
		.PLLOUTCORE(clock_out),
		.PLLOUTGLOBAL(global_clock), 
   		.EXTFEEDBACK(1'b0), 
    	.DYNAMICDELAY(8'b00000000),
    	.LATCHINPUTVALUE(1'b0),
    	.SDO(),
    	.SDI(1'b0),
    	.SCLK(1'b0)
		);

endmodule
