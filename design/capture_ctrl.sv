module capture_ctrl(
    input logic clk,
    input logic rst,
    input logic start,  // get ready
    input logic tick,   // heartbeat
    input logic fire,   // trigger
    output logic we,    // tells mem to save
    output logic [11:0] waddr,  // which box
    output logic done
);

    enum int unsigned {IDLE = 0, ARMED = 1, CAPTURING = 2, DONE = 3} cs, ns;

    always_comb begin
        we = ((cs == CAPTURING) && tick) || (cs == ARMED && fire);
        done = (cs == DONE);
    end

    always_comb begin
        ns = cs;
        case(cs)
        IDLE:   if(start) ns = ARMED;
        ARMED:  if (fire) ns = CAPTURING;
        CAPTURING:  if (tick && waddr == 4095) ns = DONE;
        DONE:   if(start) ns = ARMED;
        default: ns = IDLE;
        endcase
    end

    always_ff @(posedge clk) begin
        if(rst) cs <= IDLE;
        else    cs <= ns;
    end

    // box counter
    always_ff @(posedge clk) begin
        if(rst || (cs == ARMED && !fire)) waddr <= 0;
        else if (we) waddr <= waddr + 1;
    end
    
endmodule