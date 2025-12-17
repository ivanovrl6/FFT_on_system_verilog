module generator_SCLK(input clk,
							 input en,
							 output SCLK);
		reg [7:0] cnt = 0;					 			 
		assign SCLK = (cnt == 49);
		
		always@(posedge clk) begin
			if(en)
				if(SCLK == 1)
					cnt <= 0;
				else
					cnt <= cnt + 1;
			else 
				cnt <= 0;
		end
							 
endmodule


module data_in (
    input  logic clk,
    input  logic en,
    input  logic reset,
    input  logic D_OUT,
    output logic CS,
    output logic SCLK,
    output logic [11:0] data_in,
	 output logic valid
	);

    logic [11:0] data;     
    logic [1:0] state;
    logic en_gnrt;
    logic [3:0] cnt;

    generator_SCLK GEN_CLK(.clk(clk), .en(en_gnrt), .SCLK(SCLK));
	 
	 logic sclk_prev;
    logic sclk_posedge;
 
	 always_ff @(posedge clk) begin
		 sclk_prev <= SCLK;
		 sclk_posedge <= SCLK & ~sclk_prev;
	 end

    localparam WAITING       = 2'b00;
    localparam START_PROCESS = 2'b01;
    localparam GET_DATA      = 2'b10;
    localparam END_PROCESS   = 2'b11;


    always_ff @(posedge clk) begin
        if(reset) begin
            data  <= 0;
            state <= START_PROCESS;
            cnt   <= 0;
            CS    <= 1;
            en_gnrt <= 0;
        end
        else if(en) begin
            case(state)
                START_PROCESS: begin
                    CS <= 0;
						  valid <= 0;
                    en_gnrt <= 1;
                    state <= GET_DATA;
                end

                GET_DATA: begin
                    if(sclk_posedge) begin
                        if(cnt <= 3) begin
                            cnt <= cnt + 1;
                        end
                        else if(cnt > 3) begin
                            if(cnt == 15) begin
                                state <= END_PROCESS;
                            end
                            data <= {data[11:0],D_OUT}; 
                            cnt <= cnt + 1;
                        end

                    end
                end
                END_PROCESS: begin
                    CS <= 1;
                    en_gnrt <= 0;
                    state <= START_PROCESS;
						  valid <= 1;
						  data_in <= data;
                end
            endcase
        end
    end

endmodule
