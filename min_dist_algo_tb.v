`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: K.S.SETHURATHNAM
// 
// Create Date: 24.01.2026 02:52:46
// Design Name: 
// Module Name: min_dist_algo_opt_tb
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


module min_dist_algo_opt_tb;
    reg clk;
    reg rst;
    reg [7:0] eeprom_data;
    wire [5:0] out;
    wire [2:0] out_i, out_j;


    min_dist_algo_optimised dut (
        .clk(clk),
        .rst(rst),
        .eeprom_data(eeprom_data),
        .out(out),
        .out_i(out_i),
        .out_j(out_j)
    );


    always #5 clk = ~clk;

 
    reg [7:0] eeprom_mem [0:31];

    initial begin
        
        eeprom_mem[0] = 8'b0000_0100; // N=4

        // X1=5, Y1=2
        eeprom_mem[1] = {3'd1, 1'b0, 4'd5};
        eeprom_mem[2] = {3'd1, 1'b1, 4'd2};

        // X2=1, Y2=2
        eeprom_mem[3] = {3'd2, 1'b0, 4'd1};
        eeprom_mem[4] = {3'd2, 1'b1, 4'd2};

        // X3=2, Y3=3
        eeprom_mem[5] = {3'd3, 1'b0, 4'd2};
        eeprom_mem[6] = {3'd3, 1'b1, 4'd3};

        // X4=7, Y4=7
        eeprom_mem[7] = {3'd4, 1'b0, 4'd7};
        eeprom_mem[8] = {3'd4, 1'b1, 4'd2};
    end

    
    always @(*) begin
    if (rst)
        eeprom_data = eeprom_mem[dut.addr];
    else
        eeprom_data = 8'd0;
end

    initial begin
        
        clk = 0;
        rst = 0;
        eeprom_data = 8'd0;

        
        #20;
        rst = 1;

        
        #1000;

        
        $display("Closest pair product = %d, out_i = %d, out_j = %d", out, out_i, out_j);

        
        if (out == 6'd2)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        #50;
        $stop;
    end

    // Monitor signals for debugging
    initial begin
        $monitor("t=%0t state=%0d addr=%0d i=%0d j=%0d Xi=%0d Yi=%0d Xj=%0d Yj=%0d dist=%0d out=%0d",
                 $time, dut.state, dut.addr, dut.i, dut.j,
                 dut.Xi, dut.Yi, dut.Xj, dut.Yj, dut.dist, out);
    end
endmodule
