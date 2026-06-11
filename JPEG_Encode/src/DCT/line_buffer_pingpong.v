module line_buffer_pingpong #(
    parameter IMG_WIDTH = 640
)(
    input  wire                         sys_clk             ,
    input  wire                         sys_rst             ,
    
    input  wire                         frame_vld           ,
    input  wire                         line_vld            ,
    input  wire     [7:0]               pixel_in            ,
    output reg      [8*64-1:0]          block_out           ,
    output reg                          block_vld           
);

//双bank设计
reg [7:0]       bankA[7:0][IMG_WIDTH-1:0];
reg [7:0]       bankB[7:0][IMG_WIDTH-1:0];

reg             bank_sel    ;//0:bankA写 bankB读 1:bankA读 bankB写
reg [2:0]       wr_line     ;
reg [9:0]       wr_col      ;
reg [9:0]       rd_base_col ;

//写入控制
always @(posedge sys_clk) begin
    if (frame_vld && line_vld) begin
        if (bank_sel == 1'b0) begin
            bankA[wr_line][wr_col] <= pixel_in;
        end
        else begin
            bankB[wr_line][wr_col] <= pixel_in;
        end
    end
end

always @(posedge sys_clk) begin
    if (sys_rst) begin
        bank_sel <= 1'b0;
    end
    else if(frame_vld && line_vld && wr_line == 3'd7 && wr_col == IMG_WIDTH - 1) begin
        bank_sel <= ~bank_sel;
    end
end

//写指针更新逻辑
always @(posedge sys_clk) begin
    if (sys_rst) begin
        wr_line <= 3'd0;
        wr_col  <= 10'd0;
    end
    else begin
        if (frame_vld && line_vld) begin
            if (wr_col == IMG_WIDTH - 1) begin
                wr_col <= 10'd0;
            end
            else begin
                wr_col <= wr_col + 10'd1;
            end

            if (wr_col == IMG_WIDTH - 1) begin
                if (wr_line == 3'd7) begin
                    wr_line <= 3'd0;
                end
                else begin
                    wr_line <= wr_line + 3'd1;
                end
            end
        end
    end
end

//读出控制
//面积换时间
always @(posedge sys_clk) begin
    if (sys_rst) begin
        rd_base_col <= 10'd0;
    end
    else if(wr_line == 3'd7 && wr_col == IMG_WIDTH - 1) begin
        rd_base_col <= 10'd0;
    end
    else if(rd_base_col >= 10'd640) begin
        rd_base_col <= rd_base_col;
    end
    else begin
        rd_base_col <= rd_base_col + 10'd8;
    end
end

always @(posedge sys_clk) begin
    if (rd_base_col <= 10'd632) begin
        if (bank_sel) begin
            block_out[  7:  0] <= bankA[0][rd_base_col+0];
            block_out[ 15:  8] <= bankA[0][rd_base_col+1];
            block_out[ 23: 16] <= bankA[0][rd_base_col+2];
            block_out[ 31: 24] <= bankA[0][rd_base_col+3];
            block_out[ 39: 32] <= bankA[0][rd_base_col+4];
            block_out[ 47: 40] <= bankA[0][rd_base_col+5];
            block_out[ 55: 48] <= bankA[0][rd_base_col+6];
            block_out[ 63: 56] <= bankA[0][rd_base_col+7];
            block_out[ 71: 64] <= bankA[1][rd_base_col+0];
            block_out[ 79: 72] <= bankA[1][rd_base_col+1];
            block_out[ 87: 80] <= bankA[1][rd_base_col+2];
            block_out[ 95: 88] <= bankA[1][rd_base_col+3];
            block_out[103: 96] <= bankA[1][rd_base_col+4];
            block_out[111:104] <= bankA[1][rd_base_col+5];
            block_out[119:112] <= bankA[1][rd_base_col+6];
            block_out[127:120] <= bankA[1][rd_base_col+7];
            block_out[135:128] <= bankA[2][rd_base_col+0];
            block_out[143:136] <= bankA[2][rd_base_col+1];
            block_out[151:144] <= bankA[2][rd_base_col+2];
            block_out[159:152] <= bankA[2][rd_base_col+3];
            block_out[167:160] <= bankA[2][rd_base_col+4];
            block_out[175:168] <= bankA[2][rd_base_col+5];
            block_out[183:176] <= bankA[2][rd_base_col+6];
            block_out[191:184] <= bankA[2][rd_base_col+7];
            block_out[199:192] <= bankA[3][rd_base_col+0];
            block_out[207:200] <= bankA[3][rd_base_col+1];
            block_out[215:208] <= bankA[3][rd_base_col+2];
            block_out[223:216] <= bankA[3][rd_base_col+3];
            block_out[231:224] <= bankA[3][rd_base_col+4];
            block_out[239:232] <= bankA[3][rd_base_col+5];
            block_out[247:240] <= bankA[3][rd_base_col+6];
            block_out[255:248] <= bankA[3][rd_base_col+7];
            block_out[263:256] <= bankA[4][rd_base_col+0];
            block_out[271:264] <= bankA[4][rd_base_col+1];
            block_out[279:272] <= bankA[4][rd_base_col+2];
            block_out[287:280] <= bankA[4][rd_base_col+3];
            block_out[295:288] <= bankA[4][rd_base_col+4];
            block_out[303:296] <= bankA[4][rd_base_col+5];
            block_out[311:304] <= bankA[4][rd_base_col+6];
            block_out[319:312] <= bankA[4][rd_base_col+7];
            block_out[327:320] <= bankA[5][rd_base_col+0];
            block_out[335:328] <= bankA[5][rd_base_col+1];
            block_out[343:336] <= bankA[5][rd_base_col+2];
            block_out[351:344] <= bankA[5][rd_base_col+3];
            block_out[359:352] <= bankA[5][rd_base_col+4];
            block_out[367:360] <= bankA[5][rd_base_col+5];
            block_out[375:368] <= bankA[5][rd_base_col+6];
            block_out[383:376] <= bankA[5][rd_base_col+7];
            block_out[391:384] <= bankA[6][rd_base_col+0];
            block_out[399:392] <= bankA[6][rd_base_col+1];
            block_out[407:400] <= bankA[6][rd_base_col+2];
            block_out[415:408] <= bankA[6][rd_base_col+3];
            block_out[423:416] <= bankA[6][rd_base_col+4];
            block_out[431:424] <= bankA[6][rd_base_col+5];
            block_out[439:432] <= bankA[6][rd_base_col+6];
            block_out[447:440] <= bankA[6][rd_base_col+7];
            block_out[455:448] <= bankA[7][rd_base_col+0];
            block_out[463:456] <= bankA[7][rd_base_col+1];
            block_out[471:464] <= bankA[7][rd_base_col+2];
            block_out[479:472] <= bankA[7][rd_base_col+3];
            block_out[485:480] <= bankA[7][rd_base_col+4];
            block_out[495:488] <= bankA[7][rd_base_col+5];
            block_out[503:496] <= bankA[7][rd_base_col+6];
            block_out[511:504] <= bankA[7][rd_base_col+7];
        end
        else begin
            block_out[  7:  0] <= bankB[0][rd_base_col+0];
            block_out[ 15:  8] <= bankB[0][rd_base_col+1];
            block_out[ 23: 16] <= bankB[0][rd_base_col+2];
            block_out[ 31: 24] <= bankB[0][rd_base_col+3];
            block_out[ 39: 32] <= bankB[0][rd_base_col+4];
            block_out[ 47: 40] <= bankB[0][rd_base_col+5];
            block_out[ 55: 48] <= bankB[0][rd_base_col+6];
            block_out[ 63: 56] <= bankB[0][rd_base_col+7];
            block_out[ 71: 64] <= bankB[1][rd_base_col+0];
            block_out[ 79: 72] <= bankB[1][rd_base_col+1];
            block_out[ 87: 80] <= bankB[1][rd_base_col+2];
            block_out[ 95: 88] <= bankB[1][rd_base_col+3];
            block_out[103: 96] <= bankB[1][rd_base_col+4];
            block_out[111:104] <= bankB[1][rd_base_col+5];
            block_out[119:112] <= bankB[1][rd_base_col+6];
            block_out[127:120] <= bankB[1][rd_base_col+7];
            block_out[135:128] <= bankB[2][rd_base_col+0];
            block_out[143:136] <= bankB[2][rd_base_col+1];
            block_out[151:144] <= bankB[2][rd_base_col+2];
            block_out[159:152] <= bankB[2][rd_base_col+3];
            block_out[167:160] <= bankB[2][rd_base_col+4];
            block_out[175:168] <= bankB[2][rd_base_col+5];
            block_out[183:176] <= bankB[2][rd_base_col+6];
            block_out[191:184] <= bankB[2][rd_base_col+7];
            block_out[199:192] <= bankB[3][rd_base_col+0];
            block_out[207:200] <= bankB[3][rd_base_col+1];
            block_out[215:208] <= bankB[3][rd_base_col+2];
            block_out[223:216] <= bankB[3][rd_base_col+3];
            block_out[231:224] <= bankB[3][rd_base_col+4];
            block_out[239:232] <= bankB[3][rd_base_col+5];
            block_out[247:240] <= bankB[3][rd_base_col+6];
            block_out[255:248] <= bankB[3][rd_base_col+7];
            block_out[263:256] <= bankB[4][rd_base_col+0];
            block_out[271:264] <= bankB[4][rd_base_col+1];
            block_out[279:272] <= bankB[4][rd_base_col+2];
            block_out[287:280] <= bankB[4][rd_base_col+3];
            block_out[295:288] <= bankB[4][rd_base_col+4];
            block_out[303:296] <= bankB[4][rd_base_col+5];
            block_out[311:304] <= bankB[4][rd_base_col+6];
            block_out[319:312] <= bankB[4][rd_base_col+7];
            block_out[327:320] <= bankB[5][rd_base_col+0];
            block_out[335:328] <= bankB[5][rd_base_col+1];
            block_out[343:336] <= bankB[5][rd_base_col+2];
            block_out[351:344] <= bankB[5][rd_base_col+3];
            block_out[359:352] <= bankB[5][rd_base_col+4];
            block_out[367:360] <= bankB[5][rd_base_col+5];
            block_out[375:368] <= bankB[5][rd_base_col+6];
            block_out[383:376] <= bankB[5][rd_base_col+7];
            block_out[391:384] <= bankB[6][rd_base_col+0];
            block_out[399:392] <= bankB[6][rd_base_col+1];
            block_out[407:400] <= bankB[6][rd_base_col+2];
            block_out[415:408] <= bankB[6][rd_base_col+3];
            block_out[423:416] <= bankB[6][rd_base_col+4];
            block_out[431:424] <= bankB[6][rd_base_col+5];
            block_out[439:432] <= bankB[6][rd_base_col+6];
            block_out[447:440] <= bankB[6][rd_base_col+7];
            block_out[455:448] <= bankB[7][rd_base_col+0];
            block_out[463:456] <= bankB[7][rd_base_col+1];
            block_out[471:464] <= bankB[7][rd_base_col+2];
            block_out[479:472] <= bankB[7][rd_base_col+3];
            block_out[485:480] <= bankB[7][rd_base_col+4];
            block_out[495:488] <= bankB[7][rd_base_col+5];
            block_out[503:496] <= bankB[7][rd_base_col+6];
            block_out[511:504] <= bankB[7][rd_base_col+7];
        end
        block_vld <= 1'b1;
    end
    else begin
        block_vld <= 1'b0;
    end
end

endmodule //line_buffer_pingpong