transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+E:/24071009/lab3 {E:/24071009/lab3/counter_74LS163.v}

vlog -vlog01compat -work work +incdir+E:/24071009/lab3 {E:/24071009/lab3/tb_top_counter_display.v}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L cycloneiii_ver -L rtl_work -L work -voptargs="+acc"  tb_top_counter_display

add wave *
view structure
view signals
run -all
