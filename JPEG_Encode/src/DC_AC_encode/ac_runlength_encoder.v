module ac_runlength_encoder (
    input  wire                         sys_clk         ,
    input  wire                         sys_rst         ,

    input  wire [63*12-1:0]             ac_data_in      ,
    input  wire                         ac_data_vld     ,

    output reg  [4:0]                   run             ,//游程长度 0-15
    output reg  [3:0]                   size            ,//系数位宽 0-11
    output reg signed [11:0]            amplitube       ,//系数值
    output reg  [1:0]                   symbol_type     ,//0：正常 1：EOB 2：ZRL
    output reg                          symbol_vld      ,
    output reg                          ac_encode_end   
);

//-----------------------------------------------
//EOB（End of Block） ：
//表示8×8块的所有剩余系数都为0
//编码为(0, 0)
//Huffman码：1010（亮度AC表）
//-----------------------------------------------
//ZRL（Zero Run Length） ：
//表示16个连续零
//编码为(15, 0)
//用于处理超过15的游程长度
//-----------------------------------------------

//状态机
localparam  IDLE    = 2'b00,
            SCAN    = 2'b01,
            OUPUT   = 2'b10,
            DONE    = 2'b11;

reg     [1:0]               state       ;
reg     [5:0]               ac_idx      ;
reg     [4:0]               zero_count  ;

function [3:0]  calc_size;
    input signed [11:0]     value;
    reg signed [11:0]       abs_val;
    begin
        abs_val = (value[11]) ? (~value + 1'b1) : value;
        casez(abs_val)
            12'b1???????????:calc_size = 4'd12;
            12'b01??????????:calc_size = 4'd11;
            12'b001?????????:calc_size = 4'd10;
            12'b0001????????:calc_size = 4'd9;
            12'b00001???????:calc_size = 4'd8;
            12'b000001??????:calc_size = 4'd7;
            12'b0000001?????:calc_size = 4'd6;
            12'b00000001????:calc_size = 4'd5;
            12'b000000001???:calc_size = 4'd4;
            12'b0000000001??:calc_size = 4'd3;
            12'b00000000001?:calc_size = 4'd2;
            12'b000000000001:calc_size = 4'd1;
            12'b000000000000:calc_size = 4'd0;
        endcase
    end
endfunction

reg   [63*12-1:0]          ac_data;
reg   [63*12-1:0]          ac_data_tmp;
always @(posedge sys_clk) begin
    if (sys_rst) begin
        ac_data <= 'd0;
    end
    else if(ac_data_vld) begin
        ac_data <= ac_data_in;
        ac_data_tmp <= ac_data_in;
    end
end

always @(posedge sys_clk) begin
    if (sys_rst) begin
        state       <= IDLE;
        ac_idx      <= 'd0;
        zero_count  <= 'd0;
        run         <= 'd0;
        size        <= 'd0;
        amplitube   <= 'd0;
        symbol_type <= 'd0;
        symbol_vld  <= 'd0;
        ac_encode_end <= 1'b0;
    end
    else begin
        case(state)
            IDLE:begin
                if (ac_data_vld) begin
                    state       <= SCAN;
                    ac_idx      <= 'd0;
                    zero_count  <= 'd0;
                end
            end
            SCAN:begin
                ac_idx <= ac_idx + 1'b1;
                amplitube <= ac_data[ac_idx*12 +: 12];
                ac_data_tmp[ac_idx*12 +: 12] <= 12'd0;
                if (ac_idx < 63) begin
                    if (ac_data[ac_idx*12 +: 12] == 12'd0) begin
                        if (zero_count < 5'd15) begin
                            zero_count <= zero_count + 1'b1;
                            symbol_vld <= 1'b0;
                        end
                        else begin
                            if ((|ac_data_tmp) == 'd0) begin
                                zero_count <= 5'd0;
                                run <= 'd0;
                                size <= 'd0;
                                symbol_vld <= 1'b1;
                                symbol_type <= 2'd1;
                                ac_encode_end <= 1'b1;
                                state <= DONE;
                            end
                            else begin
                                zero_count <= 5'd0;
                                run <= zero_count;
                                size <= 'd0;
                                symbol_vld <= 1'b1;
                                symbol_type <= 2'd2;
                            end
                        end
                    end
                    else begin
                        state <= OUPUT;
                        run <= zero_count;
                        size <= calc_size(ac_data[ac_idx*12 +: 12]);
                        symbol_type <= 'd0;
                        symbol_vld <= 1'b1;
                        ac_encode_end <= (ac_idx == 6'd62);
                        zero_count <= 'd0;
                    end
                end
            end
            OUPUT:begin
                symbol_vld <= 1'b0;
                ac_encode_end <= 1'b0;
                if (ac_idx < 6'd63) begin
                    state <= SCAN;
                end
                else begin
                    state <= DONE;
                end
            end
            DONE:begin
                state      <= IDLE;
                symbol_vld <= 1'b0;
                ac_encode_end <= 1'b0;
            end
        endcase
    end
end

endmodule //ac_runlength_encoder