module character_input_tb;
        logic game_clk = 0;
        logic ps2_data = 1;
        logic ps2_clk = 1;
        logic reset = 1;
        logic [7:0] character;
        logic valid;

        character_input dut(
                .game_clk(game_clk),
                .reset(reset),
                .ps2_clk(ps2_clk),
                .ps2_data(ps2_data),
                .character(character),
                .valid(valid)
        );

        // Set up an artificial game clock
        always #5 game_clk = ~game_clk;

        task automatic send_11_bits(input logic [10:0] bits);
        for (int i = 0; i < 11; i++) begin
                ps2_data = bits[i];
                #50000;  ps2_clk = 0;
                #50000;  ps2_clk = 1;
                #50000;
        end
        // Go back to idle after sending the frame
        ps2_data = 1;
        endtask

        always @(posedge game_clk) begin
                if (valid) $display("valid: %c (%h)", character, character);
                else if (dut.done) $display("INVALID! frame %b", dut.bit_stream);
        end

        initial begin

                #1000 reset = 0;
                #50000;
                send_11_bits(11'b11010000010);
                #50000;
                #50000;
                send_11_bits(11'b11010000100);
                #50000;
                #50000;
                send_11_bits(11'b10010000110);
                #50000;
                #50000;
                send_11_bits(11'b10010001110);
                #50000;
                #50000;
                $finish;
        end



endmodule
