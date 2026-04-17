onerror {quit -f}
vlib work
vlog -work work lamp.vo
vlog -work work lamp.vt
vsim -novopt -c -t 1ps -L cycloneiii_ver -L altera_ver -L altera_mf_ver -L 220model_ver -L sgate work.lamp_vlg_vec_tst
vcd file -direction lamp.msim.vcd
vcd add -internal lamp_vlg_vec_tst/*
vcd add -internal lamp_vlg_vec_tst/i1/*
add wave /*
run -all
