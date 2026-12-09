module decode_key(
        input logic [7:0] scan_code,
        output logic [7:0] ascii_char
);

        always_comb begin
                case (scan_code)
                        8'h1C: ascii_char = "a"; 8'h32: ascii_char = "b"; 8'h21: ascii_char = "c";
                        8'h23: ascii_char = "d"; 8'h24: ascii_char = "e"; 8'h2B: ascii_char = "f";
                        8'h34: ascii_char = "g"; 8'h33: ascii_char = "h"; 8'h43: ascii_char = "i";
                        8'h3B: ascii_char = "j"; 8'h42: ascii_char = "k"; 8'h4B: ascii_char = "l";
                        8'h3A: ascii_char = "m"; 8'h31: ascii_char = "n"; 8'h44: ascii_char = "o";
                        8'h4D: ascii_char = "p"; 8'h15: ascii_char = "q"; 8'h2D: ascii_char = "r";
                        8'h1B: ascii_char = "s"; 8'h2C: ascii_char = "t"; 8'h3C: ascii_char = "u";
                        8'h2A: ascii_char = "v"; 8'h1D: ascii_char = "w"; 8'h22: ascii_char = "x";
                        8'h35: ascii_char = "y"; 8'h1A: ascii_char = "z";
                        8'h5A: ascii_char = 8'h0D;  // enter
                        8'h66: ascii_char = 8'h7F;  // backspace
                        default: ascii_char = 8'h00;
                endcase
        end

endmodule