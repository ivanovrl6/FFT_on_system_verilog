module serial2parallel#(parameter WIDTH = 6)(input clk,
							  input [11:0] data,
							  output logic [11:0] xm_real [(1 << WIDTH) - 1:0],
							  output logic [11:0] xm_imag [(1 << WIDTH) - 1:0],
							  output valid);
			
			logic [2:0] cnt;
			always_ff @(posedge clk) begin
				if(cnt == 7) begin
					valid <= 1;
				end
				else begin
					valid <= 0;
				end
					cnt <= cnt + 1;
					xm_real[cnt] <= data;
					xm_imag[cnt] <= 0;
			end
			
endmodule

module parallel2serial#(parameter WIDTH = 6)(input clk,
							  input logic [11:0] y_real [(1 << WIDTH) - 1:0],
							  input logic [11:0] y_imag [(1 << WIDTH) - 1:0],
							  output [11:0] data_real,
							  output [11:0] data_imag,
							  output valid);
			
			logic [WIDTH-1:0] cnt;
			always_ff @(posedge clk) begin
				if(cnt == 7) begin
					valid <= 1;
				end
				else begin
					valid <= 0;
				end
					cnt <= cnt + 1;
					data_real <= y_real[cnt];
					data_imag <= y_imag[cnt];
					
			end
			
endmodule

module main(input clk,
				input d_out,
				output cs,
				output sclk,
				output [11:0] data_real,
				output [11:0] data_imag);
			
//_______________START_RESET________________________			
		logic reset;
		logic en = 0;
		logic [5:0] reset_cnt = 0;
		always_ff@(posedge clk) begin
			if(reset_cnt < 20) begin
				reset <= 1;
				en <= 0;
				reset_cnt <= reset_cnt + 1;
			end else begin
				reset<= 0;
				en <= 1;
			end
		end
//_____________________________________________________		

//_______________DATA_IN_TO_FIFO________________________
		
		logic [11:0] data_in;
		logic valid_data;
		data_in adc_data(
				.clk(clk),
				.en(en),
				.reset(reset),
				.D_OUT(d_out),
				.CS(cs),
				.SCLK(sclk),
				.valid(valid_data),
				.data_in(data_in)
				);
				
		FIFO myfifo (
				.clock(clk),
				.data(data_in),
				.rdreq(),
				.empty(empty),
				.wrreq(valid_data),
				.q(data_4_fifo) 
				);
//___________________________________________________________

//______________READ_DATA_FROM_FIFO__________________________
			localparam [7:0] WIDTH = 8'd64;//ширина ДПФ
			logic empty;
			logic [11:0] data_4_fifo;
			logic [11:0] x_real [WIDTH - 1:0];
			logic [11:0] x_imag [WIDTH - 1:0];
			logic rdreq=0;
			logic en_fft;
			logic [11:0] y_real [WIDTH - 1:0];
			logic [11:0] y_imag [WIDTH - 1:0];
			logic [11:0] w_real [WIDTH - 1:0];
			logic [11:0] w_imag [WIDTH - 1:0];
			logic prl_valid;
			always_ff@(posedge clk) begin
					if(!empty)
						rdreq <= 1;
					else
						rdreq <= 0;
			end
			serial2parallel(.clk(clk),
							    .data(data_4_fifo),
								 .xm_real(x_real),
								 .xm_imag(x_imag),
							    .valid(prl_valid));
//________________________________________________________________


//_________________calc_W_________________________________________
		
		logic [3:0] counter;
		logic rd_en;
		logic valid_w;
		w_calculator u_w_calc(.clk(clk),
									 .reset(reset),
									 .en(en),
									 .rd_en(rd_en),
									 .w_real(w_real),
									 .w_imag(w_imag),
									 .valid(valid_w)
							       );
		always_ff@(posedge clk) begin
			if(valid_w && prl_valid)
				en_fft <= 1;
			else
			   en_fft <= 0;
		end
//________________________________________________________________

//_____________FFT________________________________________________

	 FFT myFFT(.clk,
    .reset(reset),
    .en(en_fft),
	 .x_real(x_real),
    .x_imag(x_imag),
	 .w_real(w_real),
    .w_imag(w_imag),
    .valid(fft_valid),
    .y_real(y_real),
    .y_imag(y_imag)
    );
//_____________UART_2_PC_________________________________________
logic valid_ser;
parallel2serial u_ser(.clk(clk),
							 .y_real(y_real),
							 .y_imag(y_imag),
							 .data_real(data_real),
							 .data_imag(data_imag),
							 .valid(valid_ser));



//____________________________________________________________
endmodule 