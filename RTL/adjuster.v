`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.11.2026 14:16:48
// Design Name: 
// Module Name: adjuster
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module adjuster(
    input special_flag, clk, rst,
    input same_sign, sign_result,
    input [15:0] special_case,
    input [7:0] exp_large,
    input [11:0] sig_result,
    output reg special_flag_out,
    output reg same_sign_out, sign_result_out,
    output reg [15:0] special_case_out,
    output reg [7:0] exp_result_out,
    output reg [11:0] sig_result_out
    );
    
    integer i;
    reg [11:0] sig_result_t;
    reg [7:0] exp_result;
    reg sticky_temp_t;
    reg [15:0] special_case_t;
    reg special_flag_t;
    always@(*) begin
        sig_result_t = sig_result;
        exp_result = exp_large;
        sticky_temp_t = 1'b0;
        special_case_t = special_case;
        special_flag_t = special_flag;
        if(!special_flag) begin
        if(same_sign) begin
            if (sig_result_t[11]) begin

                sticky_temp_t = sig_result_t[0] | sig_result[1];

                sig_result_t = sig_result_t >> 1;
                sig_result_t[0] = sticky_temp_t;

                exp_result = exp_large + 1'b1;
            end
       end
       else begin
           if (sig_result_t[10:0] == 0) begin
                special_case_t = 16'd0;
                special_flag_t = 1'b1;
            end
            else begin

                for (i=0; i<8; i=i+1) begin
                    if ((sig_result_t[10] == 0) &&
                        (exp_result > 8'h01)) begin

                        sig_result_t = sig_result_t << 1;
                        exp_result = exp_result - 1'b1;
                    end
                end

            end
        end
        end
    end
    
    always@(posedge clk or posedge rst) begin
         if(rst) begin
            special_flag_out <= 1'b0;
            same_sign_out <= 1'b0;
            sign_result_out <= 1'b0;
            special_case_out <= 16'd0;
            exp_result_out <= 8'd0;
            sig_result_out <= 12'd0;
        end
        else begin
            special_flag_out <= special_flag_t;
            same_sign_out <= same_sign;
            sign_result_out <= sign_result;
            special_case_out <= special_case_t;
            exp_result_out <= exp_result;
            sig_result_out <= sig_result_t;
        end 
    end
    
endmodule