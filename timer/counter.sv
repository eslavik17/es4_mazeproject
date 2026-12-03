module counter (
        input logic clk,
        output logic second,
        output logic [25:0] count
);

logic [25:0] next;
logic [25:0] second_counter;
logic [25:0] next_second_counter;

always_comb begin 
        next = (count == '1) ? '0 : count + 1;
        next_second_counter = (second_counter == 48000000) ? 0 : second_counter + 1;
end

always_ff @(posedge clk) begin
        count <= next;
        second_counter <= next_second_counter;
end

assign second = (second_counter == 48000000);

endmodule