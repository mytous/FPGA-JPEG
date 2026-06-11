module DCT (
    input  wire                 sys_clk         ,
    input  wire                 sys_rst         ,

    input  wire [8*8*8-1:0]     pixel_data      ,
    input  wire                 pixel_data_vld  ,

    output wire [8*8*16-1:0]    pixel_out       ,
    output wire                 pixel_out_vld   
);

wire  [8*8*16-1:0]          row_dct_out     ;
wire  [8*8*16-1:0]          trans_dct_out   ;
wire  [8*8*16-1:0]          trans1_dct_out  ;
wire  [7:0]                 row_vld         ;
wire                        trans_vld       ;
wire  [7:0]                 trans1_vld      ;

wire  [8*8*16-1:0]          pixel_data_tmp;
genvar k;
generate
    for (k = 0;k < 64;k = k + 1) begin
        assign pixel_data_tmp[((k+1)*16)-1:k*16] = $signed(pixel_data[(k+1)*8-1:k*8]) - 128;
    end
endgenerate

genvar i;
generate
    for (i = 0; i < 8 ;i = i + 1) begin
        dct_1d U_dct_1d (
            /*input  wire                         */.sys_clk         (sys_clk           ),
            /*input  wire                         */.sys_rst         (sys_rst           ),

            /*input  wire  [127:0]                */.pixel_data      (pixel_data_tmp[((i+1)*8*16)-1:i*8*16]        ),
            /*input  wire                         */.pixel_vld       (pixel_data_vld    ),

            /*output reg   [127:0]                */.pixel_out       (row_dct_out   [((i+1)*8*16)-1:i*8*16]       ),
            /*output reg                          */.pixel_out_vld   (row_vld[i]        )
        );
    end
endgenerate

transpose_8x8 U_transpose_8x8 (
    /*input  wire                         */.sys_clk             (sys_clk       ),
    /*input  wire                         */.sys_rst             (sys_rst       ),

    /*input  wire  [8*8*16-1:0]           */.din                 (row_dct_out   ),
    /*input  wire                         */.din_vld             (row_vld[0]    ),
    
    /*output reg   [8*8*16-1:0]           */.dout                (trans_dct_out ),
    /*output reg                          */.dout_vld            (trans_vld     )
);

genvar j;
generate
    for (j = 0;j < 8;j = j + 1) begin
        dct_1d U1_dct_1d (
            /*input  wire                         */.sys_clk         (sys_clk           ),
            /*input  wire                         */.sys_rst         (sys_rst           ),

            /*input  wire  [127:0]                */.pixel_data      (trans_dct_out[((j+1)*8*16)-1:j*8*16]        ),
            /*input  wire                         */.pixel_vld       (trans_vld         ),

            /*output reg   [127:0]                */.pixel_out       (trans1_dct_out[((j+1)*8*16)-1:j*8*16]       ),
            /*output reg                          */.pixel_out_vld   (trans1_vld[j]     )
        );
    end
endgenerate

transpose_8x8 U1_transpose_8x8 (
    /*input  wire                         */.sys_clk             (sys_clk           ),
    /*input  wire                         */.sys_rst             (sys_rst           ),

    /*input  wire  [8*8*16-1:0]           */.din                 (trans1_dct_out    ),
    /*input  wire                         */.din_vld             (trans1_vld[0]     ),
    
    /*output reg   [8*8*16-1:0]           */.dout                (pixel_out         ),
    /*output reg                          */.dout_vld            (pixel_out_vld     )
);

endmodule //DCT