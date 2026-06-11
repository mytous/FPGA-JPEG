module block_assembler #(
    parameter IMG_WIDTH  = 640,
    parameter IMG_HEIGHT = 480
)(
    input  wire                     sys_clk         ,
    input  wire                     sys_rst         ,

    input  wire                     pixel_vld       ,
    input  wire [7:0]               pixel_data      ,
    input  wire                     frame_sync      ,

    output reg                      block_vld       ,
    output reg  [8*64-1:0]          block_data      ,
    output reg  [7:0]               block_x         ,//0~79
    output reg  [7:0]               block_y         ,//0~59
    output wire                     last_block      
);

line_buffer_pingpong #(
    .IMG_WIDTH(640)
) U_line_buffer_pingpong(
    .sys_clk             (sys_clk           ),
    .sys_rst             (sys_rst           ),
    
    .frame_vld           (frame_sync        ),
    .line_vld            (pixel_vld         ),
    .pixel_in            (pixel_data        ),
    .block_out           (block_data        ),
    .block_vld           (block_vld         )
);

always @(posedge sys_clk) begin
    if (sys_rst) begin
        block_x <= 8'd0;
    end
    else if(block_vld) begin
        if (block_x == 8'd79) begin
            block_x <= 8'd0;
        end
        else begin
            block_x <= block_x + 8'd1;
        end
    end
end

always @(posedge sys_clk) begin
    if (sys_rst) begin
        block_y <= 8'd0;
    end
    else if(block_vld && block_x == 8'd79) begin
        if (block_y == 8'd59) begin
            block_y <= 8'd0;
        end
        else begin
            block_y <= block_y + 8'd1;
        end
    end
end

assign last_block = block_vld && block_x == 8'd79 && block_y == 8'd59;

endmodule //block_assembler