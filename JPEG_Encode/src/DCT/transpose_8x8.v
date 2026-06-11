module transpose_8x8 (
    input  wire                         sys_clk             ,
    input  wire                         sys_rst             ,

    input  wire  [8*8*16-1:0]           din                 ,
    input  wire                         din_vld             ,
    
    output wire  [8*8*16-1:0]           dout                ,
    output reg                          dout_vld            
);

wire  [15:0]        din_tmp[7:0][7:0];
reg   [15:0]        dout_tmp[7:0][7:0];
assign din_tmp[0][0] = din[ 15:   0];
assign din_tmp[0][1] = din[ 31:  16];
assign din_tmp[0][2] = din[ 47:  32];
assign din_tmp[0][3] = din[ 63:  48];
assign din_tmp[0][4] = din[ 79:  64];
assign din_tmp[0][5] = din[ 95:  80];
assign din_tmp[0][6] = din[ 111:  96];
assign din_tmp[0][7] = din[ 127: 112];
assign din_tmp[1][0] = din[ 143: 128];
assign din_tmp[1][1] = din[ 159: 144];
assign din_tmp[1][2] = din[ 175: 160];
assign din_tmp[1][3] = din[ 191: 176];
assign din_tmp[1][4] = din[ 207: 192];
assign din_tmp[1][5] = din[ 223: 208];
assign din_tmp[1][6] = din[ 239: 224];
assign din_tmp[1][7] = din[ 255: 240];
assign din_tmp[2][0] = din[ 271: 256];
assign din_tmp[2][1] = din[ 287: 272];
assign din_tmp[2][2] = din[ 303: 288];
assign din_tmp[2][3] = din[ 319: 304];
assign din_tmp[2][4] = din[ 335: 320];
assign din_tmp[2][5] = din[ 351: 336];
assign din_tmp[2][6] = din[ 367: 352];
assign din_tmp[2][7] = din[ 383: 368];
assign din_tmp[3][0] = din[ 399: 384];
assign din_tmp[3][1] = din[ 415: 400];
assign din_tmp[3][2] = din[ 431: 416];
assign din_tmp[3][3] = din[ 447: 432];
assign din_tmp[3][4] = din[ 463: 448];
assign din_tmp[3][5] = din[ 479: 464];
assign din_tmp[3][6] = din[ 495: 480];
assign din_tmp[3][7] = din[ 511: 496];
assign din_tmp[4][0] = din[ 527: 512];
assign din_tmp[4][1] = din[ 543: 528];
assign din_tmp[4][2] = din[ 559: 544];
assign din_tmp[4][3] = din[ 575: 560];
assign din_tmp[4][4] = din[ 591: 576];
assign din_tmp[4][5] = din[ 607: 592];
assign din_tmp[4][6] = din[ 623: 608];
assign din_tmp[4][7] = din[ 639: 624];
assign din_tmp[5][0] = din[ 655: 640];
assign din_tmp[5][1] = din[ 671: 656];
assign din_tmp[5][2] = din[ 687: 672];
assign din_tmp[5][3] = din[ 703: 688];
assign din_tmp[5][4] = din[ 719: 704];
assign din_tmp[5][5] = din[ 735: 720];
assign din_tmp[5][6] = din[ 751: 736];
assign din_tmp[5][7] = din[ 767: 752];
assign din_tmp[6][0] = din[ 783: 768];
assign din_tmp[6][1] = din[ 799: 784];
assign din_tmp[6][2] = din[ 815: 800];
assign din_tmp[6][3] = din[ 831: 816];
assign din_tmp[6][4] = din[ 847: 832];
assign din_tmp[6][5] = din[ 863: 848];
assign din_tmp[6][6] = din[ 879: 864];
assign din_tmp[6][7] = din[ 895: 880];
assign din_tmp[7][0] = din[ 911: 896];
assign din_tmp[7][1] = din[ 927: 912];
assign din_tmp[7][2] = din[ 943: 928];
assign din_tmp[7][3] = din[ 959: 944];
assign din_tmp[7][4] = din[ 975: 960];
assign din_tmp[7][5] = din[ 991: 976];
assign din_tmp[7][6] = din[1007: 992];
assign din_tmp[7][7] = din[1023:1008];

genvar i,j;
generate
    for (i = 0;i < 8;i = i + 1) begin
        for (j = 0;j < 8;j = j + 1) begin
            always @(posedge sys_clk) begin
                dout_tmp[i][j] <= din_tmp[j][i];
            end
        end
    end
endgenerate

always @(posedge sys_clk) begin
    dout_vld <= din_vld;
end

assign dout[ 15:   0]  = dout_tmp[0][0];
assign dout[ 31:  16]  = dout_tmp[0][1];
assign dout[ 47:  32]  = dout_tmp[0][2];
assign dout[ 63:  48]  = dout_tmp[0][3];
assign dout[ 79:  64]  = dout_tmp[0][4];
assign dout[ 95:  80]  = dout_tmp[0][5];
assign dout[ 111:  96] = dout_tmp[0][6];
assign dout[ 127: 112] = dout_tmp[0][7];
assign dout[ 143: 128] = dout_tmp[1][0];
assign dout[ 159: 144] = dout_tmp[1][1];
assign dout[ 175: 160] = dout_tmp[1][2];
assign dout[ 191: 176] = dout_tmp[1][3];
assign dout[ 207: 192] = dout_tmp[1][4];
assign dout[ 223: 208] = dout_tmp[1][5];
assign dout[ 239: 224] = dout_tmp[1][6];
assign dout[ 255: 240] = dout_tmp[1][7];
assign dout[ 271: 256] = dout_tmp[2][0];
assign dout[ 287: 272] = dout_tmp[2][1];
assign dout[ 303: 288] = dout_tmp[2][2];
assign dout[ 319: 304] = dout_tmp[2][3];
assign dout[ 335: 320] = dout_tmp[2][4];
assign dout[ 351: 336] = dout_tmp[2][5];
assign dout[ 367: 352] = dout_tmp[2][6];
assign dout[ 383: 368] = dout_tmp[2][7];
assign dout[ 399: 384] = dout_tmp[3][0];
assign dout[ 415: 400] = dout_tmp[3][1];
assign dout[ 431: 416] = dout_tmp[3][2];
assign dout[ 447: 432] = dout_tmp[3][3];
assign dout[ 463: 448] = dout_tmp[3][4];
assign dout[ 479: 464] = dout_tmp[3][5];
assign dout[ 495: 480] = dout_tmp[3][6];
assign dout[ 511: 496] = dout_tmp[3][7];
assign dout[ 527: 512] = dout_tmp[4][0];
assign dout[ 543: 528] = dout_tmp[4][1];
assign dout[ 559: 544] = dout_tmp[4][2];
assign dout[ 575: 560] = dout_tmp[4][3];
assign dout[ 591: 576] = dout_tmp[4][4];
assign dout[ 607: 592] = dout_tmp[4][5];
assign dout[ 623: 608] = dout_tmp[4][6];
assign dout[ 639: 624] = dout_tmp[4][7];
assign dout[ 655: 640] = dout_tmp[5][0];
assign dout[ 671: 656] = dout_tmp[5][1];
assign dout[ 687: 672] = dout_tmp[5][2];
assign dout[ 703: 688] = dout_tmp[5][3];
assign dout[ 719: 704] = dout_tmp[5][4];
assign dout[ 735: 720] = dout_tmp[5][5];
assign dout[ 751: 736] = dout_tmp[5][6];
assign dout[ 767: 752] = dout_tmp[5][7];
assign dout[ 783: 768] = dout_tmp[6][0];
assign dout[ 799: 784] = dout_tmp[6][1];
assign dout[ 815: 800] = dout_tmp[6][2];
assign dout[ 831: 816] = dout_tmp[6][3];
assign dout[ 847: 832] = dout_tmp[6][4];
assign dout[ 863: 848] = dout_tmp[6][5];
assign dout[ 879: 864] = dout_tmp[6][6];
assign dout[ 895: 880] = dout_tmp[6][7];
assign dout[ 911: 896] = dout_tmp[7][0];
assign dout[ 927: 912] = dout_tmp[7][1];
assign dout[ 943: 928] = dout_tmp[7][2];
assign dout[ 959: 944] = dout_tmp[7][3];
assign dout[ 975: 960] = dout_tmp[7][4];
assign dout[ 991: 976] = dout_tmp[7][5];
assign dout[1007: 992] = dout_tmp[7][6];
assign dout[1023:1008] = dout_tmp[7][7];

endmodule //transpose_8x8