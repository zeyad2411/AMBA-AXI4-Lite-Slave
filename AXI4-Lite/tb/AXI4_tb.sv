`timescale 1ns / 1ps
module AXI4_tb();

// ---------signal declaration------------
    reg                       ACLK_W_tb          ;
    reg                       ARESETN_W_tb       ;
    reg  [31:0]               ARADDR_W_tb        ;
    reg  [3:0]                ARCACHE_W_tb       ;
    reg  [2:0]                ARPROT_W_tb        ;
    reg                       ARVALID_W_tb       ;
    reg                       RREADY_W_tb        ;
    reg  [31:0]               AWADDR_W_tb        ;
    reg  [3:0]                AWCACHE_W_tb       ;
    reg  [2:0]                AWPROT_W_tb        ;
    reg                       AWVALID_W_tb       ;
    reg  [31:0]               WDATA_W_tb         ;
    reg                       WVALID_W_tb        ;
    reg  [3:0]                WSTRB_W_tb         ;
    reg                       BREADY_W_tb        ;
    wire                      ARREADY_W_tb       ;
    wire                      RVALID_W_tb        ;
    wire [1:0]                RRESP_W_tb         ;
    wire [31:0]               RDATA_W_tb         ;
    wire                      AWREADY_W_tb       ;
    wire                      WREADY_W_tb        ;
    wire [1:0]                BRESP_W_tb         ;
    wire                      BVALID_W_tb        ;

// latching registers — sample on posedge, not negedge
    reg [1:0]  latched_bresp ;
    reg [31:0] latched_rdata ;
    reg [1:0]  latched_rresp ;

// clock generation
initial begin
    ACLK_W_tb = 0;
    forever #5 ACLK_W_tb = ~ACLK_W_tb;
end

// DUT instantiation
AXI4_wrapper DUT(
    .ACLK_W      ( ACLK_W_tb    ),
    .ARESETN_W   ( ARESETN_W_tb ),
    .ARADDR_W    ( ARADDR_W_tb  ),
    .ARCACHE_W   ( ARCACHE_W_tb ),
    .ARPROT_W    ( ARPROT_W_tb  ),
    .ARVALID_W   ( ARVALID_W_tb ),
    .RREADY_W    ( RREADY_W_tb  ),
    .AWADDR_W    ( AWADDR_W_tb  ),
    .AWCACHE_W   ( AWCACHE_W_tb ),
    .AWPROT_W    ( AWPROT_W_tb  ),
    .AWVALID_W   ( AWVALID_W_tb ),
    .WDATA_W     ( WDATA_W_tb   ),
    .WVALID_W    ( WVALID_W_tb  ),
    .WSTRB_W     ( WSTRB_W_tb   ),
    .BREADY_W    ( BREADY_W_tb  ),
    .ARREADY_W   ( ARREADY_W_tb ),
    .RVALID_W    ( RVALID_W_tb  ),
    .RRESP_W     ( RRESP_W_tb   ),
    .RDATA_W     ( RDATA_W_tb   ),
    .AWREADY_W   ( AWREADY_W_tb ),
    .WREADY_W    ( WREADY_W_tb  ),
    .BRESP_W     ( BRESP_W_tb   ),
    .BVALID_W    ( BVALID_W_tb  )
);

// -------------------------------------------------------
// Task: WRITE
// -------------------------------------------------------
task axi_write;
    input [31:0] addr;
    input [31:0] data;
    input [3:0]  strb;
    begin
        @(negedge ACLK_W_tb);
        AWADDR_W_tb  = addr;
        AWVALID_W_tb = 1'b1;
        WDATA_W_tb   = data;
        WSTRB_W_tb   = strb;
        WVALID_W_tb  = 1'b1;
        BREADY_W_tb  = 1'b1;

        @(posedge ACLK_W_tb);
        while (!AWREADY_W_tb) @(posedge ACLK_W_tb);
        while (!WREADY_W_tb)  @(posedge ACLK_W_tb);

        @(negedge ACLK_W_tb);
        AWVALID_W_tb = 1'b0;
        WVALID_W_tb  = 1'b0;

        // wait for BVALID and latch BRESP on the SAME posedge
        @(posedge ACLK_W_tb);
        while (!BVALID_W_tb) @(posedge ACLK_W_tb);
        latched_bresp = BRESP_W_tb;   // sample here — FSM still in Respond

        @(negedge ACLK_W_tb);
        BREADY_W_tb = 1'b0;

        // extra margin: let mem[] commit before next operation
        repeat(2) @(posedge ACLK_W_tb);

        if (latched_bresp == 2'b00)
            $display("WRITE OK  | addr=0x%08X data=0x%08X strb=%04b | BRESP=OKAY",
                      addr, data, strb);
        else
            $display("WRITE ERR | addr=0x%08X data=0x%08X strb=%04b | BRESP=SLVERR",
                      addr, data, strb);
    end
endtask

// -------------------------------------------------------
// Task: READ
// -------------------------------------------------------
task axi_read;
    input [31:0] addr;
    begin
        @(negedge ACLK_W_tb);
        ARADDR_W_tb  = addr;
        ARVALID_W_tb = 1'b1;
        RREADY_W_tb  = 1'b1;

        @(posedge ACLK_W_tb);
        while (!ARREADY_W_tb) @(posedge ACLK_W_tb);

        @(negedge ACLK_W_tb);
        ARVALID_W_tb = 1'b0;

        // wait for RVALID and latch on the SAME posedge
        @(posedge ACLK_W_tb);
        while (!RVALID_W_tb) @(posedge ACLK_W_tb);
        latched_rdata = RDATA_W_tb;   // sample here — FSM still in to_slave
        latched_rresp = RRESP_W_tb;

        @(negedge ACLK_W_tb);
        RREADY_W_tb = 1'b0;

        if (latched_rresp == 2'b00)
            $display("READ  OK  | addr=0x%08X | RDATA=0x%08X | RRESP=OKAY",
                      addr, latched_rdata);
        else
            $display("READ  ERR | addr=0x%08X | RDATA=0x%08X | RRESP=SLVERR",
                      addr, latched_rdata);
    end
endtask

// -------------------------------------------------------
// Stimulus
// -------------------------------------------------------
initial begin
    ARESETN_W_tb = 1'b0;
    ARADDR_W_tb  = 32'b0;  ARCACHE_W_tb = 4'b0;  ARPROT_W_tb  = 3'b0;
    ARVALID_W_tb = 1'b0;   RREADY_W_tb  = 1'b0;
    AWADDR_W_tb  = 32'b0;  AWCACHE_W_tb = 4'b0;  AWPROT_W_tb  = 3'b0;
    AWVALID_W_tb = 1'b0;   WDATA_W_tb   = 32'b0;
    WVALID_W_tb  = 1'b0;   WSTRB_W_tb   = 4'b0;  BREADY_W_tb  = 1'b0;

    repeat(3) @(posedge ACLK_W_tb);
    @(negedge ACLK_W_tb);
    ARESETN_W_tb = 1'b1;
    repeat(2) @(posedge ACLK_W_tb);

    $display("--------------------------------------------");
    $display("TEST 1: Basic write then read back");
    $display("--------------------------------------------");
    axi_write(32'h00000000, 32'hAABBCCDD, 4'b1111);
    axi_read (32'h00000000);  // expect 0xAABBCCDD

    $display("--------------------------------------------");
    $display("TEST 2: Byte-lane write (low byte only)");
    $display("--------------------------------------------");
    axi_write(32'h00000004, 32'hDEADBEEF, 4'b0001);
    axi_read (32'h00000004);  // expect 0x000000EF

    $display("--------------------------------------------");
    $display("TEST 3: Back-to-back writes, then reads");
    $display("--------------------------------------------");
    axi_write(32'h00000008, 32'h11111111, 4'b1111);
    axi_write(32'h0000000C, 32'h22222222, 4'b1111);
    axi_read (32'h00000008);  // expect 0x11111111
    axi_read (32'h0000000C);  // expect 0x22222222

    $display("--------------------------------------------");
    $display("TEST 4: Backpressure on BREADY");
    $display("--------------------------------------------");
    @(negedge ACLK_W_tb);
    AWADDR_W_tb  = 32'h00000010;
    AWVALID_W_tb = 1'b1;
    WDATA_W_tb   = 32'hCAFEBABE;
    WSTRB_W_tb   = 4'b1111;
    WVALID_W_tb  = 1'b1;
    BREADY_W_tb  = 1'b0;   // not ready for response yet

    @(posedge ACLK_W_tb);
    while (!AWREADY_W_tb) @(posedge ACLK_W_tb);
    while (!WREADY_W_tb)  @(posedge ACLK_W_tb);
    @(negedge ACLK_W_tb);
    AWVALID_W_tb = 1'b0;
    WVALID_W_tb  = 1'b0;

    @(posedge ACLK_W_tb);
    while (!BVALID_W_tb) @(posedge ACLK_W_tb);

    repeat(3) @(posedge ACLK_W_tb);  // hold BREADY low for 3 extra cycles
    $display("BACKPRESSURE: BVALID after 3 stall cycles = %b (expect 1)", BVALID_W_tb);

    @(negedge ACLK_W_tb);
    BREADY_W_tb = 1'b1;
    @(posedge ACLK_W_tb);
    latched_bresp = BRESP_W_tb;
    @(negedge ACLK_W_tb);
    BREADY_W_tb = 1'b0;
    repeat(2) @(posedge ACLK_W_tb);
    $display("BACKPRESSURE: BRESP=%02b (expect 00)", latched_bresp);

    $display("--------------------------------------------");
    $display("TEST 5: Out-of-range address (expect SLVERR)");
    $display("--------------------------------------------");
    axi_write(32'hFFFFFFFF, 32'h12345678, 4'b1111);
    axi_read (32'hFFFFFFFF);  // expect RRESP=SLVERR

    $display("--------------------------------------------");
    $display("ALL TESTS DONE");
    $display("--------------------------------------------");
    $finish;
end

endmodule