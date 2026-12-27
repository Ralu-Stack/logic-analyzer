module uart_tx #(parameter DIV = 434)(
    input logic clk,
    input logic rst,
    input logic start,  // send this byte
    input logic [7:0] data, // said byte
    output logic tx,    // the wire
    output logic busy   // sending right now
);

    enum int unsigned {IDLE = 0, START = 1, DATA = 2, STOP = 3} cs, ns;

    logic tick;
    logic [2:0] bitnum; // bit 0 - 7 of the byte we are on
    logic [7:0] saved;  // our copy of the byte

    // heartbeat, held at 0 while idle
    rate_div #(.DIV(DIV)) timer (.clk(clk), .rst(rst || cs == IDLE), .tick(tick));

    // outputs
    always_comb begin
        busy = (cs != IDLE);
        case(cs)
            START:  tx = 0;
            DATA:   tx = saved[bitnum];
            default: tx = 1;    // IDLE and STOP
        endcase
    end

    // ns
    always_comb begin
        ns = cs;
        case(cs)
            IDLE:   if(start) ns = START;
            START:  if(tick) ns = DATA;
            DATA:   if(tick && bitnum == 3'b111) ns = STOP;
            STOP:   if(tick) ns = IDLE;
            default: ns = IDLE;
        endcase
    end

    always_ff @(posedge clk) begin
        if(rst) cs <= IDLE;
        else    cs <= ns;
    end

    always_ff @(posedge clk) begin
        if(cs == IDLE && start) saved <= data;
    end

    always_ff @(posedge clk) begin
        if(cs != DATA) bitnum <= 0;
        else if(tick) bitnum <= bitnum + 1;
    end

endmodule