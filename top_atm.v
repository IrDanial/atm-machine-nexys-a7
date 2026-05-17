`timescale 1ns / 1ps

module top_atm (
    input clk,           
    input rst,           
    input btn_step,      
    
    input sw_w,          
    input sw_w1,         
    input sw_w0,         
    
    output led_mealy_z,  
    output led_moore_z,  
    output [1:0] led_mealy_q, 
    output [1:0] led_moore_q, 
    output led_mealy_idle,
    output led_moore_idle,
    
    output reg [7:0] led_money, 
    
    output reg [6:0] seg, 
    output reg [7:0] an   
);

    wire step_pulse;
    wire moore_z_wire;
    wire moore_en; 
    
    reg reg_w1, reg_w0;
    
    reg pin_unlocked;
    
    always @(posedge clk) begin
        if (rst) begin
            pin_unlocked <= 1'b0;
        end else if (led_moore_q == 2'b00) begin
            pin_unlocked <= 1'b0;
        end else if (led_mealy_z == 1'b1) begin
            pin_unlocked <= 1'b1;
        end
    end

    assign moore_en = step_pulse & ((led_moore_q != 2'b01) | pin_unlocked);

    debounce db_inst (.clk(clk), .btn(btn_step), .pulse(step_pulse));
    
    mealy_fsm mealy_inst (.clk(clk), .rst(rst), .en(step_pulse), .w(sw_w), .z(led_mealy_z), .q(led_mealy_q));
    
    moore_fsm moore_inst (.clk(clk), .rst(rst), .en(moore_en), .w1(sw_w1), .w0(sw_w0), .z(moore_z_wire), .q(led_moore_q));
    
    assign led_moore_z = moore_z_wire;
    assign led_mealy_idle = (~led_mealy_q[1] & ~led_mealy_q[0]);
    assign led_moore_idle = (~led_moore_q[1] & ~led_moore_q[0]);

    always @(posedge clk) begin
        if (rst) begin
            reg_w1 <= 1'b0;
            reg_w0 <= 1'b0;
        end else if (led_moore_q == 2'b10 && step_pulse && (sw_w1 | sw_w0)) begin
            reg_w1 <= sw_w1;
            reg_w0 <= sw_w0;
        end
    end

    reg [25:0] delay_cnt;
    always @(posedge clk) begin
        if (rst) begin
            led_money <= 8'b0;
            delay_cnt <= 0;
        end else if (moore_z_wire == 1'b1) begin
            delay_cnt <= delay_cnt + 1;
            if (delay_cnt == 26'd50_000_000) begin 
                delay_cnt <= 0;
                if (led_money == 8'b0) led_money <= 8'b00000001;
                else led_money <= {led_money[6:0], 1'b1}; 
            end
        end else begin
            led_money <= 8'b0;
            delay_cnt <= 0;
        end
    end

    reg [19:0] refresh_counter;
    wire [2:0] digit_select;
    
    always @(posedge clk) begin
        if (rst) refresh_counter <= 0;
        else refresh_counter <= refresh_counter + 1;
    end
    
    assign digit_select = refresh_counter[19:17];

    reg [3:0] char_to_display;
    reg is_custom_char;
    reg [6:0] custom_seg;

    always @(*) begin
        an = 8'b11111111;
        is_custom_char = 1'b0;
        char_to_display = 4'b0;
        custom_seg = 7'b1111111;

        case (digit_select)
            3'd7: begin an = 8'b01111111; is_custom_char = 1'b1; custom_seg = 7'b0001100; end // 'P'
            3'd6: begin an = 8'b10111111; char_to_display = {2'b00, led_mealy_q}; end 
            3'd5: begin an = 8'b11011111; is_custom_char = 1'b1; custom_seg = 7'b0001000; end // 'A'
            3'd4: begin an = 8'b11101111; char_to_display = {2'b00, led_moore_q}; end 
            
            3'd3: begin
                an = 8'b11110111;
                if (led_moore_q == 2'b11) begin
                    is_custom_char = 1'b1; 
                    custom_seg = 7'b1111111;
                end else char_to_display = {3'b000, sw_w};
            end
            
            3'd2: begin 
                an = 8'b11111011;
                if (led_moore_q == 2'b11) begin
                    if ({reg_w1, reg_w0} == 2'b01) begin
                        is_custom_char = 1'b1; 
                        custom_seg = 7'b1111111;
                    end else if ({reg_w1, reg_w0} == 2'b10) char_to_display = 4'd1;
                    else if ({reg_w1, reg_w0} == 2'b11) char_to_display = 4'd2;
                end else begin 
                    is_custom_char = 1'b1; custom_seg = 7'b0111111;
                end 
            end
            
            3'd1: begin 
                an = 8'b11111101;
                if (led_moore_q == 2'b11) begin
                    if ({reg_w1, reg_w0} == 2'b01) char_to_display = 4'd5;
                    else char_to_display = 4'd0;
                end else char_to_display = {3'b000, sw_w1}; 
            end
            
            3'd0: begin 
                an = 8'b11111110;
                if (led_moore_q == 2'b11) char_to_display = 4'd0;
                else char_to_display = {3'b000, sw_w0}; 
            end
        endcase
    end

    always @(*) begin
        if (is_custom_char) seg = custom_seg;
        else begin
            case (char_to_display)
                4'd0: seg = 7'b1000000;
                4'd1: seg = 7'b1111001;
                4'd2: seg = 7'b0100100;
                4'd3: seg = 7'b0110000;
                4'd4: seg = 7'b0011001;
                4'd5: seg = 7'b0100010;
                4'd6: seg = 7'b0000010;
                4'd7: seg = 7'b1111000;
                4'd8: seg = 7'b0000000;
                4'd9: seg = 7'b0010000;
                default: seg = 7'b1111111;
            endcase
        end
    end

endmodule