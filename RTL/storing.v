`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.11.2026 17:46:13
// Design Name: 
// Module Name: storing_numbers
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


module storing(
    input rst,btnA, btnB,clk,btnop,
    input [15:0] sw,
    output reg [15:0] a,b,
    output reg op
);

reg btn_op_prev, btnA_prev, btnB_prev;
wire btn_op_press=(!btn_op_prev) && btnop;
wire btnA_press=(!btnA_prev) && btnA;
wire btnB_press=(!btnB_prev) && btnB;

always@(posedge clk or posedge rst)
begin
    if(rst)
        begin
            btn_op_prev<=0;
            btnA_prev<=0;
            btnB_prev<=0;
        end
    else
        begin
            btn_op_prev<=btnop;
            btnA_prev<=btnA;
            btnB_prev<=btnB;
        end
end

//State-memory logic
always@(posedge clk or posedge rst)
begin
    if(rst)
        begin
            op<=0;
            a<=0;
            b<=0;
        end
    else
        begin
            if(btn_op_press)
                op<=~op;
            if(btnA_press)
                a<=sw;
            if(btnB_press)
                b<=sw;
        end

end


endmodule