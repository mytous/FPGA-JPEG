module dc_huffman_rom (
    input  wire [3:0]               size        ,// Size（0-11）
    output wire [15:0]              code        ,// Size（0-11）
    output wire [3:0]               code_len     // 码长（1-16）
);

wire    [15:0]          dc_table[11:0]      ;
wire    [3:0]           dc_len_table[11:0]  ;
//亮度DC Huffman表
//size 0:00(2bit)
assign dc_table[0] = 16'b0000_0000_0000_0000;
assign dc_len_table[0] = 4'd2;

//size 1:010(3bit)
assign dc_table[1] = 16'b0000_0000_0000_0010;
assign dc_len_table[1] = 4'd3;

//size 2:011(3bit)
assign dc_table[2] = 16'b0000_0000_0000_0011;
assign dc_len_table[2] = 4'd3;

//size 3:100(3bit)
assign dc_table[3] = 16'b0000_0000_0000_0100;
assign dc_len_table[3] = 4'd3;

//size 4:101(3bit)
assign dc_table[4] = 16'b0000_0000_0000_0101;
assign dc_len_table[4] = 4'd3;

//size 5:110(3bit)
assign dc_table[5] = 16'b0000_0000_0000_0110;
assign dc_len_table[5] = 4'd3;

//size 6:1110(4bit)
assign dc_table[6] = 16'b0000_0000_0000_1110;
assign dc_len_table[6] = 4'd4;

//size 7:11110(5bit)
assign dc_table[7] = 16'b0000_0000_0001_1110;
assign dc_len_table[7] = 4'd5;

//size 8:111110(6bit)
assign dc_table[8] = 16'b0000_0000_0011_1110;
assign dc_len_table[8] = 4'd6;

//size 9:1111110(7bit)
assign dc_table[9] = 16'b0000_0000_0111_1110;
assign dc_len_table[9] = 4'd7;

//size 10:11111110(8bit)
assign dc_table[10] = 16'b0000_0000_1111_1110;
assign dc_len_table[10] = 4'd8;

//size 11:111111110(9bit)
assign dc_table[11] = 16'b0000_0001_1111_1110;
assign dc_len_table[11] = 4'd9;

//output
assign code = dc_table[size];
assign code_len = dc_len_table[size];

endmodule //dc_huffman_rom