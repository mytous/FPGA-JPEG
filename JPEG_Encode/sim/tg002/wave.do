onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /tgxxx_tcxxx/sys_clk
add wave -noupdate /tgxxx_tcxxx/sys_rst
add wave -noupdate -divider {New Divider}
add wave -noupdate -radix hexadecimal /tgxxx_tcxxx/U_DCT/pixel_out
add wave -noupdate /tgxxx_tcxxx/U_DCT/pixel_out_vld
add wave -noupdate -divider {New Divider}
add wave -noupdate -radix hexadecimal /tgxxx_tcxxx/U_DCT/pixel_data
add wave -noupdate /tgxxx_tcxxx/U_DCT/pixel_data_vld
add wave -noupdate -divider {New Divider}
add wave -noupdate -radix hexadecimal /tgxxx_tcxxx/U_DCT/row_dct_out
add wave -noupdate /tgxxx_tcxxx/U_DCT/row_vld
add wave -noupdate -divider {New Divider}
add wave -noupdate -radix hexadecimal /tgxxx_tcxxx/U_DCT/pixel_data_tmp
add wave -noupdate -divider {New Divider}
add wave -noupdate -divider {New Divider}
add wave -noupdate -divider {New Divider}
add wave -noupdate {/tgxxx_tcxxx/U_DCT/genblk2[0]/U_dct_1d/tmp}
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {10090000 ps} 0}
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
WaveRestoreZoom {10051129 ps} {10467518 ps}
