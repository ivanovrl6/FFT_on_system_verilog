module butterfly
    (
     input                       clk,
     input                       reset,           
     input                       en,
     input signed [11:0]         xp_real, 
     input signed [11:0]         xp_imag,
     input signed [11:0]         xq_real, 
     input signed [11:0]         xq_imag,
     input signed [15:0]         w_real, 
     input signed [15:0]         w_imag,

     output                      valid,
     output signed [11:0]        res_p_real, 
     output signed [11:0]        res_p_imag,
     output signed [11:0]        res_q_real, 
     output signed [11:0]        res_q_imag
    );

    logic [4:0] state;
    always_ff @(posedge clk) begin
        if (reset) begin                    
            state <= 0;
        end
        else begin
            state <= {state[3:0], en};
        end
    end

    logic signed [27:0] xq_wnr_real0;
    logic signed [27:0] xq_wnr_real1;
    logic signed [27:0] xq_wnr_imag0;
    logic signed [27:0] xq_wnr_imag1;
    logic signed [27:0] xp_real_d;
    logic signed [27:0] xp_imag_d;
    
    always_ff @(posedge clk) begin
        if (reset) begin
            xp_real_d    <= 0;
            xp_imag_d    <= 0;
            xq_wnr_real0 <= 0;
            xq_wnr_real1 <= 0;
            xq_wnr_imag0 <= 0;
            xq_wnr_imag1 <= 0;
        end
        else if (en) begin
            xq_wnr_real0 <= xq_real * w_real;        
            xq_wnr_real1 <= xq_imag * w_imag;        
            xq_wnr_imag0 <= xq_real * w_imag;       
            xq_wnr_imag1 <= xq_imag * w_real;        

            xp_real_d    <= {{3{xp_real[11]}}, xp_real[10:0], 14'b0}; 
            xp_imag_d    <= {{3{xp_imag[11]}}, xp_imag[10:0], 14'b0};
        end
    end

    logic signed [27:0] xp_real_d1;
    logic signed [27:0] xp_imag_d1;
    logic signed [27:0] xq_wnr_real;
    logic signed [27:0] xq_wnr_imag;
    
    always_ff @(posedge clk) begin
        if (reset) begin
            xp_real_d1  <= 0;
            xp_imag_d1  <= 0;
            xq_wnr_real <= 0;
            xq_wnr_imag <= 0;
        end
        else if (state[0]) begin
            xp_real_d1  <= xp_real_d;
            xp_imag_d1  <= xp_imag_d;
            xq_wnr_real <= xq_wnr_real0 - xq_wnr_real1; 
            xq_wnr_imag <= xq_wnr_imag0 + xq_wnr_imag1;
        end
    end

    logic signed [27:0] res_p_real_l;
    logic signed [27:0] res_p_imag_l;
    logic signed [27:0] res_q_real_l;
    logic signed [27:0] res_q_imag_l;
    
    always_ff @(posedge clk) begin
        if (reset) begin                    
            res_p_real_l <= 0;
            res_p_imag_l <= 0;
            res_q_real_l <= 0;
            res_q_imag_l <= 0;
        end
        else if (state[1]) begin
            res_p_real_l <= xp_real_d1 + xq_wnr_real;
            res_p_imag_l <= xp_imag_d1 + xq_wnr_imag;
            res_q_real_l <= xp_real_d1 - xq_wnr_real;
            res_q_imag_l <= xp_imag_d1 - xq_wnr_imag;
        end
    end

    assign res_p_real = {res_p_real_l[27], res_p_real_l[25:14]};  
    assign res_p_imag = {res_p_imag_l[27], res_p_imag_l[25:14]};  
    assign res_q_real = {res_q_real_l[27], res_q_real_l[25:14]};  
    assign res_q_imag = {res_q_imag_l[27], res_q_imag_l[25:14]};  
    
    assign valid = state[2];

endmodule
