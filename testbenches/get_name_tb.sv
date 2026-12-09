module get_name_tb;
        logic clk = 0;
        logic reset = 1;
        logic [7:0] key;
        logic key_valid;
	logic [0:7][7:0] name;
        logic [3:0] len;
        logic done;

        get_name dut(
                .clk(clk),
                .reset(reset),
                .key_scan_code(key),
                .key_valid(key_valid),
                .name(name),
                .len(len),
                .done(done)
        );

        logic ps2_clk = 1;
        logic ps2_data = 1;

        character_input char_reader(
                .game_clk(clk),
                .reset(reset),
                .ps2_clk(ps2_clk),
                .ps2_data(ps2_data),
                .character(key),
                .valid(key_valid)
        );


        // Set up an artificial game clock
        always #5 clk = ~clk;

        always @(posedge clk) begin
                if (key_valid) begin
                        $display("Key: %c (%h)", key, key);
                        @(posedge clk); // This makes it wait one more clock cycle
                        $display("len: %d, done: %b", len, done);
                        $display("Current name: %s", name);
                end

        end

        task automatic send_11_bits(input logic [10:0] bits);
        for (int i = 0; i < 11; i++) begin
                ps2_data = bits[i];
                #20000;  ps2_clk = 0;
                #40000;  ps2_clk = 1;
                #20000;
        end
        // Go back to idle after sending the frame
        ps2_data = 1;
        endtask

        initial begin

                #1000 reset = 0;
                #50000;
                send_11_bits(11'b10011000010); // A
                #50000;
                #50000;
                send_11_bits(11'b10011000100); // B
                #50000;
                #50000;
                send_11_bits(11'b11011000110); // C
                #50000;
                #50000;
                send_11_bits(11'b11011001110); // G (invalid)
                #50000;
                #50000;
                send_11_bits(11'b10011111110); // DELETE
                #50000;
                #50000;
                send_11_bits(11'b10011111110); // DELETE
                #50000;
                #50000;
                send_11_bits(11'b10011111110); // DELETE
                #50000;
                #50000;
                send_11_bits(11'b10011111110); // DELETE
                #50000;
                #50000;
                send_11_bits(11'b10011111110); // DELETE
                #50000;
                #50000;
                send_11_bits(11'b10011010110); // k
                #50000;
                #50000;
                send_11_bits(11'b10011110010); // y
                #50000;
                #50000;
                send_11_bits(11'b11011100100); // r
                #50000;
                #50000;
                send_11_bits(11'b10011000010); // a
                #50000;
                #50000;
                send_11_bits(11'b10011111110); // DELETE
                #50000;
                #50000;
                send_11_bits(11'b10011000010); // a
                #50000;
                #50000;
                send_11_bits(11'b10000011010); // ENTER
                #50000;
                #50000;
                $finish;
        end



endmodule