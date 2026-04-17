transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+E:/24071009/elevator_final/elevator_new_1 {E:/24071009/elevator_final/elevator_new_1/elevator_control_1015.v}

vlog -vlog01compat -work work +incdir+E:/24071009/elevator_final/elevator_new_1 {E:/24071009/elevator_final/elevator_new_1/test_elevator_1015.v}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L cycloneiii_ver -L rtl_work -L work -voptargs="+acc"  test_elevator_1015

add wave *
view structure
view signals
run -all
