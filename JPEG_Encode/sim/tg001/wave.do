onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /tgxxx_tcxxx/sys_clk
add wave -noupdate /tgxxx_tcxxx/sys_rst
add wave -noupdate -divider {New Divider}
add wave -noupdate /tgxxx_tcxxx/RGB_data_vld
add wave -noupdate -radix decimal /tgxxx_tcxxx/R_data
add wave -noupdate -radix decimal /tgxxx_tcxxx/G_data
add wave -noupdate -radix decimal /tgxxx_tcxxx/B_data
add wave -noupdate -divider {New Divider}
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/Y_r
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/Y_g
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/Y_b
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/CB_r
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/CB_g
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/CB_b
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/CR_r
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/CR_g
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/CR_b
add wave -noupdate -divider {New Divider}
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/Y_sum
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/CB_sum
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/CR_sum
add wave -noupdate -divider {New Divider}
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/Y_scale
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/CB_scale
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/CR_scale
add wave -noupdate -divider {New Divider}
add wave -noupdate /tgxxx_tcxxx/U_RGB_to_YCbCr/YCbCr_data_vld
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/Y_data
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/CB_data
add wave -noupdate -radix decimal /tgxxx_tcxxx/U_RGB_to_YCbCr/CR_data
add wave -noupdate -divider {New Divider}
add wave -noupdate -divider {New Divider}
add wave -noupdate -divider {New Divider}
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {20180000 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {19955896 ps} {21725688 ps}
