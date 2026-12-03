`timescale 1ns / 1ps

module tb_top;

    // Inputs
    reg clk;
    reg rst;
    reg btnA;
    reg btnB;
    reg btnop;
    reg btn_mode;
    reg [15:0] sw;

    // Outputs
    wire [15:0] led;
    wire [0:6] seg;
    wire dp;
    wire [3:0] an;


    top #(
        .clk_freq(1000),
        .counter1(100),
        .seven_segment_counter(250)
    ) uut (
        .clk(clk),
        .rst(rst),
        .btnA(btnA),
        .btnB(btnB),
        .btnop(btnop),
        .btn_mode(btn_mode),
        .sw(sw),
        .led(led),
        .seg(seg),
        .dp(dp),
        .an(an)
    );

    // 100 MHz System Clock (10 ns period)
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Stimulus Sequence
    initial begin
        // 1. Initialize & Assert Reset
        rst      = 1'b1;
        btnA     = 1'b0;
        btnB     = 1'b0;
        btnop    = 1'b0;
        btn_mode = 1'b0;
        sw       = 16'h0000;

        #50;
        rst = 1'b0; // Release reset
        #50;

        // 2. Store Operand A 
        sw = 16'h3F80;
        btnA = 1'b1;
        #150;        // Hold > 100 ns to pass debouncer
        btnA = 1'b0;
        #150;

        // Store operand B
        sw = 16'hBF60;
        btnB = 1'b1;
        #150;
        btnB = 1'b0;
        #200;        // Wait for 4-stage pipeline to settle on LEDs

        // 4. Toggle Operation to Subtraction (op = 1)
        
        btnop = 1'b1;
        #150;
        btnop = 1'b0;
        #200;

        // 5. Cycle Display Mode (btn_mode)
        btn_mode = 1'b1; #150; btn_mode = 1'b0; #150; // view_state = 1 (Result HEX)
        btn_mode = 1'b1; #150; btn_mode = 1'b0; #150; // view_state = 2 (Operand A on LEDs)
        btn_mode = 1'b1; #150; btn_mode = 1'b0; #150; // view_state = 3 (Operand B on LEDs)
        btn_mode = 1'b1; #150; btn_mode = 1'b0; #150; // view_state = 4 (Add/Sub on 7-seg)

        #200;
        $stop; // Pauses Vivado waveform viewer at the end of simulation
    end

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0,tb_top);
        end

endmodule