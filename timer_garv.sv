module timer_garv #(
	parameter CLK_FREQ = 12_000_000,
	parameter [6:0] START_SECONDS = 7'd90
) (
	input logic clk,
	input logic reset,
	input logic start,
	input logic stop,
	output logic [6:0] seconds_left,
	output logic [6:0] time_taken,
	output logic time_up
);

	logic [23:0] tick_count;
	logic running;
	logic start_prev;

	always_ff @(posedge clk) begin
		if (reset) begin
			tick_count <= 24'd0;
			running <= 1'b0;
			start_prev <= 1'b0;
			seconds_left <= START_SECONDS;
			time_up <= 1'b0;
		end else begin
			start_prev <= start;
			if (!start) time_up <= 1'b0;
			if (start && !start_prev) begin
				tick_count <= 24'd0;
				running <= 1'b1;
				seconds_left <= START_SECONDS;
				time_up <= 1'b0;
			end else if (stop) begin
				running <= 1'b0;
			end else if (running) begin
				if (tick_count == CLK_FREQ - 1) begin
					tick_count <= 24'd0;
					seconds_left <= seconds_left - 7'd1;
					if (seconds_left == 7'd1) begin
						running <= 1'b0;
						time_up <= 1'b1;
					end
				end else begin
					tick_count <= tick_count + 24'd1;
				end
			end
		end
	end

	assign time_taken = START_SECONDS - seconds_left;

endmodule
