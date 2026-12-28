module logic_analyzer #(parameter SAMPLE_DIV = 50, parameter BAUD_DIV = 434)(
    input logic clk,
    input logic rst,
    input logic start,
    input logic [7:0] wires,    // wires we're recording
    output logic tx,            // UART wire to the computer
    output logic done           // capture done
);

    logic tick, fire, we, send, busy;
    logic [11:0] waddr, raddr;
    logic [7:0] rdata;

    rate_div #(.DIV(SAMPLE_DIV)) sampler (.clk(clk), .rst(rst), .tick(tick));

    trigger trig (.clk(clk), .rst(rst), .tick(tick), .sig(wires[0]), .fire(fire));

    capture_ctrl ctrl (.clk(clk), .rst(rst), .start(start), .tick(tick), .fire(fire),
        .we(we), .waddr(waddr), .done(done));

    capture_ram ram (.clk(clk), .we(we), .waddr(waddr), .wdata(wires),
        .raddr(raddr), .rdata(rdata));

    read rd (.clk(clk), .rst(rst), .go(done), .busy(busy), .raddr(raddr), .send(send));

    uart_tx #(.DIV(BAUD_DIV)) sender(.clk(clk), .rst(rst), .start(send), .data(rdata),
        .tx(tx), .busy(busy));

endmodule