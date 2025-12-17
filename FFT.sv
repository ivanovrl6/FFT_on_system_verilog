module FFT #(parameter WIDTH = 6)(input clk,
    input reset,
    input en,

    input signed [11:0] x_real [(1<<WIDTH) - 1:0],
    input signed [11:0] x_imag [(1<<WIDTH) - 1:0],
	 
	 input signed [15:0] w_real [(1<<WIDTH) - 1:0],
    input signed [15:0] w_imag [(1<<WIDTH) - 1:0],

    output	valid,
    output signed [11:0] y_real [(1<<WIDTH) - 1:0],
    output signed [11:0] y_imag [(1<<WIDTH) - 1:0]
    );

    logic signed [11:0]  xm_real [WIDTH:0] [(1<<WIDTH) - 1:0];
    logic signed [11:0]  xm_imag [WIDTH:0] [(1<<WIDTH) - 1:0];
    logic en_connect [((1<<WIDTH)>>1)*WIDTH + (((1<<WIDTH)>>1) - 1):0];
	 
	 integer n;
	 always_ff @(posedge clk) begin
		for(int n = 0; n < (1<<WIDTH); n = n + 1) begin
			xm_real[0][n] = x_real[n];
			xm_imag[0][n] = x_imag[n];
		end
			en_connect[0] = en;
			en_connect[1] = en;
			en_connect[2] = en;
			en_connect[3] = en;
	 end
	 

    genvar i, j;
    generate
    for(i=0; i <= WIDTH - 1; i = i + 1) begin: stage
        for (j=0; j <= (((1<<WIDTH)>>1) - 1); j = j+1) begin: obj

            localparam integer BASE_ADDR = j << 1;
				localparam integer OFFSET    = j & ((1 << i) - 1);
				localparam integer XP_ADDR   = BASE_ADDR + OFFSET;
				localparam integer XQ_ADDR   = XP_ADDR + (1 << i);
				localparam integer W_INDEX   = OFFSET;


            butterfly u_butter(
						.clk        (clk),
						.reset      (reset),
						.en      (en_connect[i * ((1<<WIDTH)>>1) + j]),
	 
						.xp_real    (xm_real[i][XP_ADDR]),
						.xp_imag    (xm_imag[i][XP_ADDR]),
						.xq_real    (xm_real[i][XQ_ADDR]),
						.xq_imag    (xm_imag[i][XQ_ADDR]),

						.w_real     (w_real[W_INDEX]),
						.w_imag     (w_imag[W_INDEX]),

						.valid      (en_connect[(i+1) * ((1<<WIDTH)>>1) + j]),
						
						.res_p_real    (xm_real[i+1][XP_ADDR]),
						.res_p_imag    (xm_imag[i+1][XP_ADDR]),
						.res_q_real    (xm_real[i+1][XQ_ADDR]),
						.res_q_imag    (xm_imag[i+1][XQ_ADDR])
               ); 
            end
        end
    endgenerate
		
	 integer k;
	 always_ff @(posedge clk) begin
		 for(int k =0; k < (1<<WIDTH); k = k + 1) begin
			y_real[k] = xm_real[WIDTH][k];
			y_imag[k] = xm_imag[WIDTH][k];
		 end
	 end	
	 
endmodule 