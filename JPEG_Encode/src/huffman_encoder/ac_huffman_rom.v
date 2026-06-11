module ac_huffman_rom (
    input  wire [7:0]               run_size        ,// (Run<<4) | Size, Run在高4位
    output wire [15:0]              code            ,// Huffman码（最多16位）
    output wire [3:0]               code_len         // 码长（1-16）
);

wire    [15:0]          ac_table[255:0];
wire    [3:0]           ac_len_table[255:0];

// 亮度AC Huffman表（根据JPEG标准）
// 格式：ac_table[run_size] = code
// run_size = (Run << 4) | Size
// EOB (0,0): 1010 (4位)
assign ac_table[8'h00] = 16'b0000_0000_0000_1010;
assign ac_len_table[8'h00] = 4'd4;

// (0,1): 00 (2位)
assign ac_table[8'h01] = 16'b0000_0000_0000_0000;
assign ac_len_table[8'h01] = 4'd2;

// (0,2): 01 (2位)
assign ac_table[8'h02] = 16'b0000_0000_0000_0001;
assign ac_len_table[8'h02] = 4'd2;

// (0,3): 100 (3位)
assign ac_table[8'h03] = 16'b0000_0000_0000_0100;
assign ac_len_table[8'h03] = 4'd3;

// (0,4): 1011 (4位)
assign ac_table[8'h04] = 16'b0000_0000_0000_1011;
assign ac_len_table[8'h04] = 4'd4;

// (0,5): 11010 (5位)
assign ac_table[8'h05] = 16'b0000_0000_0001_1010;
assign ac_len_table[8'h05] = 4'd5;

// (0,6): 11011 (5位)
assign ac_table[8'h06] = 16'b0000_0000_0001_1011;
assign ac_len_table[8'h06] = 4'd5;

// (0,7): 1111001 (7位)
assign ac_table[8'h07] = 16'b0000_0000_0111_1001;
assign ac_len_table[8'h07] = 4'd7;

// (0,8): 11111000 (8位)
assign ac_table[8'h08] = 16'b0000_0000_1111_1000;
assign ac_len_table[8'h08] = 4'd8;

// (0,9): 11111001 (8位)
assign ac_table[8'h09] = 16'b0000_0000_1111_1001;
assign ac_len_table[8'h09] = 4'd8;

// (0,10): 111111000 (9位)
assign ac_table[8'h0A] = 16'b0000_0001_1111_1000;
assign ac_len_table[8'h0A] = 4'd9;

// (0,11): 111111001 (9位)
assign ac_table[8'h0B] = 16'b0000_0001_1111_1001;
assign ac_len_table[8'h0B] = 4'd9;

// (0,12): 111111110001 (12位)
assign ac_table[8'h0C] = 16'b0001_1111_1110_0001;
assign ac_len_table[8'h0C] = 4'd12;

// (0,13): 111111110010 (12位)
assign ac_table[8'h0D] = 16'b0001_1111_1110_0010;
assign ac_len_table[8'h0D] = 4'd12;

// (0,14): 111111110011 (12位)
assign ac_table[8'h0E] = 16'b0001_1111_1110_0011;
assign ac_len_table[8'h0E] = 4'd12;

// (0,15): 111111110100 (12位)
assign ac_table[8'h0F] = 16'b0001_1111_1110_0100;
assign ac_len_table[8'h0F] = 4'd12;

// (1,1): 1100 (4位)
assign ac_table[8'h11] = 16'b0000_0000_0000_1100;
assign ac_len_table[8'h11] = 4'd4;

// (1,2): 11011 (5位)
assign ac_table[8'h12] = 16'b0000_0000_0001_1011;
assign ac_len_table[8'h12] = 4'd5;

// (1,3): 11110010 (8位)
assign ac_table[8'h13] = 16'b0000_0000_1111_0010;
assign ac_len_table[8'h13] = 4'd8;

// (1,4): 11111011 (8位)
assign ac_table[8'h14] = 16'b0000_0000_1111_1011;
assign ac_len_table[8'h14] = 4'd8;

// (1,5): 1111111010 (10位)
assign ac_table[8'h15] = 16'b0000_0011_1111_1010;
assign ac_len_table[8'h15] = 4'd10;

// (1,6): 11111111000 (11位)
assign ac_table[8'h16] = 16'b0000_0111_1111_1000;
assign ac_len_table[8'h16] = 4'd11;

// (1,7): 111111110101 (12位)
assign ac_table[8'h17] = 16'b0001_1111_1110_0101;
assign ac_len_table[8'h17] = 4'd12;

// (1,8): 11111111100000 (14位)
assign ac_table[8'h18] = 16'b0011_1111_1110_0000;
assign ac_len_table[8'h18] = 4'd14;

// (1,9): 11111111100001 (14位)
assign ac_table[8'h19] = 16'b0011_1111_1110_0001;
assign ac_len_table[8'h19] = 4'd14;

// (1,10): 11111111100010 (14位)
assign ac_table[8'h1A] = 16'b0011_1111_1110_0010;
assign ac_len_table[8'h1A] = 4'd14;

// (1,11): 11111111100011 (14位)
assign ac_table[8'h1B] = 16'b0011_1111_1110_0011;
assign ac_len_table[8'h1B] = 4'd14;

// (1,12): 11111111100100 (14位)
assign ac_table[8'h1C] = 16'b0011_1111_1110_0100;
assign ac_len_table[8'h1C] = 4'd14;

// (1,13): 11111111100101 (14位)
assign ac_table[8'h1D] = 16'b0011_1111_1110_0101;
assign ac_len_table[8'h1D] = 4'd14;

// (1,14): 11111111100110 (14位)
assign ac_table[8'h1E] = 16'b0011_1111_1110_0110;
assign ac_len_table[8'h1E] = 4'd14;

// (1,15): 11111111100111 (14位)
assign ac_table[8'h1F] = 16'b0011_1111_1110_0111;
assign ac_len_table[8'h1F] = 4'd14;

// (2,1): 11100 (5位)
assign ac_table[8'h21] = 16'b0000_0000_0001_1100;
assign ac_len_table[8'h21] = 4'd5;

// (2,2): 11111001 (8位)
assign ac_table[8'h22] = 16'b0000_0000_1111_1001;
assign ac_len_table[8'h22] = 4'd8;

// (2,3): 111111011 (9位)
assign ac_table[8'h23] = 16'b0000_0001_1111_1011;
assign ac_len_table[8'h23] = 4'd9;

// (2,4): 111111110110 (12位)
assign ac_table[8'h24] = 16'b0001_1111_1110_0110;
assign ac_len_table[8'h24] = 4'd12;

// (2,5): 11111111101000 (14位)
assign ac_table[8'h25] = 16'b0011_1111_1110_1000;
assign ac_len_table[8'h25] = 4'd14;

// (2,6): 11111111101001 (14位)
assign ac_table[8'h26] = 16'b0011_1111_1110_1001;
assign ac_len_table[8'h26] = 4'd14;

// (2,7): 11111111101010 (14位)
assign ac_table[8'h27] = 16'b0011_1111_1110_1010;
assign ac_len_table[8'h27] = 4'd14;

// (2,8): 11111111101011 (14位)
assign ac_table[8'h28] = 16'b0011_1111_1110_1011;
assign ac_len_table[8'h28] = 4'd14;

// (2,9): 11111111101100 (14位)
assign ac_table[8'h29] = 16'b0011_1111_1110_1100;
assign ac_len_table[8'h29] = 4'd14;

// (2,10): 11111111101101 (14位)
assign ac_table[8'h2A] = 16'b0011_1111_1110_1101;
assign ac_len_table[8'h2A] = 4'd14;

// (2,11): 11111111101110 (14位)
assign ac_table[8'h2B] = 16'b0011_1111_1110_1110;
assign ac_len_table[8'h2B] = 4'd14;

// (2,12): 11111111101111 (14位)
assign ac_table[8'h2C] = 16'b0011_1111_1110_1111;
assign ac_len_table[8'h2C] = 4'd14;

// (2,13): 11111111110000 (14位)
assign ac_table[8'h2D] = 16'b0011_1111_1111_0000;
assign ac_len_table[8'h2D] = 4'd14;

// (2,14): 11111111110001 (14位)
assign ac_table[8'h2E] = 16'b0011_1111_1111_0001;
assign ac_len_table[8'h2E] = 4'd14;

// (2,15): 11111111110010 (14位)
assign ac_table[8'h2F] = 16'b0011_1111_1111_0010;
assign ac_len_table[8'h2F] = 4'd14;

// (3,1): 111010 (6位)
assign ac_table[8'h31] = 16'b0000_0000_0011_1010;
assign ac_len_table[8'h31] = 4'd6;

// (3,2): 111110111 (9位)
assign ac_table[8'h32] = 16'b0000_0001_1111_0111;
assign ac_len_table[8'h32] = 4'd9;

// (3,3): 11111111110011 (14位)
assign ac_table[8'h33] = 16'b0011_1111_1111_0011;
assign ac_len_table[8'h33] = 4'd14;

// (3,4): 11111111110100 (14位)
assign ac_table[8'h34] = 16'b0011_1111_1111_0100;
assign ac_len_table[8'h34] = 4'd14;

// (3,5): 11111111110101 (14位)
assign ac_table[8'h35] = 16'b0011_1111_1111_0101;
assign ac_len_table[8'h35] = 4'd14;

// (3,6): 11111111110110 (14位)
assign ac_table[8'h36] = 16'b0011_1111_1111_0110;
assign ac_len_table[8'h36] = 4'd14;

// (3,7): 11111111110111 (14位)
assign ac_table[8'h37] = 16'b0011_1111_1111_0111;
assign ac_len_table[8'h37] = 4'd14;

// (3,8): 11111111111000 (14位)
assign ac_table[8'h38] = 16'b0011_1111_1111_1000;
assign ac_len_table[8'h38] = 4'd14;

// (3,9): 11111111111001 (14位)
assign ac_table[8'h39] = 16'b0011_1111_1111_1001;
assign ac_len_table[8'h39] = 4'd14;

// (3,10): 11111111111010 (14位)
assign ac_table[8'h3A] = 16'b0011_1111_1111_1010;
assign ac_len_table[8'h3A] = 4'd14;

// (3,11): 11111111111011 (14位)
assign ac_table[8'h3B] = 16'b0011_1111_1111_1011;
assign ac_len_table[8'h3B] = 4'd14;

// (3,12): 11111111111100 (14位)
assign ac_table[8'h3C] = 16'b0011_1111_1111_1100;
assign ac_len_table[8'h3C] = 4'd14;

// (3,13): 11111111111101 (14位)
assign ac_table[8'h3D] = 16'b0011_1111_1111_1101;
assign ac_len_table[8'h3D] = 4'd14;

// (3,14): 11111111111110 (14位)
assign ac_table[8'h3E] = 16'b0011_1111_1111_1110;
assign ac_len_table[8'h3E] = 4'd14;

// (3,15): 11111111111111 (14位)
assign ac_table[8'h3F] = 16'b0011_1111_1111_1111;
assign ac_len_table[8'h3F] = 4'd14;

// ZRL (15,0): 11111111001 (11位)
assign ac_table[8'hF0] = 16'b0000_0111_1111_1001;
assign ac_len_table[8'hF0] = 4'd11;

genvar i,j;
generate
    for (i = 64;i < 240;i = i + 1) begin
        assign ac_table[i] = 16'd0;
        assign ac_len_table[i] = 4'd0;
    end

    for (j = 241;j <= 255;j = j + 1) begin
        assign ac_table[j] = 16'd0;
        assign ac_len_table[j] = 4'd0;
    end
endgenerate

//output
assign code = ac_table[run_size];
assign code_len = ac_len_table[run_size];

endmodule //ac_huffman_rom