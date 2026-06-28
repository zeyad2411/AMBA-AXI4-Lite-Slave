`timescale 1ns / 1ps
module AXI4_write_fsm(
    input                       ACLK            ,
    input                       ARESETN         ,
    // input Write-ADDR channel
    input  [31:0]                AWADDR         ,
    input  [3:0]                 AWCACHE        ,
    input  [2:0]                 AWPROT         ,
    input                        AWVALID        ,
    // input Write-Data channel
    input [31:0]                 WDATA          ,
    input                        WVALID         ,
    input [3:0]                  WSTRB          , 
    // input Write-Responce channel
    input                        BREADY         ,
    // inputs from the slave 
    input [1:0]             BRESP_from_slave    ,
    // regs to capture the address and the data 
    output reg [31:0]            AWADDR_to_slave,
    output reg [31:0]            WDATA_to_slave ,
    output reg [3:0]             WSTRB_to_slave ,
    // output of the Write-address channel
    output reg                   AWREADY        ,
   // output of the Write-Data channel
    output reg                   WREADY         ,
    // output of the Write-responce channel
    output reg [1:0]             BRESP          ,
    output reg                   BVALID         ,
    output reg                   ready_to_write
);
    reg [1:0] cs, ns;

    localparam IDLE         = 2'b00;
    localparam wait_data    = 2'b01;
    localparam wait_address = 2'b10;
    localparam Respond      = 2'b11;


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
            IDLE: begin
            if (AWVALID && WVALID) begin
            ns = Respond;  
            end
            else if (AWVALID && !WVALID) begin
            ns = wait_data;
            end
            else if (!AWVALID && WVALID) begin
            ns = wait_address;  
            end
            else begin
            ns = IDLE;
            end
            end

            wait_data: begin
            if (WVALID == 1) begin
                ns = Respond;
            end
            end

            wait_address: begin
            if (AWVALID == 1) begin
            ns = Respond;
            end
            end

            Respond: begin // here the slave responds to the master
            if (BREADY) begin
            ns = IDLE;
            end
            end
            default:
                ns = IDLE;
        endcase
    end                                       

    // capture the address once, right when the handshake begins
    always @(posedge ACLK or negedge ARESETN) begin
        if (!ARESETN)
            AWADDR_to_slave <= 32'b0;
        else if (cs == IDLE && AWVALID)
            AWADDR_to_slave <= AWADDR;
    end
    // capture the write strobe and passing it to the reg_file
    always @(posedge ACLK or negedge ARESETN) begin
    if (!ARESETN)
        WSTRB_to_slave <= 4'b0;
    else if (cs == IDLE && WVALID)
        WSTRB_to_slave <= WSTRB;
    end
    // capture the Data once, right when the handshake begins
    always @(posedge ACLK or negedge ARESETN) begin
        if (!ARESETN)
            WDATA_to_slave <= 32'b0;
        else if (cs == IDLE && WVALID)
            WDATA_to_slave <= WDATA;
    end

// output-logic
always @(*) begin
        AWREADY        = 1'b0;
        WREADY         = 1'b0;
        BRESP          = 2'b00;  
        BVALID         = 1'b0;
        ready_to_write = 1'b0;

    if (((cs == IDLE) || (cs == wait_data)) && (AWVALID == 1) ) begin
        AWREADY = 1'b1;
    end

    if (((cs == IDLE) || (cs == wait_address)) && (WVALID == 1) ) begin
        WREADY = 1'b1;
    end

    if (cs == Respond) begin
        ready_to_write = 1'b1;
        BVALID = 1'b1;
        BRESP = BRESP_from_slave;
    end
    end
                                  
endmodule