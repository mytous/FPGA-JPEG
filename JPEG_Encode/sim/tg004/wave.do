onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /tgxxx_tcxxx/sys_clk
add wave -noupdate /tgxxx_tcxxx/sys_rst
add wave -noupdate -divider {New Divider}
add wave -noupdate /tgxxx_tcxxx/dc_size
add wave -noupdate /tgxxx_tcxxx/dc_diff
add wave -noupdate /tgxxx_tcxxx/dc_vld
add wave -noupdate /tgxxx_tcxxx/ac_run
add wave -noupdate /tgxxx_tcxxx/ac_size
add wave -noupdate /tgxxx_tcxxx/ac_amplitude
add wave -noupdate /tgxxx_tcxxx/ac_vld
add wave -noupdate /tgxxx_tcxxx/ac_eob
add wave -noupdate /tgxxx_tcxxx/ac_zrl
add wave -noupdate /tgxxx_tcxxx/flush
add wave -noupdate -divider {New Divider}
add wave -noupdate /tgxxx_tcxxx/busy
add wave -noupdate -divider {New Divider}
add wave -noupdate /tgxxx_tcxxx/bitstream
add wave -noupdate /tgxxx_tcxxx/bitstream_len
add wave -noupdate /tgxxx_tcxxx/bitstream_vld
add wave -noupdate /tgxxx_tcxxx/bitstream_last
add wave -noupdate -divider {New Divider}
add wave -noupdate /tgxxx_tcxxx/U_huffman_encoder/dc_code
add wave -noupdate /tgxxx_tcxxx/U_huffman_encoder/dc_code_len
add wave -noupdate -divider {New Divider}
add wave -noupdate /tgxxx_tcxxx/U_huffman_encoder/ac_run_size
add wave -noupdate /tgxxx_tcxxx/U_huffman_encoder/ac_code
add wave -noupdate /tgxxx_tcxxx/U_huffman_encoder/ac_code_len
add wave -noupdate -divider {New Divider}
add wave -noupdate /tgxxx_tcxxx/U_huffman_encoder/state
add wave -noupdate -divider {New Divider}
add wave -noupdate /tgxxx_tcxxx/U_huffman_encoder/current_code
add wave -noupdate /tgxxx_tcxxx/U_huffman_encoder/current_code_len
add wave -noupdate /tgxxx_tcxxx/U_huffman_encoder/amplitude_len
add wave -noupdate /tgxxx_tcxxx/U_huffman_encoder/amplitude_bits
add wave -noupdate -divider {New Divider}
add wave -noupdate /tgxxx_tcxxx/U_huffman_encoder/buffer
add wave -noupdate -radix unsigned /tgxxx_tcxxx/U_huffman_encoder/buffer_len
add wave -noupdate /tgxxx_tcxxx/U_huffman_encoder/need_stuff
add wave -noupdate -divider {New Divider}
add wave -noupdate /tgxxx_tcxxx/U_huffman_encoder/bitstream
add wave -noupdate -divider {New Divider}
add wave -noupdate -divider {New Divider}
add wave -noupdate -divider {New Divider}
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {135886 ps} 0}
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
WaveRestoreZoom {0 ps} {701587 ps}
