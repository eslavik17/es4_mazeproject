module get_name #( parameter logic [3:0] MAX_LEN = 8 )(
	input logic clk,
        input logic reset,
	input logic [7:0] key_scan_code,
        input logic key_valid,
	output logic [MAX_LEN-1:0][6:0] name, // MAX_LEN chars, each is 8 bits
        output logic [3:0] len, // How many characters are in the name
        output logic done
);

logic [7:0] key_ascii;

decode_key my_decoder(.scan_code(key_scan_code), .ascii_char(key_ascii));

always_ff @(posedge clk) begin
        if (reset) begin
                name <= { MAX_LEN{7'b0100000} }; // fill with spaces
                len  <= '0;
                done <= 1'b0;
        end
        if (key_valid && key_ascii == 8'h7f) begin // Case 1: delete key is pressed
                if (len > 0) begin // Only delete a char if there is one
                        name[MAX_LEN - len] <= 7'h20;
                        len <= len - 1'b1;
                end
        end
        else if (key_valid && (len < MAX_LEN)) begin
                if (key_ascii == 8'h0d) begin // Case 2: enter key is pressed
                        if (len > 0) begin // Will not accept empty names
                                done <= 1'b1;
                        end
                end
                else if (key_ascii >= 8'h61 && key_ascii <= 8'h7a) begin // Case 3: a valid key is pressed
                        name[MAX_LEN - len - 1] <= key_ascii[6:0];
                        len <= len + 1'b1;
                end
        end
end

endmodule