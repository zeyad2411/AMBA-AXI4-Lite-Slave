`timescale 1ns / 1ps
module reg_file (
    input             ACLK            ,
    input             ARESETN         ,

    // --- Read port ---
    input  [31:0]     ARADDR          ,
    input             ready_to_read   ,
    output reg [31:0] RDATA           ,
    output reg [1:0]  RRESP           ,

    // --- Write port ---
    input  [31:0]     AWADDR          ,
    input  [31:0]     WDATA           ,
    input  [3:0]      WSTRB           ,
    input             ready_to_write  ,
    output reg [1:0]  BRESP           
);

    reg [31:0] mem [0:254];

    localparam MAX_INDEX = 254;
    localparam OKAY      = 2'b00;
    localparam SLVERR    = 2'b10;

    // -------------------------------------------------------
    // BLOCK 1 — Clocked write path
    // -------------------------------------------------------
    integer i;
    always @(posedge ACLK or negedge ARESETN) begin
        if (!ARESETN) begin
            for (i = 0; i <= 254; i = i + 1)
                mem[i] <= 32'b0;
        end
        else begin
            if (ready_to_write && (AWADDR[31:2] <= MAX_INDEX)) begin
                if (WSTRB[0]) mem[AWADDR[31:2]][7:0]   <= WDATA[7:0];
                if (WSTRB[1]) mem[AWADDR[31:2]][15:8]  <= WDATA[15:8];
                if (WSTRB[2]) mem[AWADDR[31:2]][23:16] <= WDATA[23:16];
                if (WSTRB[3]) mem[AWADDR[31:2]][31:24] <= WDATA[31:24];
            end
        end
    end

    // -------------------------------------------------------
    // BLOCK 2 — Combinational read path + response codes
    // -------------------------------------------------------
    always @(*) begin

        RDATA = 32'b0;
        RRESP = OKAY;
        BRESP = OKAY;

        // --- READ ---
        if (ready_to_read) begin
            if (ARADDR[31:2] <= MAX_INDEX) begin
                RDATA = mem[ARADDR[31:2]];
                RRESP = OKAY;
            end else begin
                RDATA = 32'hDEADBEEF;
                RRESP = SLVERR;
            end
        end

        // --- WRITE RESPONSE ---
        if (ready_to_write) begin
            if (AWADDR[31:2] <= MAX_INDEX)
                BRESP = OKAY;
            else
                BRESP = SLVERR;
        end

    end

endmodule