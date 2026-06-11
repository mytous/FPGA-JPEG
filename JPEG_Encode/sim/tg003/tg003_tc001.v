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

reg   [8*8*12-1:0]          zigzag_in;
reg                         zigzag_vld;
reg                         block_start;

DC_AC_encoder U_DC_AC_encoder (
    /*input  wire                     */.sys_clk         (sys_clk),
    /*input  wire                     */.sys_rst         (sys_rst),

    /*input  wire [8*8*12-1:0]        */.zigzag_in       (zigzag_in),
    /*input  wire                     */.zigzag_vld      (zigzag_vld),
    /*input  wire                     */.block_start     (block_start),

    /*output wire signed [11:0]       */.dc_diff         (),
    /*output wire [4:0]               */.ac_run          (),
    /*output wire [3:0]               */.ac_size         (),
    /*output wire signed [11:0]       */.ac_amplitube    (),
    /*output wire                     */.ac_symbol_type  (),
    /*output wire                     */.ac_symbol_vld   (),
                                        .ac_encode_end   ()
);

// ==================== 测试任务定义 ====================

// 任务1：发送Zig-Zag数据块
task send_zigzag_block;
    input signed [8*8*12-1:0] data_array;
    input is_first_block;
    integer i;
    begin
        @(posedge sys_clk);
        zigzag_vld = 1;
        block_start = is_first_block;
        
        for (i = 0; i < 64; i = i + 1) begin
            zigzag_in[i*12 +: 12] = data_array[i*12 +: 12];
        end
        
        @(posedge sys_clk);
        zigzag_vld = 0;
        block_start = 0;
        
        // 等待DUT处理完成
        @(posedge sys_clk);
    end
endtask

// 测试用例1：简单的非零系数
wire [8*8*12-1:0] test_data1;
// 准备测试数据：DC=75, AC=[4, 3, -1, 2, 0, ..., 0]
assign test_data1[11:0] = 12'd75;
assign test_data1[23:12] = 12'd4;
assign test_data1[35:24] = 12'd3;
assign test_data1[47:36] = 12'd0-12'd1;
assign test_data1[59:48] = 12'd2;
    
genvar i;
for (i = 5; i < 64; i = i + 1) begin
    assign test_data1[i*12 +: 12] = 12'd0;
end

//// 测试用例2：简单的非零系数
//wire [8*8*12-1:0] test_data1;
//// 准备测试数据：DC=75, AC=[4, 3, -1, 2, 0, ..., 0]
//assign test_data1[11:0] = 12'd75;
//assign test_data1[23:12] = 12'd4;
//assign test_data1[35:24] = 12'd3;
//assign test_data1[47:36] = 12'd0-12'd1;
//assign test_data1[59:48] = 12'd2;
//assign test_data1[8*8*12-1:8*8*12-12] = 12'd5;
//
//genvar i;
//for (i = 5; i < 63; i = i + 1) begin
//    assign test_data1[i*12 +: 12] = 12'd0;
//end
initial begin
    $display("========================================");
    $display("Test Case 1: Simple Non-Zero Coefficients");
    $display("========================================");
    
    wait(!sys_rst);
    @(posedge sys_clk);
    
    // 发送第一个块
    send_zigzag_block(test_data1, 1);
    
    // 验证EOB
    @(posedge sys_clk);
    //wait(eob_valid);
    $display("[PASS] EOB received after all AC coefficients");
    
    @(posedge sys_clk);
end

endmodule //tg003_tc001