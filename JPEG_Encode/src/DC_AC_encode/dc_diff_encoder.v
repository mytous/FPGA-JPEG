module dc_diff_encoder (
    input  wire                     sys_clk             ,
    input  wire                     sys_rst             ,

    input  wire [8*8*12-1:0]        zigzag_in           ,
    input  wire                     zigzag_vld          ,
    input  wire                     block_start         ,//一帧图像的第一个8*8的像素块

    output reg   [11:0]             dc_diff             ,
    output reg   [63*12-1:0]        ac_data             ,
    output reg                      enc_vld             
);

//DC编码操作：当前块的DC值减去上一块的DC值
//DC系数存储(上一块的DC值)
reg signed          dc_prev     ;

//DC_encode
always @(posedge sys_clk) begin
    if (sys_rst) begin
        dc_prev <= 'd0;
        dc_diff <= 'd0;
    end
    else if(zigzag_vld) begin
        //一帧图像的第一块8*8像素,直接使用DC值
        if (block_start) begin
            dc_diff <= zigzag_in[11:0];
        end
        else begin
            dc_diff <= zigzag_in[11:0] - dc_prev;
        end
        //保存当前块的DC值
        dc_prev <= zigzag_in[11:0];
    end
end

//提取AC系数
always @(posedge sys_clk) begin
    ac_data <= zigzag_in[8*8*12-1:12];
end

always @(posedge sys_clk) begin
    enc_vld <= zigzag_vld;
end

endmodule //dc_diff_encoder