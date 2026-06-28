`timescale 1ns / 1ps
module AXI4_read_fsm(
    input                       ACLK            ,
    input                       ARESETN         ,
    // READ-ADDR channel
    input  [31:0]                ARADDR         ,
    input  [3:0]                 ARCACHE        ,
    input  [2:0]                 ARPROT         ,
    input                        ARVALID        ,
    input                        RREADY         ,
    // input from the reg-file
    input [31:0]                Data_from_slave ,
    input [1:0]                RRESP_from_slave ,
    // output to master
    output reg                   ARREADY        ,
    output reg                   RVALID         ,
    output reg [1:0]             RRESP          ,
    output reg [31:0]            RDATA          ,
    // output to slave (internal signals)
    output reg [31:0]            ARADDR_to_slave,
    output reg                   ready_to_read  
);

    reg [1:0] cs, ns;

    localparam IDLE      = 2'b00;
    localparam pre_ready = 2'b01;
    localparam to_slave  = 2'b10;

    // state register
    always @(posedge ACLK or negedge ARESETN) begin
        if (!ARESETN)
            cs <= IDLE;
        else
            cs <= ns;
    end

    // next-state logic
    always @(*) begin
        ns = cs; // default: stay put
        case (cs)
            IDLE:
                if (ARVALID)
                    ns = pre_ready;

            pre_ready:
                ns = to_slave;      // ARREADY is asserted this cycle; handshake is done next edge

            to_slave:
                if (RREADY)
                    ns = IDLE;

            default:
                ns = IDLE;
        endcase
    end                                       

    // capture the address once, right when the handshake begins
    always @(posedge ACLK or negedge ARESETN) begin
        if (!ARESETN)
            ARADDR_to_slave <= 32'b0;
        else if (cs == IDLE && ARVALID)
            ARADDR_to_slave <= ARADDR;
    end

// output-logic
always @(*) begin
        ARREADY = 1'b0;
        RVALID  = 1'b0;
        RRESP   = 2'b00;
        RDATA   = 32'b0;
        ready_to_read = 1'b0;

        case (cs)
            pre_ready: begin
                ARREADY = 1'b1;          // single-cycle pulse: the AR handshake happens here
            end
            to_slave: begin
                RVALID  = 1'b1;
                RDATA   = Data_from_slave;
                ready_to_read = 1'b1;
                RRESP = RRESP_from_slave;
            end
            default: ; // IDLE: everything stays at the defaults above
        endcase
    end                                        


endmodule