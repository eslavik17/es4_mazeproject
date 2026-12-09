module character_input(
        input logic game_clk,
        input logic reset,
	input logic ps2_clk,
	input logic ps2_data,
	output logic [7:0] character,
        output logic valid
);

        // Step 1: Syncronize the clocks

        logic [1:0] ps2_clk_sync; // these hold stable clock values
        logic [1:0] ps2_data_sync; // data corresponding to stable clock values

        always_ff @(posedge game_clk) begin
                ps2_clk_sync <= { ps2_clk, ps2_clk_sync[1] };
                ps2_data_sync <= { ps2_data, ps2_data_sync[1] };
        end

        logic fall;

        // The falling edge is when the prev is 1 and current is 0
        assign fall = ~ps2_clk_sync[1] & ps2_clk_sync[0];

        // Step 2: track the bit history using a shift register
        
        logic [10:0] bit_hist;
        logic [3:0] bit_count;

        logic [10:0] bit_stream;
        logic done;

        always_ff @(posedge game_clk) begin
                done <= 1'b0;
                // Everything resets to 0
                if (reset) begin
                        bit_count  <= 4'b0;
                        bit_stream <= 11'b0;
                end
                // Only move bits on the falling edge of the ps2 clock
                else if (fall) begin
                        // Shift the bits to the right
                        bit_hist <= { ps2_data_sync[1], bit_hist[10:1] };
                        // Extract the bit stream after reading 10 bits
                        if (bit_count == 4'd10) begin
                                bit_hist <= 11'b0;
                                bit_count <= 4'b0;
                                done <= 1'b1;
                                bit_stream <= { ps2_data_sync[1], bit_hist[10:1] };
                        end
                        // Increment bit count
                        else bit_count <= bit_count + 1'b1;
                end
        end

        // Step 3: Verify (still haven't done)

        logic frame_ok;
        assign frame_ok = done && (bit_stream[0] == 1'b0) &&
                        (bit_stream[10] == 1'b1) &&
                        (^bit_stream[9:1] == 1'b1);

        logic release_next;

        always_ff @(posedge game_clk) begin
                valid <= 1'b0;
                if (reset) begin
                        release_next <= 1'b0;
                        character <= 8'b0;
                end
                else if (frame_ok) begin
                        if (bit_stream[8:1] == 8'hF0) // this code says the next is a release
                                release_next <= 1'b1;
                        else if (release_next)
                                release_next <= 1'b0;      // skip the released key
                        else begin
                                character <= bit_stream[8:1];
                                valid <= 1'b1;
                        end
                end
        end

endmodule
