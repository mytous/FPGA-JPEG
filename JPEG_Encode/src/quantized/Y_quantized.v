module Y_quantized (
    input  wire                         sys_clk         ,
    input  wire                         sys_rst         ,

    input  wire [8*8*16-1:0]            Y_dct_in        ,
    input  wire                         Y_dct_vld       ,

    output reg  [8*8*12-1:0]            Y_quant_out     ,
    output reg                          Y_quant_vld     
);

localparam [11:0] STD_LUMA_QTABLE[7:0][7:0] = '{
    '{16'd16, 16'd11, 16'd10, 16'd16, 16'd24, 16'd40, 16'd51, 16'd61},
    '{16'd12, 16'd12, 16'd14, 16'd19, 16'd26, 16'd58, 16'd60, 16'd55},
    '{16'd14, 16'd13, 16'd16, 16'd24, 16'd40, 16'd57, 16'd69, 16'd56},
    '{16'd14, 16'd17, 16'd22, 16'd29, 16'd51, 16'd87, 16'd80, 16'd62},
    '{16'd18, 16'd22, 16'd37, 16'd56, 16'd68, 16'd109, 16'd103, 16'd77},
    '{16'd24, 16'd35, 16'd55, 16'd64, 16'd81, 16'd104, 16'd113, 16'd92},
    '{16'd49, 16'd64, 16'd78, 16'd87, 16'd103, 16'd121, 16'd120, 16'd101},
    '{16'd72, 16'd92, 16'd95, 16'd98, 16'd112, 16'd100, 16'd103, 16'd99}
};

wire        [15:0]      inv_qtable[7:0][7:0];
reg  signed [26:0]      mult_result[7:0][7:0];
wire signed [26:0]      quant_result[7:0][7:0];

genvar i, j;
generate
    for (i = 0;i < 8;i = i + 1) begin
        for (j = 0;j < 8;j = j + 1) begin
            assign inv_qtable[i][j] = (16'd1 << 10) / STD_LUMA_QTABLE[i][j];

            always @(posedge sys_clk) begin
                if (sys_rst) begin
                    mult_result[i][j] <= 'd0;
                end
                else begin
                    mult_result[i][j] <= $signed(Y_dct_in[i*128+j*16 +: 16]) * $signed(inv_qtable[i][j]);
                end
            end

            assign quant_result[i][j] = mult_result[i][j][26] ? ((mult_result[i][j] - (1 << 9) >>> 10)) : ((mult_result[i][j] + (1 << 9) >>> 10));

            always @(posedge sys_clk) begin
                if (sys_rst) begin
                    Y_quant_out[i*96+j*12 +: 12] <= 'd0;
                end
                else begin
                    Y_quant_out[i*96+j*12 +: 12] <= quant_result[i][j];
                end
            end
        end
    end
endgenerate

reg             Y_quant_vld_d;
always @(posedge sys_clk) begin
    Y_quant_vld_d <= Y_dct_vld;
    Y_quant_vld   <= Y_quant_vld_d;
end

endmodule //Y_quantized