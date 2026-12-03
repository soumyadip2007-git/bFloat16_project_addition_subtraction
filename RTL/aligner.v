module aligner(
    input [15:0] a, b,
    input op,
    input clk,rst,
    output reg special_flag_out,
    output reg same_sign_out, sign_result_out,
    output reg [15:0] special_case_out,
    output reg [7:0] exp_large_out,
    output reg [10:0] sig_large_out,sig_small_out
);

    integer j;
    reg sign_a, sign_b_eff, same_sign, sign_result;
    reg [15:0] out;
    reg [7:0] exp_large,exp_diff;
    reg [10:0] sig_large,sig_small;
    reg [7:0] exp_a,exp_b;
    reg sticky_temp, special_flag;
    reg [7:0] sig_a,sig_b;
    reg [10:0] sig_a_ext,sig_b_ext;
    reg [10:0] sig_small_raw;
    reg a_is_zero,
    b_is_zero,
    a_is_inf,
    b_is_inf,
    a_is_nan,
    b_is_nan;
    
    always@(*) begin
        out = 16'd0;
        sticky_temp = 1'b0;
        exp_a = a[14:7];
        exp_b = b[14:7];
        special_flag = 1'b0;
        sig_a = 8'd0;
        sig_b = 8'd0;

        sig_a_ext = 11'd0;
        sig_b_ext = 11'd0;

        exp_large = 8'd0;
        exp_diff = 8'd0;

        sig_large = 11'd0;
        sig_small = 11'd0;
        sig_small_raw = 11'd0;
        
        sign_a = a[15];
        sign_b_eff = b[15] ^ op;
        same_sign = (sign_a == sign_b_eff);
    sign_result = 1'b0;
        
    a_is_zero = (a[14:0] == 0);
    b_is_zero = (b[14:0] == 0);

    a_is_inf = (a[14:7] == 8'hFF) &&
               (a[6:0] == 0);

    b_is_inf = (b[14:7] == 8'hFF) &&
               (b[6:0] == 0);

    a_is_nan = (a[14:7] == 8'hFF) &&
               (a[6:0] != 0);

    b_is_nan = (b[14:7] == 8'hFF) &&
               (b[6:0] != 0);

    // Add implicit leading bit
    if (exp_a == 0)
        sig_a = {1'b0,a[6:0]};
    else
        sig_a = {1'b1,a[6:0]};

    if (exp_b == 0)
        sig_b = {1'b0,b[6:0]};
    else
        sig_b = {1'b1,b[6:0]};

    // Treat subnormal exponent as 1
    if (exp_a == 0)
        exp_a = 8'h01;

    if (exp_b == 0)
        exp_b = 8'h01;

    // Append three GRS bits
    sig_a_ext = {sig_a,3'b000};
    sig_b_ext = {sig_b,3'b000};

    // Special cases
    if (a_is_nan || b_is_nan) begin 
        out = 16'h7FC0;
        special_flag = 1'b1;
    end

    else if (a_is_inf && b_is_inf) begin
        special_flag = 1'b1;
        if (same_sign)
            out = {sign_a,8'hFF,7'h00};
        else
            out = 16'h7FC0;
    end

    else if (a_is_inf) begin
        special_flag = 1'b1; 
        out = a;
    end

    else if (b_is_inf) begin
    special_flag = 1'b1;
        out = {sign_b_eff,8'hFF,7'h00};
    end

    else if (a_is_zero && b_is_zero) begin
    special_flag = 1'b1; 
        out = {sign_a & sign_b_eff,15'h0000};
    end

    else if (b_is_zero) begin
    special_flag = 1'b1;
        out = a;
    end

    else if (a_is_zero) begin
    special_flag = 1'b1;
        out = {sign_b_eff,b[14:0]};
    end
    
    else begin

        // Select operand with larger magnitude
        if ((exp_a > exp_b) ||
            ((exp_a == exp_b) && (sig_a >= sig_b))) begin

            exp_large = exp_a;
            exp_diff = exp_a - exp_b;

            sig_large = sig_a_ext;
            sig_small_raw = sig_b_ext;

            sign_result = sign_a;
        end

        else begin

            exp_large = exp_b;
            exp_diff = exp_b - exp_a;

            sig_large = sig_b_ext;
            sig_small_raw = sig_a_ext;

            sign_result = sign_b_eff;
        end

        // Align smaller significand
        sig_small = sig_small_raw >> exp_diff;

        // Collect discarded bits
        sticky_temp = 1'b0;

        for (j=0; j<11; j=j+1) begin
            if (j < exp_diff)
                sticky_temp =
                    sticky_temp | sig_small_raw[j];
        end

        // Shift right with jamming
        sig_small[0] = sig_small[0] | sticky_temp;
    end
    
end

    always@(posedge clk or posedge rst) begin
        if(rst) begin
            special_flag_out <= 1'b0;
            same_sign_out <= 1'b0;
            sign_result_out <= 1'b0;
            special_case_out <= 16'd0;
            exp_large_out <= 8'd0;
            sig_large_out <= 11'd0;
            sig_small_out <= 11'd0;
        end
        else begin
            special_flag_out <= special_flag;
            same_sign_out <= same_sign;
            sign_result_out <= sign_result;
            special_case_out <= out;
            exp_large_out <= exp_large;
            sig_large_out <= sig_large;
            sig_small_out <= sig_small;
        end
    end

endmodule