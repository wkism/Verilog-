onerror {quit -f}
vlib work
vlog -work work elevator.vo
vlog -work work elevator.vt
vsim -novopt -c -t 1ps -L cycloneiii_ver -L altera_ver -L altera_mf_ver -L 220model_ver -L sgate work.button_debounce_1015_vlg_vec_tst
vcd file -direction elevator.msim.vcd
vcd add -internal button_debounce_1015_vlg_vec_tst/*
vcd add -internal button_debounce_1015_vlg_vec_tst/i1/*
add wave /*
run -all
