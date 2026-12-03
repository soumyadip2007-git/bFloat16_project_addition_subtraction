`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.11.2026 14:41:17
// Design Name: 
// Module Name: rounder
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


module rounder(
    input special_flag, clk, rst,
    input same_sign, sign_result,
    input [15:0] special_case,
    input [7:0] exp_result,
    input [11:0] sig_result,
    output reg [15:0] out
    );
    reg [15:0] result;
    reg round_up;
    reg [8:0] sig_rounded;
    reg [7:0] exp_result_t;
    always@(*) begin
        result = 16'd0;
        round_up = 1'b0;
        sig_rounded = 9'd0;
        exp_result_t = exp_result;
        if(special_flag == 1) begin
            result = special_case;
        end
        else if (sig_result[10:0] == 0) begin
            result = 16'd0;
        end
        else begin
            round_up = 1'b0;

            case ({sig_result[2],
                   sig_result[1],
                   sig_result[0],
                   sig_result[3]})

                // G = 0: less than halfway
                4'b0000, 4'b0001,
                4'b0010, 4'b0011,
                4'b0100, 4'b0101,
                4'b0110, 4'b0111:
                    round_up = 1'b0;

                // Exact tie: retained LSB is even
                4'b1000:
                    round_up = 1'b0;

                // Exact tie: retained LSB is odd
                4'b1001:
                    round_up = 1'b1;

                // Greater than halfway
                4'b1010, 4'b1011,
                4'b1100, 4'b1101,
                4'b1110, 4'b1111:
                    round_up = 1'b1;

                default:
                    round_up = 1'b0;

            endcase

            // Retain 8 significant bits and round
            sig_rounded =
                {1'b0,sig_result[10:3]} + round_up;

            // Rounding carry
            if (sig_rounded[8]) begin
                sig_rounded = sig_rounded >> 1;
                exp_result_t = exp_result_t + 1'b1;
            end

            // Overflow to infinity
            if (exp_result_t >= 8'hFF) begin
                result = {sign_result,8'hFF,7'h00};
            end

            // Subnormal result
            else if ((exp_result_t == 8'h01) &&
                     (sig_rounded[7] == 0)) begin
                result = {sign_result,8'h00,
                       sig_rounded[6:0]};
            end

            // Normal result
            else begin
                result = {sign_result,exp_result_t,
                       sig_rounded[6:0]};
            end

        end
    end
    
    always@(posedge clk or posedge rst)
        if(rst)
            out <= 16'b0;
        else
            out <= result;
endmodule