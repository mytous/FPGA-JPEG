module zigzag_scan (
    input  wire                     sys_clk         ,
    input  wire                     sys_rst         ,

    input  wire [8*8*12-1:0]        quant_in        ,
    input  wire                     quant_vld       ,

    output reg  [8*8*12-1:0]        zigzag_out      ,
    output reg                      zigzag_vld      
);

//==========================================================================
// Zig-Zag地址映射表（ROM）
//==========================================================================
wire    [5:0]           zigzag_addr[63:0];
assign zigzag_addr[0] = 6'b000000;  // (0,0)

// 第1对角线
assign zigzag_addr[1] = 6'b000001;  // (0,1)
assign zigzag_addr[2] = 6'b001000;  // (1,0)

// 第2对角线
assign zigzag_addr[3] = 6'b010000;  // (2,0)
assign zigzag_addr[4] = 6'b001001;  // (1,1)
assign zigzag_addr[5] = 6'b000010;  // (0,2)

// 第3对角线
assign zigzag_addr[6] = 6'b000011;  // (0,3)
assign zigzag_addr[7] = 6'b001010;  // (1,2)
assign zigzag_addr[8] = 6'b010001;  // (2,1)
assign zigzag_addr[9] = 6'b011000;  // (3,0)

// 第4对角线
assign zigzag_addr[10] = 6'b100000;  // (4,0)
assign zigzag_addr[11] = 6'b011001;  // (3,1)
assign zigzag_addr[12] = 6'b010010;  // (2,2)
assign zigzag_addr[13] = 6'b001011;  // (1,3)
assign zigzag_addr[14] = 6'b000100;  // (0,4)

// 第5对角线
assign zigzag_addr[15] = 6'b000101;  // (0,5)
assign zigzag_addr[16] = 6'b001100;  // (1,4)
assign zigzag_addr[17] = 6'b010011;  // (2,3)
assign zigzag_addr[18] = 6'b011010;  // (3,2)
assign zigzag_addr[19] = 6'b100001;  // (4,1)
assign zigzag_addr[20] = 6'b101000;  // (5,0)

// 第6对角线
assign zigzag_addr[21] = 6'b110000;  // (6,0)
assign zigzag_addr[22] = 6'b101001;  // (5,1)
assign zigzag_addr[23] = 6'b100010;  // (4,2)
assign zigzag_addr[24] = 6'b011011;  // (3,3)
assign zigzag_addr[25] = 6'b010100;  // (2,4)
assign zigzag_addr[26] = 6'b001101;  // (1,5)
assign zigzag_addr[27] = 6'b000110;  // (0,6)

// 第7对角线
assign zigzag_addr[28] = 6'b000111;  // (0,7)
assign zigzag_addr[29] = 6'b001110;  // (1,6)
assign zigzag_addr[30] = 6'b010101;  // (2,5)
assign zigzag_addr[31] = 6'b011100;  // (3,4)
assign zigzag_addr[32] = 6'b100011;  // (4,3)
assign zigzag_addr[33] = 6'b101010;  // (5,2)
assign zigzag_addr[34] = 6'b110001;  // (6,1)
assign zigzag_addr[35] = 6'b111000;  // (7,0)

// 第8对角线
assign zigzag_addr[36] = 6'b111001;  // (7,1)
assign zigzag_addr[37] = 6'b110010;  // (6,2)
assign zigzag_addr[38] = 6'b101011;  // (5,3)
assign zigzag_addr[39] = 6'b100100;  // (4,4)
assign zigzag_addr[40] = 6'b011101;  // (3,5)
assign zigzag_addr[41] = 6'b010110;  // (2,6)
assign zigzag_addr[42] = 6'b001111;  // (1,7)

// 第9对角线
assign zigzag_addr[43] = 6'b010111;  // (2,7)
assign zigzag_addr[44] = 6'b011110;  // (3,6)
assign zigzag_addr[45] = 6'b100101;  // (4,5)
assign zigzag_addr[46] = 6'b101100;  // (5,4)
assign zigzag_addr[47] = 6'b110011;  // (6,3)
assign zigzag_addr[48] = 6'b111010;  // (7,2)

// 第10对角线
assign zigzag_addr[49] = 6'b111011;  // (7,3)
assign zigzag_addr[50] = 6'b110100;  // (6,4)
assign zigzag_addr[51] = 6'b101101;  // (5,5)
assign zigzag_addr[52] = 6'b100110;  // (4,6)
assign zigzag_addr[53] = 6'b011111;  // (3,7)

// 第11对角线
assign zigzag_addr[54] = 6'b100111;  // (4,7)
assign zigzag_addr[55] = 6'b101110;  // (5,6)
assign zigzag_addr[56] = 6'b110101;  // (6,5)
assign zigzag_addr[57] = 6'b111100;  // (7,4)

// 第12对角线
assign zigzag_addr[58] = 6'b111101;  // (7,5)
assign zigzag_addr[59] = 6'b110110;  // (6,6)
assign zigzag_addr[60] = 6'b101111;  // (5,7)

// 第13对角线
assign zigzag_addr[61] = 6'b110111;  // (6,7)
assign zigzag_addr[62] = 6'b111110;  // (7,6)

// 第14对角线
assign zigzag_addr[63] = 6'b111111;  // (7,7)

genvar i;
generate
    for (i = 0;i < 64;i = i + 1) begin
        always @(posedge sys_clk) begin
            zigzag_out[i*12 +: 12] <= quant_in[zigzag_addr[i][5:3]*96+zigzag_addr[i][2:0]*12 +: 12];
        end
    end
endgenerate

always @(posedge sys_clk) begin
    zigzag_vld <= quant_vld;
end

endmodule //zigzag_scan