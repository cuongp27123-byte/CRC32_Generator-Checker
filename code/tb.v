`timescale 1ns/1ps
module tb_crc32;
    reg clk;
    reg rst_n;
    reg data_valid;
    reg data_in;
    reg mode;
    wire [31:0] crc_out;
    wire pass;
    crc32 dut (
        .clk(clk),
        .rst_n(rst_n),
        .data_valid(data_valid),
        .data_in(data_in),
        .mode(mode),
        .crc_out(crc_out),
        .pass(pass)
    );
    always #5 clk = ~clk; 
    integer i;
    reg [7:0] data_byte;
    reg [7:0] data_fail;
    reg [31:0] saved_crc;
    initial begin
        clk = 0;
        rst_n = 0;
        data_valid = 0;
        data_in = 0;
        mode = 0;
        data_byte = 8'b10101010;
        data_fail = 8'b10101011;
        //Generate CRC
        #20;
        rst_n = 1;
        mode = 0; 
        $display("data_in = %b", data_byte);
        @(posedge clk);
        
        for (i = 7; i >= 0; i = i - 1) begin
            @(posedge clk);
            data_valid = 1;
            data_in = data_byte[i];
        end

        @(posedge clk);
        data_valid = 0;

    	   @(posedge clk);
        saved_crc = crc_out;

        $display("Generated CRC = %h", saved_crc);

        //Check Pass
        rst_n = 0;      
        #20;
        rst_n = 1;
        mode = 1; 

        @(posedge clk);
        data_valid = 1;

        for (i = 7; i >= 0; i = i - 1) begin          
            data_in = data_byte[i];
            @(posedge clk);
        end

        for (i = 31; i >= 0; i = i - 1) begin        
            data_in = saved_crc[i];
            @(posedge clk);
        end

        data_valid = 0;
        @(posedge clk);
        
        @(posedge clk);
        $display("CRC32-Checker");
        $display("TH1: Check DATA = %b  CRC = %h", data_byte, saved_crc);
        $display("CRC_check = %h", crc_out);
        $display("PASS = %b", pass);

        if (pass)
            $display("CHECK PASSED");
        else
            $display("CHECK FAILED");

        //Check Fail
        rst_n = 0;      
        #20;
        rst_n = 1;
        mode = 1; 

        @(posedge clk);
        data_valid = 1;

        for (i = 7; i >= 0; i = i - 1) begin          
            data_in = data_fail[i];
            @(posedge clk);
        end

        for (i = 31; i >= 0; i = i - 1) begin        
            data_in = saved_crc[i];
            @(posedge clk);
        end

        data_valid = 0;
        @(posedge clk);
        
        @(posedge clk);
        $display("TH2: Check DATA = %b  CRC = %h", data_fail, saved_crc);
        $display("CRC_check = %h", crc_out);
        $display("PASS = %b", pass);

        if (pass)
            $display("CHECK PASSED");
        else
            $display("CHECK FAILED");
        $finish;
    end

endmodule

