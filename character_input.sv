module character_input(
        input logic game_clk,
        input logic reset,
	input logic ps2_clk,
	input logic ps2_data,
	output logic [7:0] character
);

        logic [10:0] bit_hist;
        logic [3:0] bit_count;

        logic [10:0] bit_stream;

        always_ff @(posedge ps2_clk) begin
                if (reset) begin
                        bit_count  <= '0;
                        bit_stream <= '0;
                end
                else if (bit_count == 4'd11) begin
                        bit_hist <= 1'b0;
                        bit_count <= 1'b0;
                        bit_stream <= bit_hist;
                end
                bit_hist <= { ps2_data, bit_hist[10:1] };
                bit_count <= bit_count + 1'b1;
        end

        assign character = bit_stream[8:1];

endmodule
