module leaderboard #(
    parameter ENTRIES = 5,
    parameter NAME_LEN = 8
) (
    input logic clk,
    input logic reset,
    input logic save,
    input logic [NAME_LEN-1:0][7:0] name,
    input logic [6:0] time_taken,
    input logic [3:0] read_index,
    output logic [NAME_LEN-1:0][7:0] read_name,
    output logic [6:0] read_time,
    output logic busy,
    output logic done
);

    localparam ADDR_WIDTH =
        (ENTRIES > 1) ? $clog2(ENTRIES) : 1;

    localparam DATA_WIDTH = NAME_LEN*8 + 7;

    localparam [6:0] EMPTY_TIME = 7'h7F;

    localparam [NAME_LEN*8-1:0] EMPTY_NAME =
        {NAME_LEN{8'h20}};

    localparam [DATA_WIDTH-1:0] EMPTY_ENTRY =
        {EMPTY_NAME, EMPTY_TIME};

    // Block RAM: stores names and times together
    (* ram_style = "block" *)
    logic [DATA_WIDTH-1:0] entries [0:ENTRIES-1];

    initial begin
    for (int i = 0; i < ENTRIES; i++)
        entries[i] = EMPTY_ENTRY;
    end

    logic [DATA_WIDTH-1:0] pending_entry;
    logic [DATA_WIDTH-1:0] ram_data;
    logic [DATA_WIDTH-1:0] ram_write_data;

    logic [ADDR_WIDTH-1:0] slot;
    logic [ADDR_WIDTH-1:0] ram_read_addr;
    logic [ADDR_WIDTH-1:0] ram_write_addr;

    logic ram_write_enable;
    logic save_prev;
    logic shifting;
    logic display_valid;

    typedef enum logic [1:0] {
        INIT,
        IDLE,
        READ_ENTRY,
        PROCESS_ENTRY
    } state_type;

    state_type state;

    // Synchronous RAM read and write
    always_ff @(posedge clk) begin
        ram_data <= entries[ram_read_addr];

        if (ram_write_enable)
            entries[ram_write_addr] <= ram_write_data;
    end

    // RAM address and write control
    always_comb begin
        ram_read_addr = slot;
        ram_write_addr = slot;
        ram_write_data = pending_entry;
        ram_write_enable = 1'b0;

        case (state)

            INIT: begin
                ram_write_data = EMPTY_ENTRY;
                ram_write_enable = !reset;
            end

            IDLE: begin
                if (read_index < ENTRIES)
                    ram_read_addr = ADDR_WIDTH'(read_index);
                else
                    ram_read_addr = '0;
            end

            PROCESS_ENTRY: begin
                if (shifting ||
                    pending_entry[6:0] < ram_data[6:0]) begin
                    ram_write_enable = !reset;
                end
            end

            default: begin
                ram_write_enable = 1'b0;
            end

        endcase
    end

    // Sequential insertion state machine
    always_ff @(posedge clk) begin
        if (reset) begin
            state <= INIT;
            slot <= '0;
            pending_entry <= EMPTY_ENTRY;
            save_prev <= 1'b0;
            shifting <= 1'b0;
            done <= 1'b0;
            display_valid <= 1'b0;

        end else begin
            save_prev <= save;
            done <= 1'b0;

            display_valid <=
                (state == IDLE) &&
                (read_index < ENTRIES);

            case (state)

                // Initialize one RAM entry per cycle
                INIT: begin
                    if (slot == ADDR_WIDTH'(ENTRIES-1)) begin
                        slot <= '0;
                        state <= IDLE;
                    end else begin
                        slot <= slot + 1'b1;
                    end
                end

                // Wait for a new score
                IDLE: begin
                    if (save && !save_prev) begin
                        pending_entry <= {name, time_taken};
                        slot <= '0;
                        shifting <= 1'b0;
                        state <= READ_ENTRY;
                    end
                end

                // Wait for synchronous RAM read
                READ_ENTRY: begin
                    state <= PROCESS_ENTRY;
                end

                // Compare and update one entry
                PROCESS_ENTRY: begin
                    if (shifting ||
                        pending_entry[6:0] < ram_data[6:0]) begin

                        // Carry displaced entry forward
                        pending_entry <= ram_data;
                        shifting <= 1'b1;
                    end

                    if (slot == ADDR_WIDTH'(ENTRIES-1)) begin
                        state <= IDLE;
                        done <= 1'b1;
                    end else begin
                        slot <= slot + 1'b1;
                        state <= READ_ENTRY;
                    end
                end

                default: begin
                    state <= INIT;
                    slot <= '0;
                end

            endcase
        end
    end

    assign busy = (state != IDLE);

    assign read_name =
        (!busy && display_valid) ?
        ram_data[DATA_WIDTH-1:7] : EMPTY_NAME;

    assign read_time =
        (!busy && display_valid) ?
        ram_data[6:0] : EMPTY_TIME;

endmodule