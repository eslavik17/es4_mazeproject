module leaderboard #(
	parameter ENTRIES = 10,
	parameter NAME_LEN = 8
) (
	input logic clk,
	input logic reset,
	input logic save,
	input logic [0:NAME_LEN-1][7:0] name,
	input logic [6:0] time_taken,
	input logic [3:0] read_index,
	output logic [0:NAME_LEN-1][7:0] read_name,
	output logic [6:0] read_time,
	output logic busy,
	output logic done
);

	localparam [6:0] EMPTY_TIME = 7'h7F;
	localparam [NAME_LEN*8-1:0] EMPTY_NAME = {NAME_LEN{8'h20}};

	logic [0:NAME_LEN-1][7:0] names [0:ENTRIES-1];
	logic [6:0] times [0:ENTRIES-1];

	logic save_prev;
	logic [0:NAME_LEN-1][7:0] pending_name;
	logic [6:0] pending_time;
	logic inserting;
	logic found;
	integer i;
	integer slot;

	always_ff @(posedge clk) begin
		if (reset) begin
			for (i = 0; i < ENTRIES; i = i + 1) begin
				names[i] <= EMPTY_NAME;
				times[i] <= EMPTY_TIME;
			end
			save_prev <= 1'b0;
			pending_name <= EMPTY_NAME;
			pending_time <= EMPTY_TIME;
			inserting <= 1'b0;
			done <= 1'b0;
		end else begin
			save_prev <= save;
			done <= 1'b0;
			if (save && !save_prev && !inserting) begin
				pending_name <= name;
				pending_time <= time_taken;
				inserting <= 1'b1;
			end else if (inserting) begin
				found = 1'b0;
				slot = 0;
				for (i = 0; i < ENTRIES; i = i + 1) begin
					if (!found && pending_time < times[i]) begin
						found = 1'b1;
						slot = i;
					end
				end
				if (found) begin
					for (i = ENTRIES - 1; i > 0; i = i - 1) begin
						if (i > slot) begin
							names[i] <= names[i-1];
							times[i] <= times[i-1];
						end
					end
					names[slot] <= pending_name;
					times[slot] <= pending_time;
				end
				inserting <= 1'b0;
				done <= 1'b1;
			end
		end
	end

	assign busy = inserting;
	assign read_name = (read_index < ENTRIES) ? names[read_index] : EMPTY_NAME;
	assign read_time = (read_index < ENTRIES) ? times[read_index] : EMPTY_TIME;

endmodule
