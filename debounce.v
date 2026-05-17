`timescale 1ns / 1ps

module debounce (
    input clk,
    input btn,
    output reg pulse 
);
    reg [19:0] counter;
    reg btn_state, btn_sync_0, btn_sync_1;

    always @(posedge clk) begin
        btn_sync_0 <= btn;
        btn_sync_1 <= btn_sync_0;
    end

    always @(posedge clk) begin
        if (btn_state != btn_sync_1) begin
            counter <= counter + 1;
            if (counter == 20'hFFFFF) begin
                btn_state <= btn_sync_1;
                if (btn_sync_1 == 1'b1) 
                    pulse <= 1'b1;
            end else begin
                pulse <= 1'b0;
            end
        end else begin
            counter <= 0;
            pulse <= 1'b0;
        end
    end
endmodule