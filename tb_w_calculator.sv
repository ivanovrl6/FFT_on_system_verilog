`timescale 1ns/1ps

module tb_test_w_calc();

    logic clk = 0;
    logic reset;
    logic en;
    
    logic signed [16:0] data_w_re;
    logic signed [16:0] data_w_img;
    logic valid_p2s;
	 logic valid_w_calc;
    
    integer cycle_count = 0;
    integer data_samples = 0;
    
    always @(posedge clk) begin
        cycle_count <= cycle_count + 1;
    end

    test_w_calc uut (
        .clk(clk),
        .reset(reset),
        .en(en),
        .w_img(data_w_img),
        .w_re(data_w_re),
        .valid_w_calc(valid_w_calc),
		  .valid_p2s(valid_p2s)
    );
    

    always #10 clk = ~clk;
    
    always @(posedge clk) begin
        if (valid_p2s) begin
            data_samples <= data_samples + 1;
            $display("[%0t] Cycle %0d: valid=1, w_re=%h, w_img=%h", 
                     $time, cycle_count, data_w_re, data_w_img);
        end
    end
    

    initial begin
        clk = 0;
        reset = 1;
        en = 0;
        cycle_count = 0;
        data_samples = 0;
        
        $display("==========================================");
        $display("Starting test_w_calc verification");
        $display("Time: %0t ns", $time);
        $display("==========================================");
        
        #20;
        @(posedge clk);
        reset = 0;
        
        @(posedge clk);
        
        en = 1;
        $display("[%0t] Cycle %0d: Enable signal activated", $time, cycle_count);
        
       
        wait(valid_w_calc == 1);
        $display("\n==========================================");
        $display("VALID_W_CALC == 1!");
        $display("Cycle: %0d, Time: %0t ns", cycle_count, $time);
        $display("w_re[0] = %h, w_img[0] = %h", data_w_re, data_w_img);
        $display("==========================================");
        

        wait(data_samples >= 5);
        
        $display("\n==========================================");
        $display("TEST COMPLETED SUCCESSFULLY");
        $display("==========================================");
        $display("Total clock cycles: %0d", cycle_count);
        $display("Samples collected: %0d", data_samples);
        $display("Test duration: %0t ns", $time);
        $display("==========================================");
        

        #200;
        $finish;
    end
    
    initial begin
        #100000; 
        $display("\n==========================================");
        $display("TIMEOUT! Test did not complete within 100 µs");
        $display("Current cycle: %0d", cycle_count);
        $display("==========================================");
        $finish;
    end

endmodule 