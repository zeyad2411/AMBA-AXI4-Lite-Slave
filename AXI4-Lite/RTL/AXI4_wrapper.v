`timescale 1ns / 1ps
module AXI4_wrapper(
    input                       ACLK_W          ,
    input                       ARESETN_W       ,
    // READ-ADDR channel
    input  [31:0]               ARADDR_W        ,
    input  [3:0]                ARCACHE_W       ,
    input  [2:0]                ARPROT_W        ,
    input                       ARVALID_W       ,
    input                       RREADY_W        ,
    // WRITE-ADDR channel
    input  [31:0]               AWADDR_W        ,
    input  [3:0]                AWCACHE_W       ,
    input  [2:0]                AWPROT_W        ,
    input                       AWVALID_W       ,
    // WRITE-DATA channel
    input  [31:0]               WDATA_W         ,
    input                       WVALID_W        ,
    input  [3:0]                WSTRB_W         ,
    // WRITE-RESPONSE channel
    input                       BREADY_W        ,
    // READ outputs to master
    output                      ARREADY_W       ,
    output                      RVALID_W        ,
    output [1:0]                RRESP_W         ,
    output [31:0]               RDATA_W         ,
    // WRITE outputs to master
    output                      AWREADY_W       ,
    output                      WREADY_W        ,
    output [1:0]                BRESP_W         ,
    output                      BVALID_W        
);

    // ----------------------------------------------------------
    // Internal wires — read FSM <-> reg_file
    // ----------------------------------------------------------
    wire [31:0]     araddr_to_rf    ;   // read FSM captured address → reg_file read port
    wire            ready_to_read   ;   // read FSM → reg_file: "perform the read now"
    wire [31:0]     rdata_from_rf   ;   // reg_file read data → read FSM
    wire [1:0]      rresp_from_rf   ;   // reg_file read response → read FSM

    // ----------------------------------------------------------
    // Internal wires — write FSM <-> reg_file
    // ----------------------------------------------------------
    wire [31:0]     awaddr_to_rf    ;   // write FSM captured address → reg_file write port
    wire [31:0]     wdata_to_rf     ;   // write FSM captured data   → reg_file write port
    wire [3:0]      wstrb_to_rf     ;   // write FSM captured strobe → reg_file write port
    wire            ready_to_write  ;   // write FSM → reg_file: "perform the write now"
    wire [1:0]      bresp_from_rf   ;   // reg_file write response → write FSM

    // ----------------------------------------------------------
    // Read FSM instance
    // ----------------------------------------------------------
    AXI4_read_fsm read_fsm_inst (
        .ACLK               ( ACLK_W        ),
        .ARESETN            ( ARESETN_W     ),
        // from master
        .ARADDR             ( ARADDR_W      ),
        .ARCACHE            ( ARCACHE_W     ),
        .ARPROT             ( ARPROT_W      ),
        .ARVALID            ( ARVALID_W     ),
        .RREADY             ( RREADY_W      ),
        // from reg_file
        .Data_from_slave    ( rdata_from_rf ),
        .RRESP_from_slave   ( rresp_from_rf ),
        // to master
        .ARREADY            ( ARREADY_W     ),
        .RVALID             ( RVALID_W      ),
        .RRESP              ( RRESP_W       ),
        .RDATA              ( RDATA_W       ),
        // to reg_file
        .ARADDR_to_slave    ( araddr_to_rf  ),
        .ready_to_read      ( ready_to_read )
    );

    // ----------------------------------------------------------
    // Write FSM instance
    // ----------------------------------------------------------
    AXI4_write_fsm write_fsm_inst (
        .ACLK               ( ACLK_W        ),
        .ARESETN            ( ARESETN_W     ),
        // from master
        .AWADDR             ( AWADDR_W      ),
        .AWCACHE            ( AWCACHE_W     ),
        .AWPROT             ( AWPROT_W      ),
        .AWVALID            ( AWVALID_W     ),
        .WDATA              ( WDATA_W       ),
        .WVALID             ( WVALID_W      ),
        .WSTRB              ( WSTRB_W       ),
        .BREADY             ( BREADY_W      ),
        // from reg_file
        .BRESP_from_slave   ( bresp_from_rf ),
        // to reg_file
        .AWADDR_to_slave    ( awaddr_to_rf  ),
        .WDATA_to_slave     ( wdata_to_rf   ),
        .WSTRB_to_slave     ( wstrb_to_rf   ),
        .ready_to_write     ( ready_to_write),
        // to master
        .AWREADY            ( AWREADY_W     ),
        .WREADY             ( WREADY_W      ),
        .BRESP              ( BRESP_W       ),
        .BVALID             ( BVALID_W      )
    );

    // ----------------------------------------------------------
    // Register file instance
    // ----------------------------------------------------------
    reg_file reg_file_inst (
        .ACLK               ( ACLK_W        ),
        .ARESETN            ( ARESETN_W     ),
        // read port
        .ARADDR             ( araddr_to_rf  ),
        .ready_to_read      ( ready_to_read ),
        .RDATA              ( rdata_from_rf ),
        .RRESP              ( rresp_from_rf ),
        // write port
        .AWADDR             ( awaddr_to_rf  ),
        .WDATA              ( wdata_to_rf   ),
        .WSTRB              ( wstrb_to_rf   ),
        .ready_to_write     ( ready_to_write),
        .BRESP              ( bresp_from_rf )
    );

endmodule