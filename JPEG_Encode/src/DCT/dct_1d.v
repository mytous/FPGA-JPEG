module dct_1d (
    input  wire                         sys_clk         ,
    input  wire                         sys_rst         ,

    input  wire  [127:0]                pixel_data      ,
    input  wire                         pixel_vld       ,

    output reg   [127:0]                pixel_out       ,
    output reg                          pixel_out_vld   
);

//JPEG整数DCT系数，放大2^14
localparam C1 = 16'd16384;  // cos(π/16) ≈ 0.9808 × 2^14
localparam C2 = 16'd15539;  // cos(2π/16) ≈ 0.9239 × 2^14
localparam C3 = 16'd14080;  // cos(3π/16) ≈ 0.8315 × 2^14
localparam C4 = 16'd12100;  // cos(4π/16) ≈ 0.7071 × 2^14
localparam C5 = 16'd9785;   // cos(5π/16) ≈ 0.5556 × 2^14
localparam C6 = 16'd7247;   // cos(6π/16) ≈ 0.3827 × 2^14
localparam C7 = 16'd4634;   // cos(7π/16) ≈ 0.1951 × 2^14

// 中间变量：扩展为10位有符号数（避免加法溢出）
reg signed [16:0] x0, x1, x2, x3, x4, x5, x6, x7;
always @(posedge sys_clk) begin
    if (sys_rst) begin
        x0 <= 'd0;
        x1 <= 'd0;
        x2 <= 'd0;
        x3 <= 'd0;
        x4 <= 'd0;
        x5 <= 'd0;
        x6 <= 'd0;
        x7 <= 'd0;
    end
    else if(pixel_vld) begin
        x0 <= $signed(pixel_data[ 15:0  ]);
        x1 <= $signed(pixel_data[ 31:16 ]);
        x2 <= $signed(pixel_data[ 47:32 ]);
        x3 <= $signed(pixel_data[ 63:48 ]);
        x4 <= $signed(pixel_data[ 79:64 ]);
        x5 <= $signed(pixel_data[ 95:80 ]);
        x6 <= $signed(pixel_data[111:96 ]);
        x7 <= $signed(pixel_data[127:112]);
    end
end

reg signed [17:0] s0, s1, s2, s3, s4, s5, s6, s7;
reg signed [17:0] d0, d1, d2, d3, d4, d5, d6, d7;
always @(posedge sys_clk) begin
    //第一阶段 蝶形算法
    s0 <= x0 + x7;
    s1 <= x1 + x6;
    s2 <= x2 + x5;
    s3 <= x3 + x4;
    d0 <= x0 - x7;
    d1 <= x1 - x6;
    d2 <= x2 - x5;
    d3 <= x3 - x4;
    //第二阶段 蝶形算法
    s4 <= s0 + s3;
    s5 <= s1 + s2;
    d4 <= s0 - s3;
    d5 <= s1 - s2;
    s6 <= s0 - s3;
    s7 <= s1 - s2;
    d6 <= d0 + d3;
    d7 <= d1 + d2;
end

reg signed [29:0]           tmp[7:0];//乘法临时变量
always @(posedge sys_clk) begin
    tmp[0] = (s4 + s5) * C4;// xθ(Dc分量)
    tmp[1] = (d6*C1 + d7*C7) + (d5*C3 + d4*C5);// X1
    tmp[2] = (s6*C2 + s7*C6); // X2
    tmp[3] = (d6*C3 - d7*C5) +(d5*C1 - d4*C7);// X3
    tmp[4] = (s4 - s5) * C4;//X4
    tmp[5] = (d6*C5 - d7*C3) + (d5*C7 - d4*C1); // X5
    tmp[6] = (s6*C6 - s7*C2); // X6
    tmp[7] = (d6*C7 - d7*C1) + (d5*C5 - d4*C3);// X7
end

always @(posedge sys_clk) begin
    pixel_out[ 15:0  ] <= $signed(tmp[0] >>>14);
    pixel_out[ 31:16 ] <= $signed(tmp[1] >>>14);
    pixel_out[ 47:32 ] <= $signed(tmp[2] >>>14);
    pixel_out[ 63:48 ] <= $signed(tmp[3] >>>14);
    pixel_out[ 79:64 ] <= $signed(tmp[4] >>>14);
    pixel_out[ 95:80 ] <= $signed(tmp[5] >>>14);
    pixel_out[111:96 ] <= $signed(tmp[6] >>>14);
    pixel_out[127:112] <= $signed(tmp[7] >>>14);
end

reg             pixel_out_vld_d1;
reg             pixel_out_vld_d2;
reg             pixel_out_vld_d3;
always @(posedge sys_clk) begin
    pixel_out_vld_d1 <= pixel_vld;
    pixel_out_vld_d2 <= pixel_out_vld_d1;
    pixel_out_vld_d3 <= pixel_out_vld_d2;
    pixel_out_vld    <= pixel_out_vld_d3;
end

endmodule //dct_1d