
module ahb_master (
    input         HCLK,
    input         HRESETn,

    // Control inputs
    input         start,
    input         write,
    input  [31:0] addr,
    input  [31:0] wdata,

    output reg [31:0] rdata,
    output reg        done,

    // AHB-Lite signals
    output reg [31:0] HADDR,
    output reg        HWRITE,
    output reg [1:0]  HTRANS,
    output reg [2:0]  HSIZE,
    output reg [2:0]  HBURST,
    output reg        HSEL,
    output reg [31:0] HWDATA,

    input      [31:0] HRDATA,
    input             HREADY,
    input             HRESP
);

    // FSM states
    parameter IDLE  = 2'b00;
    parameter ADDR  = 2'b01;
    parameter DATA  = 2'b10;

    reg [1:0] state;

    reg [31:0] addr_reg;
    reg [31:0] data_reg;
    reg        write_reg;

    always @(posedge HCLK or negedge HRESETn) begin

        if (!HRESETn) begin
            state  <= IDLE;
            HADDR  <= 0;
            HWRITE <= 0;
            HTRANS <= 2'b00;
            HSIZE  <= 3'b010;
            HBURST <= 3'b000;
            HSEL   <= 0;
            HWDATA <= 0;
            rdata  <= 0;
            done   <= 0;
        end

        else begin

            done <= 0;

            case (state)

                // IDLE state
                IDLE: begin
                    HTRANS <= 2'b00;
                    HSEL   <= 0;

                    if (start) begin
                        addr_reg  <= addr;
                        data_reg  <= wdata;
                        write_reg <= write;
                        state     <= ADDR;
                    end
                end

                // ADDRESS phase
                ADDR: begin
                    HADDR  <= addr_reg;
                    HWRITE <= write_reg;
                    HTRANS <= 2'b10;  // NONSEQ
                    HSEL   <= 1;

                    if (HREADY) begin
                        state <= DATA;
                    end
                end

                // DATA phase
                DATA: begin
                    HTRANS <= 2'b00;

                    if (write_reg)
                        HWDATA <= data_reg;

                    if (HREADY) begin

                        if (!write_reg)
                            rdata <= HRDATA;

                        done  <= 1;
                        HSEL  <= 0;
                        state <= IDLE;

                    end
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule
