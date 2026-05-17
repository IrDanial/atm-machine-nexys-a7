`timescale 1ns / 1ps

module mealy_fsm (
    input clk,
    input rst,
    input en,
    input w,
    output z,
    output [1:0] q
);
    reg q2, q1;
    wire q2_next, q1_next;

    assign q2_next = (q1 & ~w) | (q2 & ~q1 & w);
    assign q1_next = w;
    
    assign z = q2 & q1 & w;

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