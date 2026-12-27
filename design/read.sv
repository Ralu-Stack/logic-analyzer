module read(
    input logic clk,
    input logic rst,
    input logic go, // capture is done
    input logic busy,   // UART sending
    output logic [11:0] raddr,  // which box to read
    output logic send   // tell UART to send
);

enum int unsigned {IDLE = 0, READ = 1, SEND = 2, WAIT = 3, FINISHED = 4} cs, ns;

// outputs
always_comb begin
    send = (cs == SEND);
end

always_comb begin
    ns = cs;
    case(cs)
    IDLE:   if(go) ns = READ;
    READ:   ns = SEND;
    SEND:   ns = WAIT;
    WAIT:   if(!busy) begin
                if(raddr == 4095) ns = FINISHED;
                else ns = READ;
            end
    FINISHED: if(~go) ns = IDLE;
    default: ns = IDLE;
    endcase
end

always_ff @(posedge clk) begin
    if(rst) cs <= IDLE;
    else    cs <= ns;
end

always_ff @(posedge clk) begin
    if(rst || cs == IDLE) raddr <= 0;
    else if(cs == WAIT && !busy) raddr <= raddr + 1;
end

endmodule