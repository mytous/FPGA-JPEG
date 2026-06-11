`timescale 1ns/1ns
module tgxxx_tcxxx ();

reg             sys_clk;
reg             sys_rst;
always #10 sys_clk = !sys_clk;
initial begin
    sys_clk = 1'b1;
    sys_rst = 1'b1;
    #10000;
    sys_rst = 1'b0;
end

//DC编码输入
reg     [3:0]       dc_size         ;
reg signed [11:0]   dc_diff         ;
reg                 dc_vld          ;
//AC编码输入
reg     [4:0]       ac_run          ;
reg     [3:0]       ac_size         ;
reg signed [11:0]   ac_amplitude    ;
reg                 ac_vld          ;
reg                 ac_eob          ;
reg                 ac_zrl          ;
//比特流输出
wire    [31:0]      bitstream       ;
wire    [4:0]       bitstream_len   ;
wire                bitstream_vld   ;
wire                bitstream_last  ;
//控制信号
reg                 flush           ;
wire                busy            ;

huffman_encoder U_huffman_encoder (
    /*input  wire                */.sys_clk         (sys_clk        ),
    /*input  wire                */.sys_rst         (sys_rst        ),// 高有效复位
    
    // DC编码输入
    /*input  wire [3:0]          */.dc_size         (dc_size        ),// DC_diff的位宽（0-11）
    /*input  wire signed [11:0]  */.dc_diff         (dc_diff        ),// DC差值
    /*input  wire                */.dc_vld          (dc_vld         ),
    
    // AC编码输入
    /*input  wire [4:0]          */.ac_run          (ac_run         ),// 游程长度（0-15）
    /*input  wire [3:0]          */.ac_size         (ac_size        ),// 位宽（0-10）
    /*input  wire signed [11:0]  */.ac_amplitude    (ac_amplitude   ),// 系数值
    /*input  wire                */.ac_vld          (ac_vld         ),
    /*input  wire                */.ac_eob          (ac_eob         ),// EOB标志
    /*input  wire                */.ac_zrl          (ac_zrl         ),// ZRL标志
    
    // 比特流输出
    /*output reg  [31:0]         */.bitstream       (bitstream      ),// 32位输出总线
    /*output reg  [4:0]          */.bitstream_len   (bitstream_len  ),// 有效位长度（0-32）
    /*output reg                 */.bitstream_vld   (bitstream_vld  ),
    /*output reg                 */.bitstream_last  (bitstream_last ),// 最后一个字节标志
    
    // 控制信号
    /*input  wire                */.flush           (flush          ),// 刷新缓冲区（字节对齐）
    /*output reg                 */.busy            (busy           ) // 编码中忙标志
);

// ==================== 仿真流程 ====================
initial begin
    // 1. 初始化所有信号
    sys_rst        = 1'b1;
    dc_size        = 4'd0;
    dc_diff        = 12'sd0;
    dc_vld         = 1'b0;
    ac_run         = 5'd0;
    ac_size        = 4'd0;
    ac_amplitude   = 12'sd0;
    ac_vld         = 1'b0;
    ac_eob         = 1'b0;
    ac_zrl         = 1'b0;
    flush          = 1'b0;

    // 2. 释放复位
    #20 sys_rst = 1'b0;
    #10;

    // 3. 测试场景1：DC编码（dc_diff=-5, dc_size=3）
    $display("=== 测试场景1：DC编码 ===");
    dc_size        = 4'd3;
    dc_diff        = 12'd0 - 12'd5;
    dc_vld         = 1'b1;
    #20 dc_vld     = 1'b0;
    #100;

    // 4. 测试场景2：AC编码（run=0, size=2, amplitude=3）
    $display("=== 测试场景2：AC编码 ===");
    ac_run         = 5'd0;
    ac_size        = 4'd2;
    ac_amplitude   = 12'sd3;
    ac_vld         = 1'b1;
    #20 ac_vld     = 1'b0;
    #100;

    // 5. 测试场景3：ZRL（零游程15）
    $display("=== 测试场景3：ZRL编码 ===");
    ac_zrl         = 1'b1;
    #20 ac_zrl     = 1'b0;
    #100;

    // 6. 测试场景4：EOB（块结束）
    $display("=== 测试场景4：EOB编码 ===");
    ac_eob         = 1'b1;
    #20 ac_eob     = 1'b0;
    #100;

    // 7. 测试场景5：字节对齐（flush）
    $display("=== 测试场景5：字节对齐 ===");
    flush          = 1'b1;
    #20 flush      = 1'b0;
    #200;

    // 8. 测试场景6：0xFF填充（输出包含0xFF字节）
    $display("=== 测试场景6：0xFF填充 ===");
    dc_size        = 4'd8;  // 故意让Huffman码生成0xFF
    dc_diff        = 12'sd255;
    dc_vld         = 1'b1;
    #20 dc_vld     = 1'b0;
    #200;

    //// 9. 结束仿真
    //$display("=== 所有测试场景完成 ===");
    //#100 $finish;
end

endmodule //tg004_tc001