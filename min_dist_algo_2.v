module minimum_dist_algo(out, out_i, out_j, clk, rst, eeprom_data);

    input clk, rst;
    input [7:0] eeprom_data;
    output reg [5:0] out;
    output reg [2:0] out_i, out_j;

    reg [3:0] X[0:7];
    reg [3:0] Y[0:7];

    reg [2:0] N;
    reg [2:0] index_i, index_j;
    reg [3:0] Xi, Yi, Xj, Yj;
    reg [3:0] diff_x, diff_y;
    reg [8:0] dist , min_dist;
    reg [2:0] min_i, min_j;
    reg [7:0] metric_A, metric_B, min_metric;
    reg [3:0] addr;

    reg [3:0] state;

    parameter s0 = 0, s1 = 1, s2 = 2, s3 = 3, s4 = 4, s5 = 5, s6 = 6, s7 = 7, s8 = 8, 
              s9 = 9, s10 = 10, s11 = 11, s12 = 12, s13 = 13, s14 = 14, s15 = 15;

    integer k;

    always @(posedge clk or negedge rst) begin
        if(!rst) begin
            out <= 0;
            state <= s0;
            min_dist <= 0;
            dist <= 0;
            index_i <= 0;
            index_j <= 0;
            addr <= 0;
            for (k = 0; k < 8; k = k + 1) begin
                X[k] <= 0;
                Y[k] <= 0;
            end
        end else begin
            case(state)
                s0: state <= s1;

                s1: begin
                    N <= eeprom_data[2:0];
                    addr <= 1;
                    state <= s2;
                end

                s2: begin
                    if(eeprom_data[4] == 0)
                        X[eeprom_data[7:5]] <= eeprom_data[3:0];
                    else
                        Y[eeprom_data[7:5]] <= eeprom_data[3:0];
                    addr <= addr + 1;
                    state <= s3;
                end

                s3: begin
                    if(addr == (2*N + 1))
                        state <= s4;
                    else
                        state <= s2;
                end

                s4: begin
                    index_i <= 1;
                    index_j <= 2;
                    min_dist <= 8'hff;
                    min_metric <= 8'hff;
                    state <= s5;
                end

                s5: begin
                    Xi <= X[index_i];
                    Yi <= Y[index_i];
                    Xj <= X[index_j];
                    Yj <= Y[index_j];
                    state <= s6;
                end

                s6: begin
                    diff_x <= (Xi > Xj) ? (Xi - Xj) : (Xj - Xi);
                    diff_y <= (Yi > Yj) ? (Yi - Yj) : (Yj - Yi);
                    state <= s7;
                end

                s7: begin
                    dist <= (diff_x*diff_x) + (diff_y*diff_y);
                    state <= s8;
                end

                s8: begin
                    if(dist < min_dist) begin
                        min_dist <= dist;
                        min_i <= index_i;
                        min_j <= index_j;
                        state <= s11;
                    end else if(dist == min_dist) begin
                        state <= s9;
                    end else begin
                        state <= s11;
                    end
                end

                s9: begin
                    if(index_i*index_j != 0)
                        metric_A <= ((Xi*Yi + Xj*Yj) % (index_i*index_j));
                    else
                        metric_A <= 0;
                    if(min_i*min_j != 0)
                        metric_B <= (((X[min_i])*Y[min_i]) + ((X[min_j])*Y[min_j])) % (min_i*min_j);
                    else
                        metric_B <= 0;
                    state <= s10;
                end

                s10: begin
                    if(metric_A > metric_B) begin
                        min_metric <= metric_B;
                    end else begin
                        min_metric <= metric_A;
                        min_i <= index_i;
                        min_j <= index_j;
                    end
                    state <= s11;
                end

                s11: begin
                    if(index_j < N) begin
                        index_j <= index_j + 1;
                    end else begin
                        index_i <= index_i + 1;
                        index_j <= (index_i + 1) + 1;
                    end
                    state <= s12;
                end

                s12: begin
                    if(index_i < N-1)
                        state <= s5;
                    else
                        state <= s13;
                end

                s13: begin
                    out <= min_i * min_j;
                    out_i <= min_i;
                    out_j <= min_j;
                end

                default: state <= s0;
            endcase
        end
    end

endmodule
