`timescale 1ns/1ns
module tgxxx_tcxxx ();

reg             sys_clk;
reg             sys_rst;
always #10 sys_clk = !sys_clk;
initial begin
    sys_clk = 1'b0;
    sys_rst = 1'b1;
    #10000;
    sys_rst = 1'b0;
end

reg                     RGB_data_vld;
reg     [7:0]           R_data      ;
reg     [7:0]           G_data      ;
reg     [7:0]           B_data      ;

RGB_to_YCbCr U_RGB_to_YCbCr (
    //系统时钟及复位
    /*input  wire                             */.sys_clk             (sys_clk),
    /*input  wire                             */.sys_rst             (sys_rst),
    //RBG信息输入
    /*input  wire                             */.RGB_data_vld        (RGB_data_vld),
    /*input  wire     [7:0]                   */.R_data              (R_data      ),
    /*input  wire     [7:0]                   */.G_data              (G_data      ),
    /*input  wire     [7:0]                   */.B_data              (B_data      ),
    //YCbCr信息输出
    /*output reg                              */.YCbCr_data_vld      (),
    /*output reg      [7:0]                   */.Y_data              (),
    /*output reg      [7:0]                   */.CB_data             (),
    /*output reg      [7:0]                   */.CR_data             ()
);

initial begin
    RGB_data_vld = 'd0;
    #20000;
    repeat (500) begin
        repeat (10) @(posedge sys_clk)begin
            RGB_data_vld = 'd0;
        end
        RGB_data_vld = 'd1;
        R_data       = $random;
        G_data       = $random;
        B_data       = $random;
    end
    RGB_data_vld = 'd0;
end

endmodule //tg001