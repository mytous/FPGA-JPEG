module huffman_encoder (
    input  wire                sys_clk,
    input  wire                sys_rst,          // 高有效复位
    
    // DC编码输入
    input  wire [3:0]          dc_size,          // DC_diff的位宽（0-11）
    input  wire signed [11:0]  dc_diff,          // DC差值
    input  wire                dc_vld,
    
    // AC编码输入
    input  wire [4:0]          ac_run,           // 游程长度（0-15）
    input  wire [3:0]          ac_size,          // 位宽（0-10）
    input  wire signed [11:0]  ac_amplitude,     // 系数值
    input  wire                ac_vld,
    input  wire                ac_eob,           // EOB标志
    input  wire                ac_zrl,           // ZRL标志
    
    // 比特流输出
    output reg  [31:0]         bitstream,        // 32位输出总线
    output reg  [4:0]          bitstream_len,    // 有效位长度（0-32）
    output reg                 bitstream_vld,
    output reg                 bitstream_last,   // 最后一个字节标志
    
    // 控制信号
    input  wire                flush,            // 刷新缓冲区（字节对齐）
    output reg                 busy              // 编码中忙标志
);

    // ==================== 状态定义 ====================
    localparam IDLE   = 3'b000;
    localparam FETCH  = 3'b001;
    localparam ENCODE = 3'b010;
    localparam OUTPUT = 3'b011;
    localparam STUFF  = 3'b100;
    localparam ALIGN  = 3'b101;
    
    // ==================== 状态机 ====================
    reg [2:0] state, next_state;
    
    always @(posedge sys_clk) begin
        if (sys_rst)
            state <= IDLE;
        else
            state <= next_state;
    end
    
    // ==================== 输入信号寄存器 ====================
    reg [3:0]          dc_size_r;
    reg signed [11:0]  dc_diff_r;
    reg                dc_vld_r;
    reg                dc_vld_r1;
    reg                dc_vld_r2;
    reg                dc_vld_r3;
    reg [4:0]          ac_run_r;
    reg [3:0]          ac_size_r;
    reg signed [11:0]  ac_amplitude_r;
    reg                ac_vld_r;
    reg                ac_vld_r1;
    reg                ac_vld_r2;
    reg                ac_vld_r3;
    reg                ac_eob_r;
    reg                ac_eob_r1;
    reg                ac_eob_r2;
    reg                ac_eob_r3;
    reg                ac_zrl_r;
    reg                ac_zrl_r1;
    reg                ac_zrl_r2;
    reg                ac_zrl_r3;
    
    always @(posedge sys_clk) begin
        if (sys_rst) begin
            dc_size_r       <= 4'd0;
            dc_diff_r       <= 12'd0;
            ac_run_r        <= 5'd0;
            ac_size_r       <= 4'd0;
            ac_amplitude_r  <= 12'd0;
        end else begin
            dc_size_r       <= dc_size;
            dc_diff_r       <= dc_diff;
            ac_run_r        <= ac_run;
            ac_size_r       <= ac_size;
            ac_amplitude_r  <= ac_amplitude;
        end
    end

    always @(posedge sys_clk) begin
        dc_vld_r  <= dc_vld;
        dc_vld_r1 <= dc_vld_r;
        dc_vld_r2 <= dc_vld_r1;
        dc_vld_r3 <= dc_vld_r2;

        ac_vld_r  <= ac_vld;
        ac_vld_r1 <= ac_vld_r;
        ac_vld_r2 <= ac_vld_r1;
        ac_vld_r3 <= ac_vld_r2;

        ac_eob_r  <= ac_eob;
        ac_eob_r1 <= ac_eob_r;
        ac_eob_r2 <= ac_eob_r1;
        ac_eob_r3 <= ac_eob_r2;

        ac_zrl_r  <= ac_zrl;
        ac_zrl_r1 <= ac_zrl_r;
        ac_zrl_r2 <= ac_zrl_r1;
        ac_zrl_r3 <= ac_zrl_r2;
    end
    
    // ==================== DC Huffman表实例 ====================
    wire [15:0] dc_code;
    wire [3:0]  dc_code_len;
    dc_huffman_rom U_dc (
        .size (dc_size),
        .code (dc_code),
        .code_len (dc_code_len)
    );
    
    // ==================== AC Huffman表实例 ====================
    wire [15:0] ac_code;
    wire [3:0]  ac_code_len;
    wire [7:0]  ac_run_size;
    
    // Run在高4位，Size在低4位
    assign ac_run_size = {ac_run[3:0], ac_size};
    
    ac_huffman_rom U_ac (
        .run_size (ac_run_size),
        .code (ac_code),
        .code_len (ac_code_len)
    );
    
    // ==================== 幅值二进制编码函数 ====================
    function [11:0] encode_amplitude;
        input signed [11:0] amp;
        input [3:0]         size;
        reg signed [11:0]  abs_amp;
        reg [11:0]         mask;
        begin
            if (size == 4'd0) begin
                encode_amplitude = 12'd0;
            end else begin
                abs_amp = (amp < 0) ? -amp : amp;
                mask = (1'b1 << size) - 1'b1;
                
                if (amp < 0) begin
                    // 负数：取反加1，保留size位
                    encode_amplitude = (~abs_amp + 1'b1) & mask;
                end else begin
                    // 正数：保留size位
                    encode_amplitude = abs_amp & mask;
                end
            end
        end
    endfunction
    
    // ==================== 内部寄存器 ====================
    reg [63:0] buffer;            // 64位比特缓冲区
    reg [5:0]  buffer_len;        // 缓冲区长度（0-64）
    reg [15:0] current_code;      // 当前Huffman码
    reg [4:0]  current_code_len;  // 当前Huffman码长度
    reg [11:0] amplitude_bits;    // 编码后的幅值比特
    reg [3:0]  amplitude_len;     // 幅值比特长度
    reg        need_stuff;        // 是否需要0xFF填充
    reg [5:0]  pad_bits;
    
    // ==================== 次态逻辑 ====================
    always @(*) begin
        case (state)
            IDLE: begin
                if (dc_vld_r || ac_vld_r || ac_eob_r || ac_zrl_r)
                    next_state = FETCH;
            end
            
            FETCH: begin
                next_state = ENCODE;
            end
            
            ENCODE: begin
                next_state = OUTPUT;
            end
            
            OUTPUT: begin
                if (need_stuff) begin
                    next_state = STUFF;
                end
                else if (buffer_len >= 32) begin
                    next_state = OUTPUT;
                end
                else if (flush && buffer_len > 0) begin
                    next_state = ALIGN;
                end
                else if (dc_vld_r || ac_vld_r || ac_eob_r || ac_zrl_r) begin
                    next_state = FETCH;
                end
                else begin
                    next_state = IDLE;
                end
            end
            
            STUFF: begin
                next_state = OUTPUT; // 填充完回到输出态继续处理
            end
            
            ALIGN: begin
                next_state = IDLE;
            end
            
            default: next_state = IDLE;
        endcase
    end
    
    // ==================== 主编码逻辑 ====================
    always @(posedge sys_clk) begin
        if (sys_rst) begin
            buffer           <= 64'd0;
            buffer_len       <= 6'd0;
            bitstream        <= 32'd0;
            bitstream_len    <= 5'd0;
            bitstream_vld    <= 1'b0;
            bitstream_last   <= 1'b0;
            busy             <= 1'b0;
            current_code     <= 16'd0;
            current_code_len <= 5'd0;
            amplitude_bits   <= 12'd0;
            amplitude_len    <= 4'd0;
            need_stuff       <= 1'b0;
        end else begin
            case (state)
                IDLE: begin
                    busy       <= 1'b0;
                    buffer     <= 64'd0;
                    buffer_len <= 6'd0;
                    need_stuff <= 1'b0;
                end
                
                FETCH: begin
                    busy <= 1'b1;
                    
                    if (dc_vld_r1) begin
                        current_code      <= dc_code;
                        current_code_len  <= {1'b0, dc_code_len};
                        amplitude_len     <= dc_size_r;
                        amplitude_bits    <= encode_amplitude(dc_diff_r, dc_size_r);
                    end else if (ac_eob_r1) begin
                        current_code      <= ac_code;
                        current_code_len  <= {1'b0, ac_code_len};
                        amplitude_len     <= 4'd0;
                        amplitude_bits    <= 12'd0;
                    end else if (ac_zrl_r1) begin
                        current_code      <= ac_code;
                        current_code_len  <= {1'b0, ac_code_len};
                        amplitude_len     <= 4'd0;
                        amplitude_bits    <= 12'd0;
                    end else if (ac_vld_r1) begin
                        current_code      <= ac_code;
                        current_code_len  <= {1'b0, ac_code_len};
                        amplitude_len     <= ac_size_r;
                        amplitude_bits    <= encode_amplitude(ac_amplitude_r, ac_size_r);
                    end
                end
                
                ENCODE: begin
                    // 修复：一次拼接Huffman码+幅值，避免两次左移覆盖
                    if (current_code_len > 0 && amplitude_len > 0) begin
                        // 同时有码和幅值
                        buffer     <= (buffer << (current_code_len + amplitude_len)) | 
                                     ((current_code & ((1'b1 << current_code_len) - 1'b1)) << amplitude_len) |
                                     (amplitude_bits & ((1'b1 << amplitude_len) - 1'b1));
                        buffer_len <= buffer_len + current_code_len + amplitude_len;
                    end else if (current_code_len > 0) begin
                        // 只有码
                        buffer     <= (buffer << current_code_len) | 
                                     (current_code & ((1'b1 << current_code_len) - 1'b1));
                        buffer_len <= buffer_len + current_code_len;
                    end else if (amplitude_len > 0) begin
                        // 只有幅值（理论上不会出现）
                        buffer     <= (buffer << amplitude_len) | 
                                     (amplitude_bits & ((1'b1 << amplitude_len) - 1'b1));
                        buffer_len <= buffer_len + amplitude_len;
                    end
                    
                    // 修复：检测缓冲区最高8位是否为0xFF（待输出的字节）
                    if (buffer_len >= 8 && buffer[63:56] == 8'hFF) begin
                        need_stuff <= 1'b1;
                    end
                end
                
                OUTPUT: begin
                    if (buffer_len > 32) begin
                        // 输出32位
                        bitstream     <= buffer[63:32];
                        bitstream_len <= buffer_len - 6'd32;
                        bitstream_vld <= 1'b1;
                        
                        // 更新缓冲区
                        buffer     <= buffer << 32;
                        buffer_len <= 6'd32;
                    end
                    else begin
                        
                    end
                end
                
                STUFF: begin
                    // 插入0x00填充字节（JPEG规范）
                    bitstream     <= 32'h00000000;
                    bitstream_len <= 5'd8;
                    bitstream_vld <= 1'b1;
                    need_stuff    <= 1'b0;
                end
                
                ALIGN: begin
                    // 修复：JPEG规范补0，而非补1
                    pad_bits = (8 - (buffer_len % 8)) % 8;
                    
                    if (pad_bits > 0) begin
                        buffer     <= buffer << pad_bits; // 补0
                        buffer_len <= buffer_len + pad_bits;
                    end
                    
                    // 输出完整字节
                    if (buffer_len > 0) begin
                        bitstream     <= buffer[63:32];
                        bitstream_len <= (buffer_len > 32) ? 5'd32 : buffer_len[4:0];
                        bitstream_vld <= 1'b1;
                        bitstream_last <= 1'b1;
                        
                        // 清空缓冲区
                        buffer     <= 64'd0;
                        buffer_len <= 6'd0;
                    end
                    
                    busy <= 1'b0;
                end
            endcase
        end
    end

endmodule