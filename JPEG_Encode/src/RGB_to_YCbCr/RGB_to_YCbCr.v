module RGB_to_YCbCr (
    //系统时钟及复位
    input  wire                             sys_clk             ,
    input  wire                             sys_rst             ,
    //RBG信息输入
    input  wire                             RGB_data_vld        ,
    input  wire     [7:0]                   R_data              ,
    input  wire     [7:0]                   G_data              ,
    input  wire     [7:0]                   B_data              ,
    //YCbCr信息输出
    output reg                              YCbCr_data_vld      ,
    output reg      [7:0]                   Y_data              ,
    output reg      [7:0]                   CB_data             ,
    output reg      [7:0]                   CR_data             
);

//转换系数
localparam Y_R_COEF     = 13'd2449  ;
localparam Y_G_COEF     = 13'd4809  ;
localparam Y_B_COEF     = 13'd934   ;

localparam CB_R_COEF    = 13'd8192 - 13'd9574   ;//-1382
localparam CB_G_COEF    = 13'd8192 - 13'd10905  ;//-2713
localparam CB_B_COEF    = 13'd4096;

localparam CR_R_COEF    = 13'd4096;
localparam CR_G_COEF    = 13'd8192 - 13'd11621  ;//-3429
localparam CR_B_COEF    = 13'd8192 - 13'd8858   ;//-666

reg signed    [8:0]       R_data_d1,  G_data_d1,  B_data_d1;
always @(posedge sys_clk) begin
    if (sys_rst) begin
        R_data_d1 <= 9'd0;
        G_data_d1 <= 9'd0;
        B_data_d1 <= 9'd0;
    end
    else if(RGB_data_vld) begin
        R_data_d1 <= {1'b0, R_data};
        G_data_d1 <= {1'b0, G_data};
        B_data_d1 <= {1'b0, B_data};
    end
end

reg signed    [21:0]      Y_r , Y_g , Y_b ;
reg signed    [21:0]      CB_r, CB_g, CB_b;
reg signed    [21:0]      CR_r, CR_g, CR_b;
always @(posedge sys_clk) begin
    //Y
    Y_r <= R_data_d1 * Y_R_COEF;
    Y_g <= G_data_d1 * Y_G_COEF;
    Y_b <= B_data_d1 * Y_B_COEF;
    //CB
    CB_r <= R_data_d1 * CB_R_COEF;
    CB_g <= G_data_d1 * CB_G_COEF;
    CB_b <= B_data_d1 * CB_B_COEF;
    //CR
    CR_r <= R_data_d1 * CR_R_COEF;
    CR_g <= G_data_d1 * CR_G_COEF;
    CR_b <= B_data_d1 * CR_B_COEF;
end

reg signed    [23:0]      Y_sum, CB_sum, CR_sum;
always @(posedge sys_clk) begin
    Y_sum <= Y_r + Y_g + Y_b;
    CB_sum <= CB_r + CB_g + CB_b;
    CR_sum <= CR_r + CR_g + CR_b;
end

reg signed    [23:0]      Y_scale, CB_scale, CR_scale;
always @(posedge sys_clk) begin
    Y_scale <= Y_sum >>> 13;
    CB_scale <= (CB_sum + (128 << 13)) >>> 13;
    CR_scale <= (CR_sum + (128 << 13)) >>> 13;
end

reg         RGB_data_vld_d1, RGB_data_vld_d2, RGB_data_vld_d3, RGB_data_vld_d4;
always @(posedge sys_clk) begin
    RGB_data_vld_d1 <= RGB_data_vld;
    RGB_data_vld_d2 <= RGB_data_vld_d1;
    RGB_data_vld_d3 <= RGB_data_vld_d2;
    RGB_data_vld_d4 <= RGB_data_vld_d3;
    YCbCr_data_vld  <= RGB_data_vld_d4;
end

always @(posedge sys_clk) begin
    //Y
    if (Y_scale > 255) begin
        Y_data <= 8'd255;
    end
    else if(Y_scale < 0) begin
        Y_data <= 8'd0;
    end
    else begin
        Y_data <= Y_scale[7:0];
    end
    //CB
    if (CB_scale > 255) begin
        CB_data <= 8'd255;
    end
    else if(CB_scale < 0) begin
        CB_data <= 8'd0;
    end
    else begin
        CB_data <= CB_scale[7:0];
    end
    //CR
    if (CR_scale > 255) begin
        CR_data <= 8'd255;
    end
    else if(CR_scale < 0) begin
        CR_data <= 8'd0;
    end
    else begin
        CR_data <= Y_scale[7:0];
    end
end

endmodule //RGB_to_YCbCr