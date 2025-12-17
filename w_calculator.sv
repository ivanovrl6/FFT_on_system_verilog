module parallel2serial #(parameter WIDTH = 3)(
    input clk,
    input reset,
    input en,
    input logic signed [16:0] y_real [(1 << WIDTH) - 1:0],
    input logic signed [16:0] y_imag [(1 << WIDTH) - 1:0],
    output logic signed [16:0] data_real,
    output logic signed [16:0] data_imag,
    output logic valid
);
    
    logic [WIDTH-1:0] cnt = 0;
    
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            cnt <= 0;
            data_real <= 0;
            data_imag <= 0;
            valid <= 0;
        end else if (en) begin
            data_real <= y_real[cnt];
            data_imag <= y_imag[cnt];
            
            if (cnt == (1 << WIDTH) - 1) begin
                valid <= 1;
                cnt <= 0;
            end else begin
                valid <= 0;
                cnt <= cnt + 1;
            end
        end else begin
            valid <= 0;
        end
    end
    
endmodule

module angle_calc #(parameter WIDTH = 6)(
	 input  logic 					en,
    input  logic                 clk,
    input  logic                 reset,
    input  logic                 next_step,
    output logic signed [16:0]   angle
);

    logic [(1<<WIDTH)-1:0] cnt;
    logic signed [(1<<WIDTH)+16:0] result; 

    // Формат: N*4096
    localparam logic signed [16:0] TWO_PI = 17'sb0_0110_0100_0111_1010;

    assign result = ((TWO_PI * $signed({1'b0, cnt<< 12})) >>> (WIDTH+12));

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            cnt   <= 8'd0;
            angle <= 17'sd0;
        end 
		  else begin
				if(en) begin
                if (next_step) begin
							if(cnt < (1<<WIDTH))	begin
                        cnt <= cnt + 1;
								angle <= result[16:0];
							end 
							else begin
								if(cnt >= (1<<WIDTH))	begin
                        cnt <= 0;
								angle <= 0;
							end 
							end
                end
				end
        end
    end

endmodule


module calc_operation_not(
    input  logic                 clk,
	 input  logic    					en,
    input  logic                 reset,
    input  logic [3:0]           i,
    input  logic signed [16:0]   z_i,
    input  logic signed [16:0]   x_i,
    input  logic signed [16:0]   y_i,
    output logic signed [16:0]   x_res,
    output logic signed [16:0]   y_res,
    output logic signed [16:0]   z_res
);

    function logic signed [16:0] atan;
        input logic [3:0] indx;
        begin
            case (indx)
                4'd0:  atan = 17'b0_0000_1100_1001_0001;
                4'd1:  atan = 17'b0_0000_0111_0110_1011;
                4'd2:  atan = 17'b0_0000_0011_1110_1011;
                4'd3:  atan = 17'b0_0000_0001_1111_1101;
                4'd4:  atan = 17'b0_0000_0000_1111_1111;
                4'd5:  atan = 17'b0_0000_0000_1000_0000;
                4'd6:  atan = 17'b0_0000_0000_0100_0000;
                4'd7:  atan = 17'b0_0000_0000_0010_0000;
                4'd8:  atan = 17'b0_0000_0000_0001_0000;
                4'd9:  atan = 17'b0_0000_0000_0000_1000;
                4'd10: atan = 17'b0_0000_0000_0000_0100;
                4'd11: atan = 17'b0_0000_0000_0000_0010;
                4'd12: atan = 17'b0_0000_0000_0000_0001;
               default: atan = 17'b0_0000_1100_1001_0001;
            endcase
        end
    endfunction

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            x_res <= '0;
            y_res <= '0;
            z_res <= '0;
        end else begin
				 if(en) begin
                if (z_i >= 0) begin
                    x_res <= x_i - (y_i >>> i);
                    y_res <= y_i + (x_i >>> i);
                    z_res <= z_i - atan(i);
                end else begin
                    x_res <= x_i + (y_i >>> i);
                    y_res <= y_i - (x_i >>> i);
                    z_res <= z_i + atan(i);
                end
				 end
        end
    end

endmodule


module w_calculator #(parameter WIDTH = 6)(
    input  logic                  clk,
    input  logic                  reset,
    input  logic                  en,
    output logic signed [16:0]    w_real [(1<<WIDTH) - 1 : 0],
    output logic signed [16:0]    w_imag [(1<<WIDTH) - 1 : 0],
    output logic valid
);

    localparam int QUART = (1<<WIDTH) / 4;
    localparam int HALF = (1<<WIDTH) / 2;
    
    logic en_calc;
    logic [1:0] step_cnt;
    logic n_step;
    logic [WIDTH-1:0] counter; 
    localparam logic signed [16:0] K_def = 17'b0_0000_1001_1011_0110;

    logic signed [34:0] result_x;
    logic signed [34:0] result_y;

    logic signed [16:0] x [0:12];
    logic signed [16:0] y [0:12];
    logic signed [16:0] z [0:12];
    
    logic n_step_prev = 0;
    integer i;

	 assign x[0] = 17'sb0_0001_0000_0000_0000;
    assign y[0] = 17'sd0;
    

    angle_calc #(.WIDTH(WIDTH)) C0(
        .clk(clk),
        .en(en_calc),
        .reset(reset),
        .next_step(n_step),
        .angle(z[0])
    );

    genvar gi;
    generate
        for (gi = 0; gi < 12; gi = gi + 1) begin : cordic_stage
            calc_operation_not cordic_op (
                .clk(clk),
                .en(en_calc),
                .reset(reset),
                .i(gi[3:0]),
                .x_i(x[gi]),
                .y_i(y[gi]),
                .z_i(z[gi]),
                .x_res(x[gi+1]),
                .y_res(y[gi+1]),
                .z_res(z[gi+1])
            );
        end
    endgenerate

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            step_cnt <= 2'd0;
            n_step   <= 1'b0;
            counter  <= '0;
            en_calc <= 0;
            valid <= 0;
        end else if (en) begin
            if (counter < (1<<WIDTH)) begin
					 en_calc <= (counter < QUART);
                step_cnt <= step_cnt + 2'd1;
                n_step <= (step_cnt == 2'd3);
                n_step_prev <= n_step;
					 valid <= (counter == (1<<WIDTH) - 1);
                
                if (!n_step_prev && n_step) begin
						if(counter < ((1<<WIDTH) - 1))
							counter <= counter + 1;
                end
                
                
                if (counter < QUART) begin
                    w_real[counter] <= result_x[28:12];
                    w_imag[counter] <= result_y[28:12];
                end else if (counter < HALF) begin
						  en_calc <= 0;
                    w_real[counter] <= -w_imag[counter-QUART];
                    w_imag[counter] <= w_real[counter-QUART];
                end else if (counter < (QUART + HALF)) begin
						  en_calc <= 0;
                    w_real[counter] <= -w_real[counter-HALF];
                    w_imag[counter] <= -w_imag[counter-HALF];
                end else if (counter < (1 << WIDTH)) begin
						  en_calc <= 0;
                    w_real[counter] <= w_imag[counter-(QUART+HALF)];
                    w_imag[counter] <= -w_real[counter-(QUART+HALF)];
                end
            end else begin
                step_cnt <= 2'd0;
                n_step <= 1'b0;
                en_calc <= 0;
            end
        end
    end

    assign result_x = x[12] * K_def;
    assign result_y = y[12] * K_def;

endmodule