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

reg   [8*8*8-1:0]           pixel_data;
reg                         pixel_data_vld;

DCT U_DCT (
    /*input  wire                 */.sys_clk         (sys_clk),
    /*input  wire                 */.sys_rst         (sys_rst),

    /*input  wire [8*8*8-1:0]     */.pixel_data      (pixel_data),
    /*input  wire                 */.pixel_data_vld  (pixel_data_vld),

    /*output reg  [8*8*16-1:0]    */.pixel_out       (),
    /*output reg                  */.pixel_out_vld   ()
);

always @(posedge sys_clk) begin
    if (sys_rst) begin
        pixel_data <= 'd0;
        pixel_data_vld <= 1'b0;
    end
    else begin
        pixel_data <= $random;
        pixel_data_vld <= 1'b1;
    end
end

endmodule //tg001