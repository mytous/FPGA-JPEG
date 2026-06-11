module DC_AC_encoder (
    input  wire                     sys_clk         ,
    input  wire                     sys_rst         ,

    input  wire [8*8*12-1:0]        zigzag_in       ,
    input  wire                     zigzag_vld      ,
    input  wire                     block_start     ,

    output wire signed [11:0]       dc_diff         ,
    output wire [4:0]               ac_run          ,
    output wire [3:0]               ac_size         ,
    output wire signed [11:0]       ac_amplitube    ,
    output wire [1:0]               ac_symbol_type  ,
    output wire                     ac_symbol_vld   ,
    output wire                     ac_encode_end   
);

wire  [63*12-1:0]           ac_data;
wire                        enc_vld;

dc_diff_encoder U_dc_diff_encoder (
    /*input  wire                     */.sys_clk             (sys_clk           ),
    /*input  wire                     */.sys_rst             (sys_rst           ),

    /*input  wire [8*8*12-1:0]        */.zigzag_in           (zigzag_in         ),
    /*input  wire                     */.zigzag_vld          (zigzag_vld        ),
    /*input  wire                     */.block_start         (block_start       ),//一帧图像的第一个8*8的像素块

    /*output reg   [11:0]             */.dc_diff             (dc_diff           ),
    /*output reg   [8*7*12-1:0]       */.ac_data             (ac_data           ),
    /*output reg                      */.enc_vld             (enc_vld           )
);

ac_runlength_encoder U_ac_runlength_encoder (
    /*input  wire                         */.sys_clk         (sys_clk           ),
    /*input  wire                         */.sys_rst         (sys_rst           ),

    /*input  wire [8*7*12-1:0]            */.ac_data_in      (ac_data           ),
    /*input  wire                         */.ac_data_vld     (enc_vld           ),

    /*output reg  [4:0]                   */.run             (ac_run            ),//游程长度 0-31
    /*output reg  [3:0]                   */.size            (ac_size           ),//系数位宽 0-15
    /*output reg signed [11:0]            */.amplitube       (ac_amplitube      ),//系数值
    /*output reg  [1:0]                   */.symbol_type     (ac_symbol_type    ),//0：正常 1：EOB 2：ZRL
    /*output reg                          */.symbol_vld      (ac_symbol_vld     ),
                                            .ac_encode_end   (ac_encode_end     )
);

endmodule //DC_AC_encoder