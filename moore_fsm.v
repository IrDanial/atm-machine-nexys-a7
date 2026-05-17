`timescale 1ns / 1ps

module moore_fsm (
    input clk,
    input rst,
    input en,
    input w1, w0,
    output z,
    output [1:0] q
);
    reg q2, q1;
    wire q2_next, q1_next;

    assign q2_next = (~q2 & q1 & ~w1 & w0) | (q2 & ~q1 & w0) | (q2 & ~q1 & w1);
    
    assign q1_next = (~q1 & ~w1 & w0) | (~q2 & q1 & ~w0) | 
                     (~q2 & q1 & w1) | (q2 & ~q1 & w0) | (q2 & ~q1 & w1);

    assign z = q2 & q1;

    always @(posedge clk) begin
        if (rst) begin
            q2 <= 1'b0;
            q1 <= 1'b0;
        end else if (en) begin
            q2 <= q2_next;
            q1 <= q1_next;
        end
    end

    assign q = {q2, q1};

endmodule