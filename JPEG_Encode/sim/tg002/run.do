quit -sim
.main clear

if [file exists work] {
#    vdel -all
    puts "incr compile"
} else {
    vlib work
}

if [file exists msim] {
#    vdel -all
    puts "incr compile"
} else {
    vlib msim
}

vlib msim/xil_defaultlib

vmap work msim/xil_defaultlib
vmap work work

# compile glbl module
vlog -work xil_defaultlib "glbl.v"

# compile tgxxx_tcxxx.v
vlog -work work  ./*.v
vlog -work work  ../../src/DCT/DCT.v
vlog -work work  ../../src/DCT/dct_1d.v
vlog -work work  ../../src/DCT/transpose_8x8.v

vsim -t ps work.tgxxx_tcxxx -L machxo3l

log /* -r
do wave.do
run 20ms