module Cb_Cr_quantized (
    input  wire                         sys_clk         ,
    input  wire                         sys_rst         ,

    input  wire [8*8*16-1:0]            Cb_Cr_dct_in    ,
    input  wire                         Cb_Cr_dct_vld   ,

    output reg  [8*8*12-1:0]            Cb_Cr_quant_out ,
    output reg                          Cb_Cr_quant_vld 
);

localparam [11:0] STD_CHROMA_QTABLE[7:0][7:0] = '{
    '{16'd17, 16'd18, 16'd24, 16'd47, 16'd99, 16'd99, 16'd99, 16'd99},
    '{16'd18, 16'd21, 16'd26, 16'd66, 16'd99, 16'd99, 16'd99, 16'd99},
    '{16'd24, 16'd26, 16'd56, 16'd99, 16'd99, 16'd99, 16'd99, 16'd99},
    '{16'd47, 16'd66, 16'd99, 16'd99, 16'd99, 16'd99, 16'd99, 16'd99},
    '{16'd99, 16'd99, 16'd99, 16'd99, 16'd99, 16'd99, 16'd99, 16'd99},
    '{16'd99, 16'd99, 16'd99, 16'd99, 16'd99, 16'd99, 16'd99, 16'd99},
    '{16'd99, 16'd99, 16'd99, 16'd99, 16'd99, 16'd99, 16'd99, 16'd99},
    '{16'd99, 16'd99, 16'd99, 16'd99, 16'd99, 16'd99, 16'd99, 16'd99}
};

wire        [15:0]      inv_qtable[7:0][7:0];
reg  signed [26:0]      mult_result[7:0][7:0];
wire signed [26:0]      quant_result[7:0][7:0];

genvar i, j;
generate
    for (i = 0;i < 8;i = i + 1) begin
        for (j = 0;j < 8;j = j + 1) begin
            assign inv_qtable[i][j] = (16'd1 << 10) / STD_CHROMA_QTABLE[i][j];

            always @(posedge sys_clk) begin
                if (sys_rst) begin
                    mult_result[i][j] <= 'd0;
                end
                else begin
                    mult_result[i][j] <= $signed(Cb_Cr_dct_in[i*128+j*16 +: 16]) * $signed(inv_qtable[i][j]);
                end
            end

            assign quant_result[i][j] = mult_result[i][j][26] ? ((mult_result[i][j] - (1 << 9) >>> 10)) : ((mult_result[i][j] + (1 << 9) >>> 10));

            always @(posedge sys_clk) begin
                if (sys_rst) begin
                    Cb_Cr_quant_out[i*96+j*12 +: 12] <= 'd0;
                end
                else begin
                    Cb_Cr_quant_out[i*96+j*12 +: 12] <= quant_result[i][j];
                end
            end
        end
    end
endgenerate

reg             Cb_Cr_quant_vld_d;
always @(posedge sys_clk) begin
    Cb_Cr_quant_vld_d <= Cb_Cr_dct_vld;
    Cb_Cr_quant_vld   <= Cb_Cr_quant_vld_d;
end

endmodule //Y_quantized