`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: K.S.SETHURATHNAM
// 
// Create Date: 24.01.2026 02:50:58
// Design Name: MINIMUM DISTANCE COMPUTATION FSM MACHINE
// Module Name: min_dist_algo_optimised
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


module min_dist_algo_optimised(
    input clk,
    input rst,
    input [7:0] eeprom_data,
    output reg [5:0] out,
    output reg [2:0] out_i,
    output reg [2:0] out_j
);
    
    reg [3:0] X [0:7], Y [0:7];
    reg [2:0] N;
    reg [2:0] i, j;
    reg [3:0] Xi, Yi, Xj, Yj;
    reg [3:0] dx, dy;
    reg [4:0] dist, min_dist;
    reg [3:0] sum_ij, min_sum;
    reg [3:0] addr;
    reg [3:0] state;

    integer k;

    localparam
        S0=0,S1=1,S2=2,S3=3,S4=4,S5=5,S6=6,
        S7=7,S8=8,S9=9,S10=10,S11=11;

    always @(posedge clk or negedge rst) begin
        if(!rst) begin
            state <= S0;
            out <= 0;
            min_dist <= 5'h1F;
            min_sum <= 4'hF;
            for(k=0;k<8;k=k+1) begin
                X[k] <= 0; Y[k] <= 0;
            end
        end else begin
            case(state)

                S0: begin addr<=0; state<=S1; end

                S1: begin
                    N <= eeprom_data[2:0];
                    addr <= 1;
                    state <= S2;
                end

                S2: begin
                    if(!eeprom_data[4])
                        X[eeprom_data[7:5]] <= eeprom_data[3:0];
                    else
                        Y[eeprom_data[7:5]] <= eeprom_data[3:0];
                    addr <= addr + 1;
                    if(addr == (2*N)) state <= S3;
                end

                S3: begin
                    i <= 1; j <= 2;
                    min_dist <= 5'h1F;
                    min_sum <= 4'hF;
                    state <= S4;
                end

                S4: begin
                    Xi <= X[i]; Yi <= Y[i];
                    Xj <= X[j]; Yj <= Y[j];
                    state <= S5;
                end

                S5: begin
                    dx <= (Xi>Xj)?(Xi-Xj):(Xj-Xi);
                    dy <= (Yi>Yj)?(Yi-Yj):(Yj-Yi);
                    state <= S6;
                end

                S6: begin
                    dist <= dx + dy;
                    state <= S7;
                end

                S7: begin
                    sum_ij <= i + j;
                    if(dist < min_dist) begin
                        min_dist <= dist;
                        min_sum <= i + j;
                        out_i <= i;
                        out_j <= j;
                    end else if(dist == min_dist)
                        state <= S8;
                    else
                        state <= S9;
                end

                S8: begin
                    if(sum_ij < min_sum) begin
                        min_sum <= sum_ij;
                        out_i <= i;
                        out_j <= j;
                    end
                    state <= S9;
                end

                S9: begin
                    if(j < N) j <= j + 1;
                    else begin i <= i + 1; j <= i + 2; end
                    state <= S10;
                end

                S10: begin
                    if(i < N-1) state <= S4;
                    else state <= S11;
                end

                S11: begin
                    out <= out_i * out_j;
                end
            endcase
        end
    end
endmodule
