`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.11.2026 13:39:06
// Design Name: 
// Module Name: operator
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


module operator(
    input special_flag, clk, rst,
    input same_sign, sign_result,
    input [15:0] special_case,
    input [7:0] exp_large,
    input [10:0] sig_large,sig_small,
    output reg special_flag_out,
    output reg same_sign_out, sign_result_out,
    output reg [15:0] special_case_out,
    output reg [7:0] exp_large_out,
    output reg [11:0] sig_result_out
    );
    
    reg [11:0] sig_result;
    always@(*) begin
        sig_result = 12'd0;
        if(same_sign) begin
            sig_result = {1'b0,sig_large}
                       + {1'b0,sig_small};
        end
        else begin
            sig_result = {1'b0,sig_large}- {1'b0,sig_small};
        end
    end
    
    always@(posedge clk or posedge rst) begin
        if(rst) begin
            special_flag_out <= 1'b0;
            same_sign_out <= 1'b0;
            sign_result_out <= 1'b0;
            special_case_out <= 16'd0;
            exp_large_out <= 8'd0;
            sig_result_out <= 12'd0;
        end
        else begin
            special_flag_out <= special_flag;
            same_sign_out <= same_sign;
            sign_result_out <= sign_result;
            special_case_out <= special_case;
            exp_large_out <= exp_large;
            sig_result_out <= sig_result; 
        end
    end
        
endmodule